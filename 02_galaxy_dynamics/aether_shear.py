#!/usr/bin/env python3
"""Einstein-aether shear and the tensor speed it produces.

The shear of a spatial velocity gradient ∂_i v_j is the traceless symmetric
part. A pure expansion has zero shear. The action density is c_σ σ:σ.

The corpus formula identifies that coefficient with c13:

    c_T^2 = 1 / (1 - c_σ)

so c_T = 1 if and only if c_σ = 0. GW170817 requires |c_T - 1| < 1e-15,
which forces |c_σ| below about 2e-15.
"""

from __future__ import annotations

import numpy as np

GW_BOUND = 1e-15

# GW170817 forces this. A nonzero value moves c_T off 1.
SHEAR_COEFFICIENT = 0.0


def shear(grad_v: np.ndarray) -> np.ndarray:
    """Traceless symmetric part of ∂_i v_j."""
    g = np.asarray(grad_v, dtype=float)
    if g.shape != (3, 3):
        raise ValueError("grad_v must be 3x3")
    sym = 0.5 * (g + g.T)
    expansion = np.trace(sym) / 3.0
    return sym - expansion * np.eye(3)


def shear_lagrangian(shear_coefficient: float, grad_v: np.ndarray) -> float:
    sigma = shear(grad_v)
    return float(shear_coefficient * np.sum(sigma * sigma))


def c_T(shear_coefficient: float) -> float:
    return (1.0 / (1.0 - shear_coefficient)) ** 0.5


def main() -> None:
    expansion = np.diag([0.2, 0.2, 0.2])
    if np.max(np.abs(shear(expansion))) > 1e-15:
        raise SystemExit("expansion produced shear")
    pure = np.array([[0.0, 0.3, 0.0], [0.3, 0.0, 0.0], [0.0, 0.0, 0.0]])
    sigma = shear(pure)
    if (
        abs(np.trace(sigma)) > 1e-15
        or abs(shear_lagrangian(1.0, pure) - 2 * 0.3**2) > 1e-12
    ):
        raise SystemExit((np.trace(sigma), shear_lagrangian(1.0, pure)))
    if SHEAR_COEFFICIENT != 0.0:
        raise SystemExit("the theory's shear coefficient is fixed at zero")
    if c_T(SHEAR_COEFFICIENT) != 1.0:
        raise SystemExit("c_σ = 0 is not luminal")
    # |1/sqrt(1-c) - 1| < 1e-15. For small c the deviation is about |c|/2.
    ceiling = 2e-15
    if abs(c_T(ceiling) - 1.0) > GW_BOUND * 1.01:
        raise SystemExit((c_T(ceiling) - 1.0))
    if abs(c_T(1e-6) - 1.0) < GW_BOUND:
        raise SystemExit("a ppm shear coupling should violate GW170817")
    print(f"SHEAR_COEFFICIENT={SHEAR_COEFFICIENT} -> c_T={c_T(SHEAR_COEFFICIENT):.1f}")
    print(f"|c_T({ceiling:.0e})-1|={abs(c_T(ceiling)-1):.3e}")
    print(f"|c_T(1e-6)-1|={abs(c_T(1e-6)-1):.3e}")
    print("aether_shear CHECK_OK")


if __name__ == "__main__":
    main()
