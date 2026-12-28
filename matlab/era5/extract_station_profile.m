function [V,time,levels] = extract_station_profile(files,varname,lat,lon)
% Sample ERA5 fields. Rows are UTC times, columns are ascending hPa levels.
files=string(files); files=files(:);
varname=string(varname);
units.t=["k","kelvin"]; units.t2m=units.t;
units.q=["kgkg**-1","kgkg^-1","kgkg-1","kg/kg","1"];
units.sp=["pa","pascal","pascals"];
units.z=["m**2s**-2","m^2s^-2","m2s-2","m2/s2","m^2/s^2"];
assert(isscalar(varname) && isfield(units,char(varname)),'Unsupported ERA5 field.');
assert(~isempty(files) && all(~ismissing(files) & strlength(files)>0),'Missing ERA5 input.');
validateattributes(lat,{'numeric'},{'real','finite','scalar','>=',-90,'<=',90});
validateattributes(lon,{'numeric'},{'real','finite','scalar'});
parts=cell(numel(files),1); dates=parts;
for k=1:numel(files)
    file=files(k);
    u=erase(lower(string(ncreadatt(file,varname,'units')))," ");
    assert(ismember(u,units.(varname)),'Unexpected units for %s.',char(varname));
    [parts{k},dates{k},lev]=readOne(file,varname,lat,lon);
    if k==1, levels=lev; end
    assert(isequal(levels,lev),'Inconsistent pressure levels.');
end
V=vertcat(parts{:});
if varname=="z"
    assert(all(isfinite(V(:))) && max(V(:))-min(V(:))<1e-3,'Expected static surface geopotential.');
    V=V(1); time=[]; return
end
[time,idx]=sort(vertcat(dates{:}));
assert(numel(unique(time))==numel(time),'Overlapping files or duplicate times.');
V=V(idx,:);
end

function [v,t,lev]=readOne(file,varname,lat,lon)
info=ncinfo(file,varname);
names = string({info.Dimensions.Name});
ix=find(ismember(names,["longitude","lon"]));
iy=find(ismember(names,["latitude","lat"]));
it=find(ismember(names,["valid_time","time"]));

ip=find(ismember(names,["level","pressure_level","plev"]));
assert(numel(ix)==1 && numel(iy)==1 && numel(it)<=1);
assert(numel(it)==1 || varname=="z",'Missing time axis.');
assert(numel(ip)==double(ismember(varname,["t","q"])),'Unexpected pressure axis.');
extra=setdiff(1:numel(names),[ix iy it ip]);
assert(all([info.Dimensions(extra).Length]==1),'Select one ensemble/expver first.');
lev=[]; nl=1;
if ~isempty(ip)
    lev=double(ncread(file,names(ip)));
    pu=lower(string(ncreadatt(file,names(ip),'units')));
    if pu=="pa", lev=lev/100;
    else, assert(ismember(pu,["hpa","millibars","mbar","millibar"]),'Unknown pressure units.'); end
    [lev,order]=sort(lev(:)); nl=numel(lev);
    assert(nl>=2 && all(isfinite(lev) & lev>0) && all(diff(lev)>0));
end
x=double(ncread(file,names(ix))); y=double(ncread(file,names(iy)));
lon=lon+360*round((mean(x)-lon)/360);
if max(x)-min(x)+median(abs(diff(x)))>=360-1e-6 && numel(x)>1
    lon=mod(lon-min(x),360)+min(x);
    if lon>max(x)
        [~,i]=max(x); [~,j]=min(x);
        X=[i j]; wx=(lon-max(x))/(360+min(x)-max(x));
    else
        [X,wx]=bounds2(x,lon);
    end
else
    [X,wx]=bounds2(x,lon);
end
[Y,wy]=bounds2(y,lat);

t=[]; nt=1;
if ~isempty(it)
    tn=names(it);
    raw=double(ncread(file,tn));
    unit=char(ncreadatt(file,tn,'units'));
    p=regexp(strtrim(unit),'^(seconds|hours|days|minutes) since (.+)$','tokens','once');
    assert(~isempty(p),'Unsupported time units.');
    base=regexprep(p{2},'( UTC|Z| ?[+]00:00)$','');
    base=strrep(base,'T',' ');
    if numel(base)==10, base=[base ' 00:00:00']; end
    base=regexprep(base,'[.]0+$','');
    t0=datetime(base,'InputFormat','yyyy-MM-dd HH:mm:ss','TimeZone','UTC');
    factor=struct('seconds',1,'hours',3600,'days',86400,'minutes',60);
    t=t0+seconds(raw(:)*factor.(p{1}));
    assert(~any(isnat(t)) && numel(unique(t))==numel(t),'Invalid or duplicate times.');
    nt=numel(t);
    assert(nt>0,'Empty ERA5 time axis.');
end
% Retain singleton dimensions until time and level are the leading axes.
axesUsed=[it ip];
perm=[axesUsed setdiff(1:numel(names),axesUsed,'stable')];
start=ones(1,numel(names)); count=start;
if ~isempty(it), count(it)=nt; end
if ~isempty(ip), count(ip)=nl; end
v=zeros(nt,nl);
w=[1-wx;wx]*[1-wy wy];
for i=1:2
    for j=1:2
        if w(i,j)==0, continue; end
        start(ix)=X(i); start(iy)=Y(j);
        block=double(ncread(file,varname,start,count));
        block=permute(reshape(block,count),perm);
        v=v+w(i,j)*reshape(block,nt,nl);
    end
end
if ~isempty(ip), v=v(:,order); end
end

function [idx,w]=bounds2(grid,value)
grid=grid(:);
assert(~isempty(grid) && all(isfinite(grid)) && ...
    (all(diff(grid)>0) || all(diff(grid)<0)),'Expected a monotone grid.');
[grid,order]=sort(grid);
assert(value>=grid(1) && value<=grid(end),'Station outside ERA5 grid.');
hi=find(grid>=value,1);
if grid(hi)==value
    idx=[order(hi) order(hi)]; w=0;
else
    idx=order([hi-1 hi]);
    w=(value-grid(hi-1))/(grid(hi)-grid(hi-1));
end
end
