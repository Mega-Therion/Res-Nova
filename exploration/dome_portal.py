"""Conditional real-singlet benchmark. Inputs in GeV, not a mass prediction."""

import json

import numpy as np
import sympy as sp


def portal(w, light=92.74, heavy=125.0, xi=0.09, v=246.22):
    if not (w > 0 and v > 0 and 0 < light < heavy and 0 <= xi <= 1):
        raise ValueError("invalid vev, mass ordering or mixing")
    c, s = np.sqrt(1 - xi), np.sqrt(xi)
    a = (c * c * heavy**2 + s * s * light**2) / (2 * v * v)
    b = (s * s * heavy**2 + c * c * light**2) / (2 * w * w)
    g = c * s * (heavy**2 - light**2) / (v * w)
    masses, vec = np.linalg.eigh(
        [[2 * a * v * v, g * v * w], [g * v * w, 2 * b * w * w]]
    )
    return dict(
        w=w,
        lambda_H=a,
        lambda_S=b,
        portal=g,
        det_quartic=4 * a * b - g * g,
        masses=np.sqrt(masses).tolist(),
        doublet_fraction_light=vec[0, 0] ** 2,
        hhh_over_SM=c**3 + s**3 * v / w,
        mu125=c * c,
        mu_light=s * s,
    )


if __name__ == "__main__":
    h, t, v, w, a, b, g = sp.symbols("h t v w a b g", real=True)
    X, Y = (v + h) ** 2 - v**2, (w + t) ** 2 - w**2
    V = (a * X**2 + b * Y**2 + g * X * Y) / 4
    H = sp.hessian(V, (h, t)).subs({h: 0, t: 0})
    assert H == sp.Matrix([[2 * a * v * v, g * v * w], [g * v * w, 2 * b * w * w]])
    assert sp.expand(H.det() - v * v * w * w * (4 * a * b - g * g)) == 0
    c, s, m, light_sq, z = sp.symbols("c s m light_sq z")
    ray = V.subs(
        {
            h: c * z,
            t: s * z,
            a: (c * c * m + s * s * light_sq) / (2 * v * v),
            b: (s * s * m + c * c * light_sq) / (2 * w * w),
            g: c * s * (m - light_sq) / (v * w),
        }
    )
    assert (
        sp.simplify(
            sp.diff(ray, z, 3).subs(z, 0)
            - 3 * m * (c * c + s * s) * (c**3 / v + s**3 / w)
        )
        == 0
    )
    print(json.dumps([portal(w) for w in (100, 500, 1000)], indent=2))
