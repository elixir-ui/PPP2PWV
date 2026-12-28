function fig = plot_pwv_timeseries(matched_file)
% PLOT_PWV_TIMESERIES Plot PWV time series and differences.
%
% Input:
%   matched_file - Station matched PWV CSV file

    data = readtimetable(matched_file);

    data = sortrows(data);

    % Restore missing hourly timestamps
    data = retime(data, 'hourly', 'fillwithmissing');

    time = data.Properties.RowTimes;

    gnss = data.GNSS_PWV_mm;
    era5 = data.ERA5_PWV_mm;

    difference = gnss - era5;

    % Colors
    blue = [0.16 0.43 0.72];
    orange = [0.90 0.42 0.15];
    gray = [0.30 0.35 0.40];

    % Create figure
    fig = figure('Color', 'w', ...
        'Position', [100 100 1100 600]);

    tiledlayout(2, 1, ...
        'TileSpacing', 'compact', ...
        'Padding', 'compact');

    %% PWV time series

    ax1 = nexttile;

    plot(time, gnss, ...
        'Color', blue, ...
        'LineWidth', 1.4);

    hold on;

    plot(time, era5, ...
        'Color', orange, ...
        'LineWidth', 1.4);

    ylabel('PWV (mm)');

    title('(a) GNSS and ERA5 PWV');

    legend('GNSS', 'ERA5', ...
        'Location', 'best', ...
        'Box', 'off');

    grid on;
    box on;

    %% PWV differences

    ax2 = nexttile;

    plot(time, difference, ...
        'Color', gray, ...
        'LineWidth', 1.2);

    hold on;

    yline(0, 'k--', 'LineWidth', 1);

    ylabel('Difference (mm)');
    xlabel('Time');

    title('(b) GNSS - ERA5');

    grid on;
    box on;

    %% Shared settings

    linkaxes([ax1 ax2], 'x');

    set([ax1 ax2], ...
        'FontName', 'Times New Roman', ...
        'FontSize', 12, ...
        'LineWidth', 1);

end
