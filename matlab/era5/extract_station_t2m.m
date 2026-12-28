function out = extract_station_t2m(file,lat,lon)
% Bilinear ERA5 t2m (K), regular rectilinear NetCDF, single station.
info = ncinfo(file,'t2m');
names = string({info.Dimensions.Name});
ix=find(ismember(names,["longitude","lon"]));
iy=find(ismember(names,["latitude","lat"]));
it=find(ismember(names,["valid_time","time"]));
assert(numel(ix)==1 && numel(iy)==1 && numel(it)==1,'Unknown t2m axes.');
extra=setdiff(1:numel(names),[ix iy it]);
assert(all([info.Dimensions(extra).Length]==1),'Select one ensemble/expver first.');
u=lower(string(ncreadatt(file,'t2m','units')));
assert(ismember(u,["k","kelvin"]),'Expected Kelvin.');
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
v=zeros(size(t));
start=ones(1,numel(names)); count=start; count(it)=numel(t);
w=[1-wx;wx]*[1-wy wy];
for i=1:2
    for j=1:2
        if w(i,j)==0, continue; end
        start(ix)=X(i); start(iy)=Y(j);
        z=double(ncread(file,'t2m',start,count));
        v=v+w(i,j)*z(:);
    end
end
v(~isfinite(v) | v<=0)=NaN;
