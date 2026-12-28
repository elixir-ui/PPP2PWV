function fig = plot_bias_rmse(stats_file)
% PLOT_BIAS_RMSE Plot station-wise PWV bias and RMSE.
%
% Input:
%   stats_file - PWV_statistics.csv

    data = readtable(stats_file, 'TextType', 'string');

    stations = string(data.Station);
    bias = data.Bias_mm;
    rmse = data.RMSE_mm;

    n = height(data);
    x = 1:n;

    % Colors
    blue = [0.16 0.43 0.72];
    orange = [0.90 0.42 0.15];

    % Create figure
    fig = figure('Color', 'w', ...
        'Position', [100 100 1100 450]);

    hold on;

    b = bar(x, bias, 0.65, ...
        'FaceColor', blue, ...
        'EdgeColor', 'none');

    r = plot(x, rmse, '-o', ...
        'Color', orange, ...
        'LineWidth', 1.8, ...
        'MarkerSize', 6, ...
        'MarkerFaceColor', orange);

    yline(0, 'k-', 'LineWidth', 0.8);

    % Axis settings
    xticks(x);
    xticklabels(stations);
    xtickangle(45);

    xlim([0.5 n+0.5]);

    xlabel('GNSS Station');
    ylabel('PWV Difference (mm)');

    title('GNSS–ERA5 PWV Comparison');

    legend([b r], {'Bias', 'RMSE'}, ...
        'Location', 'best', ...
        'Box', 'off');

    set(gca, ...
        'FontName', 'Times New Roman', ...
        'FontSize', 12, ...
        'LineWidth', 1);

    grid on;
    box on;
    hold off;

end
