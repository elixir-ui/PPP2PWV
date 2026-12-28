function [hourly_zwd, hourly_counts] = extract_hourly_zwd(input_file, output_file)
% EXTRACT_HOURLY_ZWD Extract hourly mean ZWD from PRIDE PPP-AR output.
%
% Inputs:
%   input_file  - Daily PRIDE tropospheric parameter file
%   output_file - Output text file (optional)
%
% Outputs:
%   hourly_zwd    - 24-by-1 hourly mean ZWD
%   hourly_counts - 24-by-1 valid epoch counts
%
% Method:
%   ZWD = ZWDini + ZWDcor
%
% Note:
%   The input file should contain observations from one day.
%   Missing hours are represented by NaN.
%
% Example:
%   [zwd, counts] = extract_hourly_zwd('input.txt', 'output.txt');

    %% 1. Check input file

    if nargin < 1
        error('An input file is required.');
    end

    if ~isfile(input_file)
        error('Input file not found: %s', input_file);
    end

    if nargin < 2
        output_file = 'zwd_hourly_avg.txt';
    end

    %% 2. Read input file

    fid = fopen(input_file, 'r');

    if fid == -1
        error('Cannot open input file: %s', input_file);
    end

    cleanup_in = onCleanup(@() fclose(fid));

    content = textscan(fid, '%s', 'Delimiter', '\n');
    content = content{1};

    clear cleanup_in;

    %% 3. Locate data header

    header_idx = find( ...
        contains(content, 'Year') & ...
        contains(content, 'Hour') & ...
        contains(content, 'ZWDini') & ...
        contains(content, 'ZWDcor'), 1);

    if isempty(header_idx)
        error('Tropospheric data header not found.');
    end

    %% 4. Extract epoch-wise ZWD

    n = numel(content) - header_idx;

    hours = nan(n, 1);
    zwd = nan(n, 1);

    for i = 1:n

        line = strtrim(content{header_idx + i});

        if isempty(line) || startsWith(line, '*') || ...
                startsWith(line, '#')
            continue;
        end

        parts = regexp(line, '\s+', 'split');

        if numel(parts) < 9
            continue;
        end

        h = str2double(parts{4});
        zwd_ini = str2double(parts{8});
        zwd_cor = str2double(parts{9});

        if ~all(isfinite([h, zwd_ini, zwd_cor]))
            continue;
        end

        if h < 0 || h > 23 || h ~= floor(h)
            continue;
        end

        hours(i) = h;
        zwd(i) = zwd_ini + zwd_cor;

    end

    %% 5. Calculate hourly statistics

    valid = isfinite(hours) & isfinite(zwd);

    hours = hours(valid);
    zwd = zwd(valid);

    if isempty(zwd)
        warning('No valid ZWD observations found.');
    end

    hourly_counts = accumarray( ...
        hours + 1, ones(size(hours)), [24, 1], @sum, 0);

    hourly_zwd = accumarray( ...
        hours + 1, zwd, [24, 1], @mean, NaN);

    %% 6. Save hourly results

    if ~isempty(output_file)

        if isfile(output_file)
            error('Output file already exists: %s', output_file);
        end

        fid_out = fopen(output_file, 'w');

        if fid_out == -1
            error('Cannot create output file: %s', output_file);
        end

        cleanup_out = onCleanup(@() fclose(fid_out));

        fprintf(fid_out, '%.6f\n', hourly_zwd);

        clear cleanup_out;

        fprintf('[INFO] Output: %s\n', output_file);

    end

    %% 7. Processing summary

    fprintf('[INFO] Valid epochs: %d\n', sum(hourly_counts));
    fprintf('[INFO] Valid hours: %d/24\n', sum(hourly_counts > 0));

end
