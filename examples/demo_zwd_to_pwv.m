clear;
clc;

% Synthetic input data

zwd_m = [0.10; 0.20; 0.30; NaN];

Ts_K = [280; 290; 300; 300];

% Retrieve PWV

[pwv_mm, Pi, Tm] = zwd_to_pwv(zwd_m, Ts_K);

% Display results

result = table(zwd_m, Ts_K, Tm, Pi, pwv_mm);

disp(result);

% Basic checks

assert(abs(pwv_mm(3) - 48.9277) < 1e-3);
assert(isnan(pwv_mm(4)));
