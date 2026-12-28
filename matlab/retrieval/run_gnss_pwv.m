function result = run_gnss_pwv(zwd_data, era5_data)
% RUN_GNSS_PWV Retrieve hourly GNSS PWV.
%
% zwd_data  : timetable containing ZWD_m
% era5_data : timetable containing T2M_K
%
% Both inputs must use the same time reference.

    %% Check input data

    if ~istimetable(zwd_data) || ~istimetable(era5_data)
        error('Both inputs must be timetables.');
    end

    %% Sort timestamps

    zwd_data = sortrows(zwd_data);
    era5_data = sortrows(era5_data);

    %% Match ERA5 temperature to GNSS timestamps

    data = synchronize( ...
        zwd_data(:, {'ZWD_m'}), ...
        era5_data(:, {'T2M_K'}), ...
        'first', 'fillwithmissing');

    %% Retrieve GNSS PWV

    [pwv, Pi, Tm] = zwd_to_pwv( ...
        data.ZWD_m, data.T2M_K);

    %% Store results

    result = data;

    result.Tm_K = Tm;
    result.Pi = Pi;
    result.GNSS_PWV_mm = pwv;

    %% Summary

    fprintf('Total epochs : %d\n', height(result));
    fprintf('Valid epochs : %d\n', sum(isfinite(pwv)));
    fprintf('Mean PWV     : %.2f mm\n', mean(pwv, 'omitnan'));

end
