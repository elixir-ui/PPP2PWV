function result = calculate_era5_pwv( ...
    time, T, q, sp, levels, H0, Hs)
% CALCULATE_ERA5_PWV Retrieve station-level ERA5 PWV.
%
% T, q   : [time × pressure levels]
% sp     : Surface pressure [Pa]
% levels : Pressure levels [hPa]
% H0, Hs : ERA5 and station heights [m]

    n = numel(time);

    Ps = nan(n, 1);
    pwv = nan(n, 1);

    assert(isequal(size(T), size(q)), ...
        'Temperature and humidity dimensions must match.');

    assert(size(T, 1) == n && numel(sp) == n);
    assert(size(T, 2) == numel(levels));

    for i = 1:n

        % Station pressure correction
        Ps(i) = station_pressure( ...
            sp(i) / 100, H0, Hs, ...
            T(i,:), q(i,:), levels);

        % Vertical integration
        pwv(i) = profile_to_pwv( ...
            q(i,:), levels, Ps(i), true);

    end

    % Store results
    result = timetable( ...
        time(:), sp(:), Ps, pwv, ...
        'VariableNames', ...
        {'SP_Pa', 'Ps_hPa', 'ERA5_PWV_mm'});

end
