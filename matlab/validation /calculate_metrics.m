function metrics = calculate_metrics(gnss, era5)
% CALCULATE_METRICS Evaluate GNSS and ERA5 PWV consistency.
%
% Inputs:
%   gnss - GNSS PWV [mm]
%   era5 - ERA5 PWV [mm]
%
% Difference: GNSS - ERA5

    gnss = double(gnss(:));
    era5 = double(era5(:));

    assert(numel(gnss) == numel(era5), ...
        'Input lengths must match.');

    % Remove invalid pairs
    valid = isfinite(gnss) & isfinite(era5);

    gnss = gnss(valid);
    era5 = era5(valid);

    n = numel(gnss);

    if n < 2
        error('Insufficient valid observations.');
    end

    % PWV differences
    d = gnss - era5;

    % Statistical metrics
    Bias = mean(d);
    RMSE = sqrt(mean(d.^2));
    MAE = mean(abs(d));
    STD = std(d);

    % Pearson correlation
    R = NaN;

    if std(gnss) > 0 && std(era5) > 0
        C = corrcoef(gnss, era5);
        R = C(1, 2);
    end

    % Mean absolute percentage error
    idx = era5 > 0;
    MAPE = NaN;

    if any(idx)
        MAPE = mean(abs(d(idx)) ./ era5(idx)) * 100;
    end

    % Output
    metrics = table(n, Bias, RMSE, MAE, STD, R, MAPE, ...
        'VariableNames', ...
        {'N', 'Bias_mm', 'RMSE_mm', 'MAE_mm', ...
         'STD_mm', 'R', 'MAPE_pct'});

end
