function summary = batch_compare_pwv(gnss_dir, era5_dir, out_dir)
% BATCH_COMPARE_PWV Compare multiple GNSS and ERA5 stations.

    if ~isfolder(out_dir)
        mkdir(out_dir);
    end

    files = dir(fullfile(gnss_dir, '*_GNSS_PWV.csv'));

    if isempty(files)
        error('No GNSS PWV files found.');
    end

    results = cell(numel(files), 1);

    for i = 1:numel(files)

        station = erase(files(i).name, '_GNSS_PWV.csv');

        gnss_file = fullfile(gnss_dir, files(i).name);

        era5_file = fullfile(era5_dir, ...
            [station '_ERA5_PWV.csv']);

        if ~isfile(era5_file)
            warning('Missing ERA5 data: %s', station);
            continue;
        end

        try

            % Read hourly PWV data
            gnss = readtimetable(gnss_file);
            era5 = readtimetable(era5_file);

            % Compare PWV
            [metrics, matched] = compare_pwv(gnss, era5);

            % Add station name
            metrics = addvars(metrics, string(station), ...
                'Before', 1, ...
                'NewVariableNames', 'Station');

            % Save matched observations
            output = fullfile(out_dir, ...
                [station '_matched.csv']);

            if isfile(output)
                error('Output file already exists.');
            end

            writetimetable(matched, output);

            results{i} = metrics;

            fprintf('[%d/%d] %s completed\n', ...
                i, numel(files), station);

        catch ME
            warning('%s: %s', station, ME.message);
        end

    end

    valid = ~cellfun(@isempty, results);

    if ~any(valid)
        error('No stations were successfully processed.');
    end

    summary = vertcat(results{valid});

    output = fullfile(out_dir, 'PWV_statistics.csv');

    if isfile(output)
        error('Summary file already exists.');
    end

    writetable(summary, output);

    disp(summary);

end
