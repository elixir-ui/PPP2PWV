function Ps = station_pressure(P0, H0, Hs, T, q, levels)
% STATION_PRESSURE Estimate pressure at station elevation.
%
% P0     : ERA5 surface pressure [hPa]
% H0     : ERA5 terrain height [m]
% Hs     : Station height [m]
% T      : Temperature profile [K]
% q      : Specific humidity profile [kg/kg]
% levels : Pressure levels [hPa]

    g = 9.80665;
    Rd = 287.05;

    T = T(:);
    q = q(:);
    levels = levels(:);

    valid = isfinite(T) & isfinite(q) & ...
            isfinite(levels) & T > 100 & ...
            q >= 0 & levels > 0;

    if ~any(valid) || ~all(isfinite([P0,H0,Hs])) || P0 <= 0
        Ps = NaN;
        return;
    end

    T = T(valid);
    q = q(valid);
    levels = levels(valid);

    % Select the nearest pressure level
    [~, idx] = min(abs(levels - P0));

    % Virtual temperature
    Tv = T(idx) * (1 + 0.61 * q(idx));

    % Height correction
    Ps = P0 * exp(-g * (Hs - H0) / (Rd * Tv));

end
