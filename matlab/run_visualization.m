%% PPP2PWV - Visualization

clear;
clc;

%% Project paths

root = fileparts(fileparts(mfilename('fullpath')));

addpath(genpath(fullfile(root, 'matlab')));

input_dir = fullfile(root, 'results', 'validation');

output_dir = fullfile(root, 'results', 'figures');

if ~isfolder(output_dir)
    mkdir(output_dir);
end

%% Station statistics

stats_file = fullfile(input_dir, 'PWV_statistics.csv');

if isfile(stats_file)

    fig = plot_bias_rmse(stats_file);

    save_figure(fig, ...
        fullfile(output_dir, 'Bias_RMSE.png'));

end

%% Individual stations

files = dir(fullfile(input_dir, '*_matched.csv'));

for i = 1:numel(files)

    station = erase(files(i).name, '_matched.csv');

    input_file = fullfile(input_dir, files(i).name);

    fprintf('[%d/%d] Plotting %s\n', ...
        i, numel(files), station);

    % Scatter plot
    fig = plot_pwv_scatter(input_file);

    save_figure(fig, fullfile(output_dir, ...
        [station '_scatter.png']));

    % Time series
    fig = plot_pwv_timeseries(input_file);

    save_figure(fig, fullfile(output_dir, ...
        [station '_timeseries.png']));

end

fprintf('Visualization completed.\n');

%% Export function

function save_figure(fig, filename)

    if isfile(filename)
        warning('File already exists. Skipped: %s', filename);
    else
        exportgraphics(fig, filename, 'Resolution', 300);
    end

    close(fig);

end
