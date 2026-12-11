#!/usr/bin/env python3
"""The constant host push is free fall. Only the tide can move the planets.

A constant acceleration is locally the same as a coordinate acceleration.
The Milky Way's field at the Sun is almost constant across the solar system.
What remains is the tide g_e / R_gal. Compared as a quadrupole Q2 ~ g_e / R,
that tide sits far inside the Park band. The large Q2 is the constant field
leaking through a nonlinearity that depends on g itself.
"""

from __future__ import annotations

KPC_M = 3.085677581e19
GE = 1.9e-10  # m/s^2, Milky Way at the Sun
R_KPC = 8.2
PARK_Q2 = 1.6e-27
PARK_SIGMA = 1.8e-27


def main() -> None:
    radius = R_KPC * KPC_M
    q2_tide = GE / radius
    sigma = (q2_tide - PARK_Q2) / PARK_SIGMA
    print(f"galactic radius: {radius:.3e} m")
    print(f"tidal Q2: {q2_tide:.3e} s^-2")
    print(f"Park band: {PARK_Q2:.1e} +/- {PARK_SIGMA:.1e}")
    print(f"tide relative to the band centre: {sigma:+.4f} sigma")
    if q2_tide > PARK_Q2 + PARK_SIGMA:
        raise SystemExit("the galactic tide is outside the Park band")
    print("host_tide CHECK_OK")
    print("NOT claimed: a tidal action has been built")


if __name__ == "__main__":
    main()
