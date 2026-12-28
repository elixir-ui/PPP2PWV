function pwv_mm = profile_to_pwv(q, p, Ps, allow_extrap)
% PROFILE_TO_PWV Retrieve PWV from specific humidity profiles.
%
% q            : Specific humidity [kg/kg]
% p            : Pressure levels [hPa]
% Ps           : Station pressure [hPa]
% allow_extrap : Allow lower-level extrapolation
%
% pwv_mm       : Precipitable water vapor [mm]

    if nargin < 4
        allow_extrap = true;
    end

    g = 9.80665;

    q = q(:);
    p = p(:);

    pwv_mm = NaN;

    % Remove invalid observations
    valid = isfinite(q) & isfinite(p) & q >= 0 & p > 0;

    q = q(valid);
    p = p(valid);

    if numel(q) < 2 || ~isfinite(Ps)
        return;
    end

    % Sort pressure levels in ascending order
    [p, idx] = sort(p);
    q = q(idx);

    if Ps <= p(1) || any(diff(p) <= 0)
        return;
    end

    % Interpolate humidity at station pressure
    if Ps <= p(end)

        qs = interp1(log(p), q, log(Ps), 'linear');

    elseif allow_extrap

        qs = interp1(log(p), q, log(Ps), ...
                     'linear', 'extrap');

    else
        return;
    end

    if ~isfinite(qs) || qs < 0
        return;
    end

    % Retain atmospheric layers above the station
    above = p < Ps;

    p = [p(above); Ps];
    q = [q(above); qs];

    % Convert hPa to Pa and integrate
    pwv_mm = trapz(p * 100, q) / g;

end
