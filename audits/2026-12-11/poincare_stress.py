#!/usr/bin/env python3
"""Numeric witness for the Abraham / Poincaré momentum split.

The electromagnetic factor 4/3 plus the binding stress -1/3 equals 1.
The electromagnetic momentum alone is strictly larger for positive energy
and velocity. At c = 1 the booked momentum equals energy times velocity.

NOT claimed: a Maxwell integral, a derivation of tanh ψ = 1/(2π), or a
measured galactic acceleration.
"""


def main() -> None:
    from fractions import Fraction

    em = Fraction(4, 3)
    stress = Fraction(-1, 3)
    assert em + stress == 1
    assert em != 1
    assert em - 1 == -stress
    em_f = float(em)
    stress_f = float(stress)
    energy, velocity = 3.0, 2.0
    booked = em_f * energy * velocity + stress_f * energy * velocity
    assert abs(booked - energy * velocity) < 1e-12
    assert energy * velocity < em_f * energy * velocity
    print("poincare_stress CHECK_OK")


if __name__ == "__main__":
    main()
