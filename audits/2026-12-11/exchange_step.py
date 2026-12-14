#!/usr/bin/env python3
"""Numeric witness for the one-contact energy exchange.

A drop is a source. A held energy with a foreign datum is a constraint.
A held energy whose datum repeats the energy is redundant.

NOT claimed: a spacetime component law, a Madelung equivalence, a derivation
of the latitude, or a measured galactic acceleration.
"""


def role(before: float, after: float, datum: float) -> str:
    drop = before - after
    if drop != 0.0:
        return "source"
    if datum != before:
        return "constraint"
    return "redundant"


def main() -> None:
    assert role(5.0, 3.0, 0.0) == "source"
    assert role(5.0, 5.0, 1.0) == "constraint"
    assert role(5.0, 5.0, 5.0) == "redundant"
    assert abs((5.0 - 5.0)) < 1e-15
    assert abs((5.0 - 3.0) - 2.0) < 1e-15
    print("exchange_step CHECK_OK")


if __name__ == "__main__":
    main()
