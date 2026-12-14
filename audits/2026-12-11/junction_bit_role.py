#!/usr/bin/env python3
"""Numeric witness for the junction-bit role split.

The shared KMS factor leaves a = c*H unchanged. The one-sided divisor
c*H/(2*pi) is a different number. The latitude 1/(2*pi) is a different
number from the KMS ratio 1 and from every integer winding 2*pi*n in
the checked range.

NOT claimed: a spacetime component law for the chirality stress-energy,
a derivation of the latitude, a Madelung-to-Schrodinger equivalence,
or a match to a measured galactic acceleration.
"""

import math

PI = math.pi
LAT = 1.0 / (2.0 * PI)


def main() -> None:
    assert abs((1.0 / (2.0 * PI)) * (2.0 * PI) - 1.0) < 1e-15
    # Common factor: both temperatures scale by 1/(2*pi), equilibrium unchanged.
    hbar, c, H, kB = 1.0, 2.0, 3.0, 4.0
    a = c * H
    unruh = (hbar * a) / (2.0 * PI * c * kB)
    gh = (hbar * H) / (2.0 * PI * kB)
    stripped_u = (hbar * a) / (c * kB)
    stripped_g = (hbar * H) / kB
    assert abs(unruh - gh) < 1e-12
    assert abs(stripped_u - stripped_g) < 1e-12
    assert abs(unruh - stripped_u / (2.0 * PI)) < 1e-12
    # One-sided divisor is not the KMS law.
    one_sided = (c * H) / (2.0 * PI)
    assert one_sided != c * H
    assert abs(one_sided / (c * H) - LAT) < 1e-15
    # Latitude against the KMS ratio.
    assert LAT < 1.0
    assert LAT != 1.0
    # Windings n = -3..3 are neither the KMS ratio nor the latitude.
    for n in range(-3, 4):
        winding = 2.0 * PI * n
        assert winding != 1.0
        assert abs(winding - LAT) > 1e-6
    print("kms_ratio 1")
    print(f"latitude {LAT:.16f}")
    print(f"one_sided_over_kms {one_sided / (c * H):.16f}")
    print("junction_bit_role CHECK_OK")


if __name__ == "__main__":
    main()
