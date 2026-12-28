function out = extract_station_t2m(files,lat,lon)
% Return Kelvin temperatures indexed by unique, sorted UTC times.
[v,t]=extract_station_profile(files,'t2m',lat,lon);
v(~isfinite(v) | v<=0)=NaN;
out=timetable(t,v,'VariableNames',{'T2M_K'});
out.Properties.DimensionNames{1}='Time';
end
