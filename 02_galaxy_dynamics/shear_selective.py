#!/usr/bin/env python3
"""Effective shear-selective argument for the QUMOND acceleration.

A uniform external field g_e defines a direction e_hat. The scalar seen by
the interpolating function is

    Y_s = |g|^2 - 2(1-s)(e_hat·g)|g_e| + 2(1-s)|g_e|^2

For a split g = g_int + g_e this is |g_int|^2 + |g_e|^2 + 2 s g_int·g_e.
s = 1 is the ordinary magnitude. An explicit s = 0 keeps both magnitudes
and drops the angle. The chosen call, with s omitted, deletes the host:
Y = |g - g_e|^2. |g_e| = 0 returns |g|^2.

This is an effective operator on a fixed external-field background. It is
not a dynamical aether.
"""

from __future__ import annotations

import numpy as np

# Inside the Park 1σ band: at g_e = 1.9e-10, s = 0.533 gives +0.996σ.
S_CASSINI = 0.533
# Explicit s = 0 keeps |g_e|^2. The chosen operator omits s and deletes the host.
CHOSEN_S = 0.0


def _as_vec(v) -> np.ndarray:
    a = np.asarray(v, dtype=float)
    if a.shape[-1] != 3:
        raise ValueError("expected a 3-vector or an array of them")
    return a


def external_direction(g_e) -> np.ndarray:
    g_e = _as_vec(g_e)
    mag = np.linalg.norm(g_e, axis=-1, keepdims=True)
    return np.divide(g_e, mag, out=np.zeros_like(g_e), where=mag > 0)


def Y_s(g, g_e, s: float | None = None) -> np.ndarray:
    """Square magnitude seen by ν.

    s omitted: host deleted, |g - g_e|^2.
    s given: alignment family |g_int|^2 + |g_e|^2 + 2 s g_int·g_e.
    """
    g = _as_vec(g)
    g_e = _as_vec(g_e)
    single = g.ndim == 1 and g_e.ndim == 1
    if g.ndim == 1:
        g = g.reshape(1, 3)
    if g_e.ndim == 1:
        g_e = np.broadcast_to(g_e, g.shape)
    if s is None:
        internal = g - g_e
        out = np.sum(internal * internal, axis=-1)
        return float(out[0]) if single else out
    ge = np.linalg.norm(g_e, axis=-1)
    ehat = external_direction(g_e)
    g2 = np.sum(g * g, axis=-1)
    align = np.sum(ehat * g, axis=-1) * ge
    out = g2 - 2.0 * (1.0 - s) * align + 2.0 * (1.0 - s) * ge**2
    out = np.where(ge > 0, out, g2)
    return float(out[0]) if single else out


def split_identity(g_int, g_e, s: float = CHOSEN_S) -> float:
    """|g_int|^2 + |g_e|^2 + 2 s g_int·g_e, the expanded form of Y_s."""
    g_int = _as_vec(g_int)
    g_e = _as_vec(g_e)
    return float(np.dot(g_int, g_int) + np.dot(g_e, g_e) + 2.0 * s * np.dot(g_int, g_e))


def y_argument(g, g_e, s: float | None = None, a0: float = 1.0) -> float:
    """Positive square root of Y_s, in units of a0. This is the argument of ν."""
    if a0 <= 0:
        raise ValueError("a0 must be positive")
    return float(np.sqrt(max(float(Y_s(g, g_e, s)), 0.0)) / a0)


def self_check() -> None:
    g_int = np.array([0.2, -0.4, 0.1])
    g_e = np.array([0.0, 0.0, 1.5e-10])
    for s in (0.0, 0.534, 1.0):
        got = Y_s(g_int + g_e, g_e, s)
        want = split_identity(g_int, g_e, s)
        if abs(got - want) > 1e-28 * max(1.0, abs(want)):
            raise AssertionError((s, got, want))
    g = np.array([3.0, -1.0, 2.0])
    if abs(Y_s(g, np.zeros(3), 0.2) - float(np.dot(g, g))) > 1e-12:
        raise AssertionError("isolated limit")
    # QUMOND kinematic point: internal speed v^2 at angle xi to g_e.
    v2, xi, eta_n, s = 0.37, -0.4, 1.8, S_CASSINI
    g_int = np.array([v2 * np.sqrt(1 - xi**2), 0.0, v2 * xi])
    g_ext = np.array([0.0, 0.0, eta_n])
    y2 = Y_s(g_int + g_ext, g_ext, s)
    want = eta_n**2 + v2**2 + 2 * s * eta_n * v2 * xi
    if abs(y2 - want) > 1e-12:
        raise AssertionError((y2, want))
    if (
        abs(Y_s(g_int + g_e, g_e, 1.0) - float(np.dot(g_int + g_e, g_int + g_e)))
        > 1e-30
    ):
        raise AssertionError("s=1 is the full magnitude")
    chosen = float(Y_s(g_int + g_ext, g_ext))
    if abs(chosen - float(np.dot(g_int, g_int))) > 1e-12:
        raise AssertionError("chosen scalar did not delete the host")


if __name__ == "__main__":
    self_check()
    print("shear_selective CHECK_OK")
    print(f"CHOSEN_S={CHOSEN_S}  S_CASSINI={S_CASSINI}")
