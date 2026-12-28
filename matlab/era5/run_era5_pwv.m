function summary = run_era5_pwv(stationCSV,tFiles,qFiles,spFiles,zFile,outDir)
% Requires calculate_era5_pwv(time,T,q,sp,levels,H0,Hs) and its dependencies.
% Station CSV: Station,Lat,Lon,Height_m. Use compatible heights in metres.
opt=detectImportOptions(stationCSV);
opt=setvartype(opt,'Station','string');
S=readtable(stationCSV,opt);
ids=upper(strtrim(S.Station));
n=height(S);
assert(n>0 && ~any(ismissing(ids)) && numel(unique(ids))==n);
assert(all(matches(ids,regexpPattern("[A-Z0-9_-]+"))),'Invalid station IDs.');
assert(all(isfinite([S.Lat S.Lon S.Height_m]),'all') && all(abs(S.Lat)<=90));
if ~isfolder(outDir), mkdir(outDir); end
paths=fullfile(outDir,ids+"_ERA5_PWV.csv");
report=fullfile(outDir,'ERA5_summary.csv');
assert(~any(isfile(paths)) && ~isfile(report),'Choose a fresh output directory.');
counts=zeros(n,4);
for i=1:n
    lat=S.Lat(i); lon=S.Lon(i);
    [T,tt,p]=extract_station_profile(tFiles,'t',lat,lon);
    [q,tq,pq]=extract_station_profile(qFiles,'q',lat,lon);
    assert(isequal(p,pq),'Temperature and humidity pressure levels differ.');
    [sp,ts]=extract_station_profile(spFiles,'sp',lat,lon);
    z=extract_station_profile(zFile,'z',lat,lon);
    [t,it,iq]=intersect(tt,tq);
    [t,k,is]=intersect(t,ts);
    assert(~isempty(t),'No common UTC timestamps.');
    T=T(it(k),:); q=q(iq(k),:); sp=sp(is);
    b=calculate_era5_pwv(t,T,q,sp,p,z/9.80665,S.Height_m(i));
    b.Properties.DimensionNames{1}='Time';
    assert(isequal(b.Time,t),'Unexpected output timestamps.');
    good=isfinite(b.ERA5_PWV_mm);
    counts(i,:)=[numel(tt),numel(tq),numel(t),nnz(good)];
    if ~any(good), warning('No valid PWV for station %d.',i); end
    writetimetable(b,paths(i));
end
summary=table(ids,counts(:,1),counts(:,2),counts(:,3),counts(:,4), ...
    'VariableNames',{'Station','T_count','Q_count','Common_count','Valid_count'});
writetable(summary,report);
end
