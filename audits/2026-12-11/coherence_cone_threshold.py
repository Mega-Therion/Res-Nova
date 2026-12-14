#!/usr/bin/env python3
"""Numeric witness for the cone-angle/coherence-length boundary.

This is not a fit and not a derivation. It checks the algebra machine-proved in
05_lean_formalization/CoherenceCone.lean:

  cone_angle(a,aH) = 2 pi a/sqrt(a^2+aH^2) = 2 pi mu_std(a/aH)
  cone_angle = 1  <=>  mu_std(a/aH)=1/(2 pi)
                  <=>  a/aH = 1/sqrt(4 pi^2 - 1)
                  <=>  KMS wavelength c^2*2 pi/sqrt(a^2+aH^2)
                       equals Rindler radius c^2/a.

It also prints the convention-sensitive alternative: the e-folding length is
smaller than the KMS wavelength by exactly 2 pi, so e-fold/Rindler = a/A < 1
for every positive aH. Equality would require aH=0.
"""

from __future__ import annotations

import math
import random

C_M_S = 299_792_458.0
AU_M = 149_597_870_700.0


def mpc_m() -> float:
    pc = 648_000 / math.pi * AU_M
    return pc * 1e6


def h_si(h_km_s_mpc: float) -> float:
    return h_km_s_mpc * 1000.0 / mpc_m()


def mu(x: float) -> float:
    return x / math.sqrt(1.0 + x * x)


def cone_angle(a: float, ah: float) -> float:
    return 2.0 * math.pi * a / math.sqrt(a * a + ah * ah)


def lengths(c: float, a: float, ah: float) -> tuple[float, float, float]:
    eff = math.sqrt(a * a + ah * ah)
    rindler = c * c / a
    kms = 2.0 * math.pi * c * c / eff
    efold = c * c / eff
    return rindler, kms, efold


def check_random_pairs() -> None:
    rng = random.Random(20261211)
    worst_angle = 0.0
    worst_mu = 0.0
    for _ in range(200):
        a = 10 ** rng.uniform(-12, -8)
        ah = 10 ** rng.uniform(-12, -8)
        x = a / ah
        angle1 = cone_angle(a, ah)
        angle2 = 2.0 * math.pi * mu(x)
        err_angle = abs(angle1 - angle2) / max(angle1, angle2)
        worst_angle = max(worst_angle, err_angle)
        if abs(angle1 - 1.0) < 1e-12:
            err_mu = abs(mu(x) - 1.0 / (2.0 * math.pi))
            worst_mu = max(worst_mu, err_mu)
    if worst_angle > 2e-15:
        raise SystemExit(f"cone-angle/mu identity failed: relative error {worst_angle}")
    print(f"random_pair_cone_eq_2pi_mu_relerr {worst_angle:.3e}")
    print("random_pair CHECK_OK")


def main() -> None:
    check_random_pairs()
    x0 = 1.0 / math.sqrt(4.0 * math.pi * math.pi - 1.0)
    mu0 = mu(x0)
    angle0 = 2.0 * math.pi * mu0
    print(f"circle_celerity {x0:.15e}")
    print(f"mu_at_circle {mu0:.15e}")
    print(f"two_pi {2.0 * math.pi:.15e}")
    print(f"cone_angle_at_circle {angle0:.15e}")
    if abs(mu0 - 1.0 / (2.0 * math.pi)) > 2e-15:
        raise SystemExit("mu at circle is not 1/(2 pi)")
    if abs(angle0 - 1.0) > 2e-14:
        raise SystemExit("cone angle at circle is not one radian")

    c = C_M_S
    h0 = 67.4
    ah = c * h_si(h0)
    a = ah * x0
    rr, kms, ef = lengths(c, a, ah)
    print(f"planck67_4_aH {ah:.12e}")
    print(f"planck67_4_circle_a {a:.12e}")
    print(f"kms_over_rindler_at_circle {kms / rr:.15e}")
    print(f"efold_over_rindler_at_circle {ef / rr:.15e}")
    print(f"efold_over_kms {ef / kms:.15e}")
    if abs(kms / rr - 1.0) > 2e-14:
        raise SystemExit("KMS wavelength does not match Rindler radius at circle")
    if not ef < rr:
        raise SystemExit("e-fold length is not below the Rindler radius at circle")

    print("scan_efold_over_rindler_positive_x")
    for x in (0.01, 0.1, x0, 0.5, 1.0, 10.0):
        # In units aH=1, c=1, e-fold/Rindler = a/A = mu(x).
        print(f"x={x:.9f} ratio={mu(x):.9f}")
    print("efold_ratio_is_mu_below_one_for_positive_x")
    print("cone_boundary CHECK_OK")


if __name__ == "__main__":
    main()
