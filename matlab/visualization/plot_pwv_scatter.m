function fig = plot_pwv_scatter(matched_file)
% PLOT_PWV_SCATTER Compare GNSS and ERA5 PWV.
%
% Input:
%   matched_file - Station matched PWV CSV file

    data = readtimetable(matched_file);

    x = data.ERA5_PWV_mm;
    y = data.GNSS_PWV_mm;

    % Remove invalid pairs
    valid = isfinite(x) & isfinite(y);

    x = x(valid);
    y = y(valid);

    % Calculate statistics
    stats = calculate_metrics(y, x);

    % Create figure
    fig = figure('Color', 'w', ...
        'Position', [100 100 600 550]);

    hold on;

    scatter(x, y, 16, ...
        [0.16 0.43 0.72], ...
        'filled', ...
        'MarkerFaceAlpha', 0.4);

    % Axis limits
    lower = min([x; y]);
    upper = max([x; y]);

    margin = max((upper - lower) * 0.05, 1);

    lim = [lower-margin, upper+margin];

    % 1:1 reference line
    plot(lim, lim, 'k--', ...
        'LineWidth', 1.5);

    % Statistics annotation
    info = sprintf([ ...
        'N = %d\n' ...
        'R = %.3f\n' ...
        'Bias = %.2f mm\n' ...
        'RMSE = %.2f mm\n' ...
        'MAE = %.2f mm'], ...
        stats.N, stats.R, ...
        stats.Bias_mm, stats.RMSE_mm, ...
        stats.MAE_mm);

    text(0.05, 0.95, info, ...
        'Units', 'normalized', ...
        'VerticalAlignment', 'top', ...
        'FontName', 'Times New Roman', ...
        'FontSize', 12, ...
        'BackgroundColor', 'w');

    % Axis settings
    xlim(lim);
    ylim(lim);
    axis square;

    xlabel('ERA5 PWV (mm)');
    ylabel('GNSS PWV (mm)');

    title('GNSS and ERA5 PWV Correlation');

    set(gca, ...
        'FontName', 'Times New Roman', ...
        'FontSize', 12, ...
        'LineWidth', 1);

    grid on;
    box on;
    hold off;

end
