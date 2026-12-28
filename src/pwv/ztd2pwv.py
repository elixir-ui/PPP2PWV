"""
PPP2PWV
Basic ZTD to PWV conversion example.

All input values in the demonstration are synthetic.
"""

import math


def calculate_zwd(ztd_m, zhd_m):
    """
    Calculate zenith wet delay.

    Parameters
    ----------
    ztd_m : float
        Zenith total delay in meters.
    zhd_m : float
        Zenith hydrostatic delay in meters.

    Returns
    -------
    float
        Zenith wet delay in meters.
    """

    if not all(math.isfinite(x) for x in (ztd_m, zhd_m)):
        raise ValueError("Delay values must be finite.")

    if ztd_m < 0 or zhd_m < 0:
        raise ValueError("Delay values must be non-negative.")

    zwd_m = ztd_m - zhd_m

    if zwd_m < 0:
        raise ValueError("ZWD is negative. Check input data.")

    return zwd_m


def calculate_pwv(zwd_m, pi):
    """
    Convert ZWD to PWV.

    Parameters
    ----------
    zwd_m : float
        Zenith wet delay in meters.
    pi : float
        Dimensionless conversion factor.

    Returns
    -------
    float
        Precipitable water vapor in millimeters.
    """

    if not math.isfinite(zwd_m) or zwd_m < 0:
        raise ValueError("Invalid ZWD.")

    if not math.isfinite(pi) or pi <= 0:
        raise ValueError("Invalid conversion factor.")

    return zwd_m * pi * 1000.0


def main():
    """Run a synthetic demonstration."""

    ztd_m = 2.45
    zhd_m = 2.30
    pi = 0.15

    zwd_m = calculate_zwd(ztd_m, zhd_m)
    pwv_mm = calculate_pwv(zwd_m, pi)

    print("=" * 35)
    print("PPP2PWV Synthetic Demonstration")
    print("=" * 35)
    print(f"ZTD : {ztd_m:.4f} m")
    print(f"ZHD : {zhd_m:.4f} m")
    print(f"ZWD : {zwd_m:.4f} m")
    print(f"Pi  : {pi:.4f}")
    print(f"PWV : {pwv_mm:.2f} mm")
    print("=" * 35)


if __name__ == "__main__":
    main()
