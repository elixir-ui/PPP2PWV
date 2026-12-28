function run_station_pwv(manifest,ncfile,unit,toUTC,outdir)
% CSV columns: Station,File,Lat,Lon. Repeat coordinates for each daily file.
opt=detectImportOptions(manifest);
opt=setvartype(opt,{'Station','File'},'string');
f=readtable(manifest,opt);
f.Station=upper(strtrim(f.Station));
assert(all(matches(f.Station,regexpPattern("[A-Z0-9_-]+"))),'Invalid station ID.');
[ids,z]=batch_extract_zwd(f,unit,toUTC);
if ~isfolder(outdir), mkdir(outdir); end
for i=1:numel(ids)
    rows=f.Station==ids(i);
    xy=unique([f.Lat(rows),f.Lon(rows)],'rows');
    assert(size(xy,1)==1 && all(isfinite(xy(:))),'Check station coordinates.');
    path=fullfile(outdir,ids(i)+"_GNSS_PWV.csv");
    assert(~isfile(path),'Output already exists. Use a fresh directory.');
    met=extract_station_t2m(ncfile,xy(1),xy(2));
    b=synchronize(z{i},met,'first','fillwithmissing');
    [b.GNSS_PWV_mm,b.Pi,b.Tm_K]=zwd_to_pwv(b.ZWD_m,b.T2M_K);
    n=nnz(isfinite(b.GNSS_PWV_mm));
    assert(n>0,'No valid GNSS PWV. Check time coverage.');
    fprintf('Station %d: %d/%d valid hours\n',i,n,height(b));
    writetimetable(b,path);
end
end
