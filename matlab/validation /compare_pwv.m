function [metrics, matched] = compare_pwv(gnss, era5)
% COMPARE_PWV Match and compare hourly PWV time series.
%
% Inputs:
%   gnss - Timetable containing GNSS_PWV_mm
%   era5 - Timetable containing ERA5_PWV_mm

    %% Check inputs

    assert(istimetable(gnss) && istimetable(era5), ...
        'Inputs must be timetables.');

    %% Sort time series

    gnss = sortrows(gnss);
    era5 = sortrows(era5);

    assert(numel(unique(gnss.Properties.RowTimes)) == height(gnss), ...
        'Duplicate GNSS timestamps.');

    assert(numel(unique(era5.Properties.RowTimes)) == height(era5), ...
        'Duplicate ERA5 timestamps.');

    %% Match timestamps

    matched = synchronize( ...
        gnss(:, {'GNSS_PWV_mm'}), ...
        era5(:, {'ERA5_PWV_mm'}), ...
        'intersection');

    %% Remove invalid observations

    valid = isfinite(matched.GNSS_PWV_mm) & ...
            isfinite(matched.ERA5_PWV_mm);

    matched = matched(valid, :);

    if height(matched) < 10
        error('Fewer than 10 valid matched observations.');
    end

    %% Calculate differences

    matched.Difference_mm = ...
        matched.GNSS_PWV_mm - matched.ERA5_PWV_mm;

    %% Calculate statistics

    metrics = calculate_metrics( ...
        matched.GNSS_PWV_mm, ...
        matched.ERA5_PWV_mm);

end
