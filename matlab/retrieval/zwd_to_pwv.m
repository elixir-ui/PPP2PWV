function [pwv_mm, Pi, Tm] = zwd_to_pwv(zwd_m, Ts_K)
% ZWD_TO_PWV Convert GNSS ZWD to precipitable water vapor.
%
% Inputs:
%   zwd_m  - Zenith wet delay [m]
%   Ts_K   - Surface air temperature [K]
%
% Outputs:
%   pwv_mm - Precipitable water vapor [mm]
%   Pi     - ZWD-to-PWV conversion factor
%   Tm     - Weighted mean temperature [K]

    %% Physical constants

    Rv = 461.525;       % J/(kg K)
    rho_w = 1000;       % kg/m^3
    k2_prime = 22.1;    % K/hPa
    k3 = 373900;        % K^2/hPa

    %% Input validation

    validateattributes(zwd_m, {'numeric'}, {'real','nonempty'});
    validateattributes(Ts_K, {'numeric'}, {'real','nonempty'});

    if ~isequal(size(zwd_m), size(Ts_K))
        error('ZWD and temperature dimensions must match.');
    end

    zwd_m = double(zwd_m);
    Ts_K = double(Ts_K);

    zwd_m(~isfinite(zwd_m)) = NaN;
    Ts_K(~isfinite(Ts_K) | Ts_K <= 0) = NaN;

    %% Weighted mean temperature (Bevis model)

    Tm = 70.2 + 0.72 .* Ts_K;

    %% Conversion factor

    Pi = 1e8 ./ (rho_w * Rv .* (k2_prime + k3 ./ Tm));

    %% PWV retrieval

    pwv_mm = Pi .* zwd_m .* 1000;

end
