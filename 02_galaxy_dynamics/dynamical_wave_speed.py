#!/usr/bin/env python3
"""Tensor speed of the dynamical angle field.

c_T^2 = 1/(1 - c13), the corpus formula. The written action couples θ as a
scalar, so c13 = 0 and c_T = 1. GW170817 allows |c_T - 1| < 1e-15.
"""


def c_T_sq(c13: float) -> float:
    return 1.0 / (1.0 - c13)


def main() -> None:
    speed = c_T_sq(0.0)
    assert speed == 1.0
    deviation = abs(speed**0.5 - 1.0)
    assert deviation < 1e-15
    # A percent-level shear coupling is not luminal.
    assert abs(c_T_sq(0.01) - 1.0) > 1e-4
    print(f"c13=0  c_T={speed**0.5:.1f}  |c_T-1|={deviation:.1e}")
    print("dynamical_wave_speed CHECK_OK")


if __name__ == "__main__":
    main()
