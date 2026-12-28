function [stations,series] = batch_extract_zwd(files,unit,toUTC)
% FILES: table with Station and File (absolute paths). One station per file.
% toUTC: seconds added to the input timestamps BEFORE hourly binning.
% Returns one UTC timetable per station. All records have equal weight.
assert(ismember(string(unit),["m","mm"]),'Specify m or mm.');
validateattributes(toUTC,{'numeric'},{'scalar','finite','real'});
scale = 1/(1+999*(string(unit)=="mm"));
ids = upper(strtrim(string(files.Station)));
assert(~isempty(ids) && all(~ismissing(ids) & strlength(ids)>0));
stations = unique(ids,'stable');
series = cell(size(stations));
for s = 1:numel(stations)
    paths = string(files.File(ids==stations(s)));
    blocks = cell(numel(paths),1);
    for j = 1:numel(paths)
        lines = strip(readlines(paths(j)));
        k = find(contains(lines,"Year") & contains(lines,"Hour") & ...
            contains(lines,"ZWDini") & contains(lines,"ZWDcor"),1);
        assert(~isempty(k),'Missing PRIDE header in file %d.',j);
        lines = lines(k+1:end);
        lines = lines(~(lines=="" | startsWith(lines,"*") | startsWith(lines,"#")));
        a = nan(numel(lines),9);
        for r = 1:numel(lines)
            v = sscanf(char(lines(r)),'%f',9);
            if numel(v)==9, a(r,:)=v.'; end
        end
        ok = all(isfinite(a(:,[1:6 8 9])),2);
        if any(~ok), warning('Skipped %d malformed rows in file %d.',nnz(~ok),j); end
        a = a(ok,:);
        assert(~isempty(a),'No valid epochs in file %d.',j);
        t = datetime(a(:,1:6),'TimeZone','UTC');
        assert(all(all([year(t) month(t) day(t) hour(t) minute(t)]==a(:,1:5))) ...
            && all(a(:,6)>=0 & a(:,6)<60),'Invalid calendar fields.');
        blocks{j} = timetable(t+seconds(toUTC),(a(:,8)+a(:,9))*scale, ...
            'VariableNames',{'ZWD_m'});
    end
    b = sortrows(vertcat(blocks{:}));
    assert(numel(unique(b.Time))==height(b),'Duplicate station epochs. Check file overlap.');
    h = dateshift(b.Time,'start','hour');
    [g,ht] = findgroups(h);
    x = timetable(ht,splitapply(@mean,b.ZWD_m,g),splitapply(@numel,b.ZWD_m,g), ...
        'VariableNames',{'ZWD_m','N'});
    grid = (ht(1):hours(1):ht(end)).';
    x = retime(x,grid,'fillwithmissing');
    x.N(isnan(x.N))=0;
    x.Properties.DimensionNames{1}='Time';
    series{s}=x;
end
end
