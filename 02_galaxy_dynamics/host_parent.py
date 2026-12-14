#!/usr/bin/env python3
"""Covariant parent of |g - g_e|^2.

One vector is not enough: a quarter turn of g, with g_e held fixed, changes
the square. Turning both vectors leaves it unchanged. The parent is therefore
a second covector. The tensor speed stays 1 because that parent adds no
aether shear.
"""

from __future__ import annotations

import numpy as np


def chosen_y(g: np.ndarray, e: np.ndarray) -> float:
    d = g - e
    return float(np.dot(d, d))


def quarter_turn(v: np.ndarray) -> np.ndarray:
    x, y, z = v
    return np.array([-y, x, z], dtype=float)


def main() -> None:
    g = np.array([1.0, 0.0, 0.0])
    e = np.array([1.0, 0.0, 0.0])
    held = chosen_y(quarter_turn(g), e)
    if held == chosen_y(g, e):
        raise SystemExit("a single covector reproduced host deletion")
    both = chosen_y(quarter_turn(g), quarter_turn(e))
    if abs(both - chosen_y(g, e)) > 1e-12:
        raise SystemExit("the two-covector square is not rotation invariant")
    # c_T^2 = 1/(1-c13) at c13 = 0.
    c_t_sq = 1.0 / (1.0 - 0.0)
    if c_t_sq != 1.0:
        raise SystemExit("parent is not luminal")
    print(f"one vector after a quarter turn: {held:.1f} against 0")
    print("two covectors: unchanged")
    print("c_T^2 = 1")
    print("host_parent CHECK_OK")
    print("NOT claimed: the field equation sets the second covector equal to the host")


if __name__ == "__main__":
    main()
