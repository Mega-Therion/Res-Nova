"""Fixed-lapse spherical scalar experiment, c=1, Mpc. Not a merger."""

import json
from multiprocessing import Pool

import numpy as np
from scipy.integrate import solve_ivp

KB, Q0, Z0, K2 = 0.5, 0.1, 0.0003, 11.844220944538474
C = 2 - KB
S = 2 * 1.2e-10 * 3.085677581e22 / 299792458.0**2
Gyr = 306.6014


def gain(ratio, amplitude):
    """One period of cosh(A cos t), canonical pair (field, momentum)."""

    def rhs(t, x):
        q, p = x.reshape(2, 2)
        return np.r_[p / np.cosh(amplitude * np.cos(t)), -(ratio**2) * q]

    sol = solve_ivp(
        rhs, (0, np.pi), np.eye(2).ravel(), method="DOP853", rtol=1e-11, atol=1e-13
    )
    M = sol.y[:, -1].reshape(2, 2)
    assert sol.success and abs(np.linalg.det(M) - 1) < 1e-8
    return float(max(abs(np.linalg.eigvals(M))))


def flux(g):
    return C * g * (1 + abs(g) / np.hypot(g, S))


def potential(g):
    return C / 2 * (g * g + abs(g) * np.hypot(g, S) - S * S * np.arcsinh(abs(g) / S))


def evolve(dx, k, depth, duration=Gyr):
    r = np.arange(round(128 / dx) + 1) * dx
    vol = np.diff(r**3) / 3
    N = 1 - depth / np.hypot(1, r)
    Nc = (N[1:] + N[:-1]) / 2
    acc = depth * r / (1 + r * r) ** 1.5 / N
    lo, hi = 0 * r, acc.copy()
    for _ in range(52):
        mid = (lo + hi) / 2
        low = flux(mid) < C * acc
        lo, hi = np.where(low, mid, lo), np.where(low, hi, mid)
    static = (lo + hi) / 2
    bg = 2e-7 * Q0 / Z0
    z = ((Q0 + Z0 * np.arcsinh(bg)) / Nc - Q0) / Z0
    # Evolve differences from the zero radial current solution.
    p = 200 * bg * np.exp(-0.5 * (k * (r[1:] - dx / 2)) ** 2)
    g = np.zeros_like(r)
    ref = np.sinh(z)
    steps = int(np.ceil(duration / (0.4 * dx)))
    dt = duration / steps
    inside = r[1:] <= 1

    def energy():
        dz = np.arcsinh(ref + p) - z
        kinetic = (
            2
            * K2
            * Z0**2
            * ((ref + p) * dz - 2 * np.sinh(z + dz / 2) * np.sinh(dz / 2))
        )
        grad = (
            N
            * r
            * r
            * dx
            * (potential(static + g) - potential(static) - flux(static) * g)
        )
        return Nc * vol * kinetic + (grad[1:] + grad[:-1]) / 2

    def rate():
        F = N * r * r * (flux(static + g) - flux(static))
        return np.diff(F) / (vol * 2 * K2 * Z0)

    def wave_pressure():
        # Spatial trace of the fluctuation action with prescribed background.
        dz = np.arcsinh(ref + p) - z
        dK = 2 * K2 * Z0**2 * (2 * np.sinh(z + dz / 2) * np.sinh(dz / 2) - ref * dz)
        dW = potential(static + g) - potential(static) - flux(static) * g
        face = N * r * r * dx * (-dW + g * (flux(static + g) - flux(static)) / 3)
        return Nc * vol * dK + (face[1:] + face[:-1]) / 2

    init = energy()
    initial = init[inside].sum()
    err = 0.0
    peak = float(abs(np.arcsinh(ref + p)).max())
    pressure_sum = energy_sum = 0.0
    history = {}
    check = {round(t / dt): t for t in (1, 2, 4, 8, 16, 64, duration) if t <= duration}
    dp = rate()
    for i in range(1, steps + 1):
        p += dt / 2 * dp
        velocity = Nc * Z0 * (np.arcsinh(ref + p) - z)
        g[1:-1] += dt / dx * np.diff(velocity)
        dp = rate()
        p += dt / 2 * dp
        if i in check or i % 20 == 0 or (i * dt <= 16 and i % 2 == 0):
            E = energy()
            assert np.isfinite(E).all()
            peak = max(peak, float(abs(np.arcsinh(ref + p)).max()))
            err = max(err, float(abs(E.sum() / init.sum() - 1)))
            if i * dt <= 16 and i % 2 == 0:
                pressure_sum += wave_pressure()[inside].sum()
                energy_sum += E[inside].sum()
            if i in check:
                history[str(check[i])] = float(E[inside].sum() / initial)
    return dict(
        dx=dx,
        k=k,
        depth=depth,
        max_energy_error=err,
        max_Z=peak,
        wave_pressure_ratio=float(pressure_sum / energy_sum),
        inside_final=history[str(duration)],
        inside=history,
    )


if __name__ == "__main__":
    with Pool(4) as pool:
        runs = pool.starmap(
            evolve,
            [
                (dx, k, d)
                for dx in (0.05, 0.025)
                for k in (1, 3, 5)
                for d in (1e-4, 1e-3)
            ],
        )
    print(
        json.dumps(
            dict(
                radial=runs,
                floquet={
                    str(a): {
                        str(q): gain(q, a)
                        for q in (0.8, 0.9, 1.0, 1.014, 1.1, 1.2, 1.3)
                    }
                    for a in (0.0, 0.33, 1.0)
                },
            ),
            indent=2,
        )
    )
