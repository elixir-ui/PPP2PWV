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
