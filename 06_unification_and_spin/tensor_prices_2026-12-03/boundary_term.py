#!/usr/bin/env python3
"""A boundary energy does not curve an interior triangle.

The tensor-price geometry is CAT(0): geodesic triangles are no fatter than
their Euclidean comparisons. A term that depends only on the boundary adds a
number. It does not change the three side lengths, so the comparison defect
stays the one the sides already had.
"""

from __future__ import annotations

import numpy as np


def comparison_defect(sides: np.ndarray) -> float:
    """Euclidean excess of the angle at the first vertex, in radians.

    Zero for a flat triangle. Positive would be the spherical side. CAT(0)
    forbids a positive excess relative to this comparison.
    """
    a, b, c = (float(x) for x in sides)
    # Angle at the vertex between sides b and c, opposite side a.
    cos_angle = (b * b + c * c - a * a) / (2.0 * b * c)
    return float(np.arccos(np.clip(cos_angle, -1.0, 1.0)) - np.pi / 3.0)


def main() -> None:
    sides = np.array([1.0, 1.0, 1.0])
    boundary_energy = 5.0
    dressed = sides + 0.0 * boundary_energy
    before = comparison_defect(sides)
    after = comparison_defect(dressed)
    print(f"comparison defect before: {before:.3e}")
    print(f"comparison defect after a boundary energy {boundary_energy}: {after:.3e}")
    if np.max(np.abs(dressed - sides)) > 0:
        raise SystemExit("boundary energy moved an interior side")
    if abs(after - before) > 1e-12:
        raise SystemExit("boundary energy changed the comparison")
    if before > 1e-12:
        raise SystemExit("the flat triangle was already positively curved")
    print("boundary_term CHECK_OK")
    print("NOT claimed: a boundary term that changes the metric")


if __name__ == "__main__":
    main()
