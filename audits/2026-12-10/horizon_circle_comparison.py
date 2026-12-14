#!/usr/bin/env python3
"""Compare the thermal-circle acceleration with the working galactic a0.

Algebra, proved in HorizonCircle.lean:
    a_H = c H
    a_* = c H / sqrt(4 π² - 1)
    a_* is not c H / (2 π)

This script only converts published H0 values into SI accelerations.
It does not fit H0 and it does not identify a_* with the SPARC a0.
"""

from __future__ import annotations

import math

C_M_S = 299_792_458.0
AU_M = 149_597_870_700.0
A0_WORKING = 1.1607e-10  # μ_std working value recorded in the corpus


def mpc_m() -> float:
    pc = 648_000 / math.pi * AU_M
    return pc * 1e6


def h_si(h_km_s_mpc: float) -> float:
    return h_km_s_mpc * 1000.0 / mpc_m()


def main() -> None:
    factor = 1.0 / math.sqrt(4.0 * math.pi**2 - 1.0)
    old = 1.0 / (2.0 * math.pi)
    print(f"circle_factor {factor:.12e}")
    print(f"two_pi_divisor {old:.12e}")
    print(f"circle_over_divisor {factor / old:.12f}")
    for name, hubble in (("Planck2018", 67.4), ("SH0ES2022", 73.04), ("H70", 70.0)):
        a_h = C_M_S * h_si(hubble)
        a_circle = a_h * factor
        a_div = a_h * old
        print(
            f"{name} H={hubble} "
            f"a_circle={a_circle:.6e} a_divisor={a_div:.6e} "
            f"circle/a0={a_circle / A0_WORKING:.6f}"
        )
    h_circle = A0_WORKING * mpc_m() / (C_M_S * 1000.0 * factor)
    h_div = A0_WORKING * mpc_m() / (C_M_S * 1000.0 * old)
    print(f"H_if_a_star_equals_working_a0 {h_circle:.6f}")
    print(f"H_if_divisor_equals_working_a0 {h_div:.6f}")


if __name__ == "__main__":
    main()
