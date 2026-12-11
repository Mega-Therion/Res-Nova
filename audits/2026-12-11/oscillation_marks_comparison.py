#!/usr/bin/env python3
"""Oscillation marks of mu_std against two frozen Hubble values.

Pre-registered gate, fixed before this arithmetic:
  The corpus working acceleration is 1.1607e-10 m/s^2.
  For a frozen H0, write a_H = c H.
  PASS iff that working acceleration lies within a factor of 2 of a_H
  or of a_H/2. Equivalently, a_H/4 <= a0 <= 2 a_H.
  The old divisor a_H/(2*pi) and the circle acceleration are printed.
  They are not pass conditions.
  No Hubble value is solved for. No rotation curve is fitted.
  A miss is the measurement.

Independent numerical check, before the gate is read:
  Central differences of mu(x) = x/sqrt(1+x^2).
  The log slope x mu'/mu at x=1 is 1/2.
  |mu''| on x>0 is largest at x=1/2.
"""

from __future__ import annotations

import math

C_M_S = 299_792_458.0
AU_M = 149_597_870_700.0
A0_WORKING = 1.1607e-10

FROZEN = (("Planck2018", 67.4), ("SH0ES2022", 73.04))


def mpc_m() -> float:
    pc = 648_000 / math.pi * AU_M
    return pc * 1e6


def h_si(h_km_s_mpc: float) -> float:
    return h_km_s_mpc * 1000.0 / mpc_m()


def mu(x: float) -> float:
    return x / math.sqrt(1.0 + x * x)


def fd_log_slope(x: float, h: float = 1e-6) -> float:
    dmu = (mu(x + h) - mu(x - h)) / (2.0 * h)
    return x * dmu / mu(x)


def fd_abs_second(x: float, h: float = 1e-4) -> float:
    return abs((mu(x + h) - 2.0 * mu(x) + mu(x - h)) / (h * h))


def analytic_second(x: float) -> float:
    return -3.0 * x / (1.0 + x * x) ** 2.5


def check_finite_differences() -> None:
    for x in (0.5, 1.0, 2.0):
        got = fd_log_slope(x)
        want = 1.0 / (1.0 + x * x)
        if abs(got - want) > 1e-8:
            raise SystemExit(f"log-slope check failed at x={x}: {got} vs {want}")
    if abs(fd_log_slope(1.0) - 0.5) > 1e-8:
        raise SystemExit("log slope at unit celerity is not 1/2")
    peak = fd_abs_second(0.5)
    analytic_peak = abs(analytic_second(0.5))
    if abs(peak - analytic_peak) > 1e-5:
        raise SystemExit(f"second-derivative check failed: {peak} vs {analytic_peak}")
    best_x = 0.5
    best = peak
    x = 0.02
    while x <= 2.0 + 1e-12:
        value = fd_abs_second(x)
        if value > best:
            best = value
            best_x = x
        x += 0.001
    if abs(best_x - 0.5) > 0.002:
        raise SystemExit(f"finite-difference bend peaks at {best_x}, not at 1/2")
    print(f"fd_log_slope_at_1 {fd_log_slope(1.0):.12e}")
    print(f"fd_abs_second_peak_x {best_x:.6f}")
    print(f"fd_abs_second_at_half {peak:.12e}")
    print("finite_difference CHECK_OK")


def gate(a_h: float) -> str:
    if a_h / 4.0 <= A0_WORKING <= 2.0 * a_h:
        return "PASS"
    return "FAIL"


def main() -> None:
    check_finite_differences()
    factor = 1.0 / math.sqrt(4.0 * math.pi**2 - 1.0)
    old = 1.0 / (2.0 * math.pi)
    print(f"circle_factor {factor:.12e}")
    print(f"two_pi_divisor {old:.12e}")
    any_pass = False
    for name, hubble in FROZEN:
        a_h = C_M_S * h_si(hubble)
        verdict = gate(a_h)
        any_pass = any_pass or verdict == "PASS"
        print(
            f"{name} H={hubble} a_H={a_h:.6e} "
            f"a0/a_H={A0_WORKING / a_h:.6f} "
            f"a0/(a_H/2)={A0_WORKING / (a_h / 2.0):.6f} "
            f"lower_a_H/4={a_h / 4.0:.6e} "
            f"circle={a_h * factor:.6e} "
            f"old_divisor={a_h * old:.6e} "
            f"gate={verdict}"
        )
    print("circle_and_old_divisor_are_not_pass_conditions")
    print(f"frozen_gate {'PASS' if any_pass else 'FAIL'}")


if __name__ == "__main__":
    main()
