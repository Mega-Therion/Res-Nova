"""Isolated axisymmetric QUMOND projection. Units kpc and frozen a0."""

import hashlib
import json
from functools import lru_cache
from multiprocessing import Pool

import numpy as np
from scipy.linalg import solve_banded
from scipy.optimize import nnls
from scipy.special import ellipe, ellipk, eval_legendre, roots_legendre

import sparc_mu_shape_sweep as base
from sparc_paths import resolve_sparc_dir


def rings(R, z, radii, widths, weights):
    """Gradient of azimuthally averaged Plummer potentials; R > 0."""
    gr, gz = 0.0, 0.0
    for a, b, mass in zip(radii, widths, weights):
        if not mass:
            continue
        d = (R - a) ** 2 + z * z + b * b
        D = d + 4 * R * a
        m = 4 * R * a / D
        scale = mass / (np.pi * np.sqrt(D))
        E = ellipe(m) / d
        gr += scale * (ellipk(m) + (R * R - a * a - z * z - b * b) * E) / R
        gz += scale * 2 * z * E
    return gr, gz


@lru_cache(None)
def angular(n):
    x, wt = roots_legendre(n)
    mu, wt = (x + 1) / 2, wt / 2
    sin = np.sqrt(1 - mu**2)
    ell = np.arange(2, n + 1, 2)[:, None]
    L = ell * (ell + 1)
    P = eval_legendre(ell, mu)
    Pt = ell * (mu * P - eval_legendre(ell - 1, mu)) / sin
    norm = (2 * ell + 1) * wt
    return mu, sin, L, (P * norm).T, (Pt * norm / L).T, eval_legendre(ell[:, 0], 0.0)


def projector(r, field, n, pad=5):
    mu, sin, L, radial, polar, plane = angular(n)
    t = np.arange(np.log(r.min()) - pad, np.log(r.max()) + pad, 1 / n)
    s = np.exp(t)[:, None]
    R, Z = field(s * sin, s * mu)
    y = np.hypot(R, Z)
    ar, at = s * (R * sin + Z * mu), s * (R * mu - Z * sin)

    # w_l = d Phi_l/d log r - A_l. The monopole correction vanishes.
    def project(inverse):
        amp = inverse(y) / y - 1
        A = ((amp * ar) @ radial).T
        B = ((amp * at) @ polar).T
        rhs = L * (A - np.gradient(B, 1 / n, axis=1))
        w = np.zeros_like(rhs)
        band = np.empty((3, len(t) - 2))
        band[0] = n * n + n / 2
        band[2] = n * n - n / 2
        for i, eigen in enumerate(L[:, 0]):
            band[1] = -2 * n * n - eigen
            w[i, 1:-1] = solve_banded((1, 1), band, rhs[i, 1:-1])
        return np.interp(np.log(r), t, plane @ w) / r

    return project


def correction(r, field, inverse, n):
    return projector(r, field, n)(inverse)


def reconstruct(r, disk, bulge, thickness):
    parts = []
    for target, spherical in ((disk, False), (bulge, True)):
        if not np.any(target):
            continue
        a = np.geomspace(r.min() / 3, r.max() * 1.15, 72)
        b = a if spherical else thickness * a
        if spherical:
            a = np.zeros_like(a)
        basis = np.column_stack([rings(r, 0, [u], [v], [1])[0] for u, v in zip(a, b)])
        scale = np.maximum(abs(target), 0.05 * max(abs(target)))
        # Penalize excess mass, especially cancelling exterior rings.
        penalty = 0.01 / max(abs(target) * r**2)
        m = nnls(
            np.vstack((basis / scale[:, None], penalty * np.eye(len(a)))),
            np.r_[target / scale, np.zeros(len(a))],
            maxiter=2000,
        )[0]
        parts.extend(zip(a, b, m))
    args = tuple(zip(*parts))
    return lambda R, z: rings(R, z, *args)


@lru_cache(None)
def laws():
    models = {k: base.build_inverse(mu_fn=f) for k, f in base.RIVALS.items()}
    for p in (1, 1.5, 2, 2.5, 3):
        for k in (1, 1.25, 1.5, 1.75, 2):
            models[f"{p},{k}"] = base.build_inverse(pk=(p, k))
    return models


def fit(path):
    r, v, err, gas, stars, bul = np.loadtxt(path).T[:6]
    if len(r) < 5:
        return None
    unit = base.KMS**2 / (base.KPC * r * base.A0_FROZEN)
    disk = unit * (gas * abs(gas) + base.YD * stars * abs(stars))
    bulge = unit * base.YB * bul * abs(bul)
    y = disk + bulge
    mask = (y > 0) & (v > 0) & (err > 0)
    obs, sigma = (unit * v * v)[mask], (2 * unit * v * err)[mask]

    def score(g):
        return float(np.sum(((g - obs) / sigma) ** 2))

    result = {
        "points": int(mask.sum()),
        "baseline": {k: score(f(y[mask])) for k, f in laws().items()},
    }
    for h, n in ((0.15, 24), (0.15, 48), (0.15, 96), (0.08, 96), (0.25, 96)):
        field = reconstruct(r, disk, bulge, h)
        g = field(r[mask], 0)[0]
        project = projector(r[mask], field, n)
        scores = {}
        for k, f in laws().items():
            if h != 0.15 and k not in ("mu_simple", "mu_std", "1,1.75"):
                continue
            curl = project(f)
            alg = np.sign(g) * f(abs(g))
            scores[k] = [score(alg), score(alg + curl), score(f(y[mask]) + curl)]
        result[f"{h}/{n}"] = {
            "scores": scores,
            "rms_a0": float(np.mean((g - y[mask]) ** 2) ** 0.5),
        }
    return path.stem.split("_rotmod")[0], result


def summarize(data):
    rows = data["galaxies"]
    key = "0.15/96"
    delta = np.array(
        [
            x[key]["scores"]["mu_simple"][1] - x[key]["scores"]["mu_std"][1]
            for x in rows.values()
        ]
    )
    boot = np.random.default_rng(531).choice(delta, (20000, len(delta))).sum(axis=1)
    return dict(
        input_sha256=data["input_sha256"],
        baseline=data["baseline"],
        totals=data["totals"],
        simple_wins=int(sum(delta < 0)),
        bootstrap_percentiles=np.percentile(boot, [2.5, 50, 97.5]).tolist(),
        without_three_most_negative=float(np.sort(delta)[3:].sum()),
        galaxies={
            name: dict(
                points=row["points"],
                rms_a0=row[key]["rms_a0"],
                std=row[key]["scores"]["mu_std"][1],
                simple=row[key]["scores"]["mu_simple"][1],
            )
            for name, row in rows.items()
        },
    )


if __name__ == "__main__":
    sparc_dir = resolve_sparc_dir().resolve()
    files = [
        p.resolve()
        for p in sorted(sparc_dir.glob("*_rotmod.dat"))
        if p.resolve().parent == sparc_dir
    ]
    assert len(files) == 175
    with Pool(4) as pool:
        rows = dict(item for item in pool.map(fit, files, chunksize=1) if item)
    assert sum(x["points"] for x in rows.values()) == 3373
    totals = {}
    for key in next(iter(rows.values())):
        if "/" not in key:
            continue
        totals[key] = {
            k: np.sum([x[key]["scores"][k] for x in rows.values()], axis=0).tolist()
            for k in next(iter(rows.values()))[key]["scores"]
        }
    baseline = {k: sum(x["baseline"][k] for x in rows.values()) for k in laws()}
    digest = hashlib.sha256(b"".join(p.read_bytes() for p in files)).hexdigest()
    data = dict(input_sha256=digest, baseline=baseline, totals=totals, galaxies=rows)
    print(json.dumps(summarize(data), indent=2, allow_nan=False))
