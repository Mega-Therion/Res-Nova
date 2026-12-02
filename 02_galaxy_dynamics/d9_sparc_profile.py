#!/usr/bin/env python3
"""Profile the live D9 scalar-channel total response against pinned SPARC data.

Live D9 branch:
    J'_std = lambda_s * mu_std(u)
    u = g_phi / ((1 + lambda_s) a0)
Restricted spherical/aligned/quasistatic/mass-negligible equations:
    y = g_N/a0 = (1+lambda_s)^2 u mu_std(u)
    x = g_total/a0 = (1+lambda_s) u (1 + lambda_s mu_std(u))

This tests the TOTAL acceleration, not the scalar acceleration alone.
lambda_s=0 must reproduce the empirical total-law mu_std reference exactly.
The test does not claim validity for nonspherical systems, external fields,
finite AeST mass, lensing, or cosmology.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import math
import statistics
from pathlib import Path
from typing import Any

import numpy as np
from scipy.optimize import minimize

C_LIGHT = 2.998e8
H0_SI = 67.4 * 1000 / 3.086e22
A0_HORIZON = C_LIGHT * H0_SI / (2 * math.pi)
A0_MOND = 1.2e-10
KPC_TO_M = 3.086e19
KM_TO_M = 1000.0
YD_MEAN, YD_STD = 0.5, 0.125
YB_MEAN, YB_STD = 0.7, 0.175
FD_STD = 0.10
SEED = 20261201
EXPECTED_MANIFEST_SHA256 = "e78c1d6883a7843ca69a6a6f23ebad228e4a362c4861e9cd81a01c43fae9a4e7"


def load_galaxies(data_dir: Path) -> list[dict[str, Any]]:
    """Match parameter_ledger.py parser, mask, and bulge classification."""
    galaxies: list[dict[str, Any]] = []
    for path in sorted(data_dir.glob("*_rotmod.dat")):
        rows: list[list[float]] = []
        for line in path.read_text(errors="replace").splitlines():
            if not line.strip() or line.lstrip().startswith("#"):
                continue
            cols = line.split()
            if len(cols) < 6:
                continue
            try:
                rows.append([float(v) for v in cols[:6]])
            except ValueError:
                continue
        if len(rows) < 5:
            continue
        arr = np.asarray(rows, dtype=float)
        r, vobs, verr, vgas, vdisk, vbul = arr.T
        mask = (r > 0) & (verr > 0) & (vobs > 0)
        if int(mask.sum()) < 5:
            continue
        r, vobs, verr = r[mask], vobs[mask], verr[mask]
        vgas, vdisk, vbul = vgas[mask], vdisk[mask], vbul[mask]
        galaxies.append({
            "name": path.name.removesuffix("_rotmod.dat"),
            "r": r, "vobs": vobs, "verr": verr,
            "vgas": vgas, "vdisk": vdisk, "vbul": vbul,
            "has_bulge": bool(np.any(np.abs(vbul) > 0)),
            "n_points": int(mask.sum()),
        })
    return galaxies


def verify_data_manifest(data_dir: Path, repo_root: Path) -> dict[str, Any]:
    manifest = repo_root / "VERIFICATION_RUN_001/02_sparc_strict_135/RAW_DATA_MANIFEST.sha256"
    if not manifest.is_file():
        raise FileNotFoundError(f"Missing pinned SPARC manifest: {manifest}")
    expected: dict[str, str] = {}
    for line in manifest.read_text().splitlines():
        fields = line.split(maxsplit=1)
        if len(fields) == 2:
            expected[fields[1].strip()] = fields[0].strip()
    actual_paths = sorted(data_dir.glob("*_rotmod.dat"))
    actual_names = {p.name for p in actual_paths}
    expected_names = {name for name in expected if name.endswith("_rotmod.dat")}
    missing = sorted(expected_names - actual_names)
    extra = sorted(actual_names - expected_names)
    mismatches = []
    for path in actual_paths:
        want = expected.get(path.name)
        if want is None:
            continue
        got = hashlib.sha256(path.read_bytes()).hexdigest()
        if got != want:
            mismatches.append({"file": path.name, "expected": want, "actual": got})
    manifest_sha = hashlib.sha256(manifest.read_bytes()).hexdigest()
    result = {
        "manifest_path": str(manifest.relative_to(repo_root)),
        "manifest_sha256": manifest_sha,
        "manifest_sha256_matches_2026_11_19_receipt": manifest_sha == EXPECTED_MANIFEST_SHA256,
        "expected_files": len(expected_names),
        "actual_files": len(actual_names),
        "missing_files": missing,
        "extra_files": extra,
        "sha256_mismatches": mismatches,
    }
    if missing or extra or mismatches or len(actual_names) != 175:
        raise RuntimeError("SPARC dataset failed pinned-manifest verification: " + json.dumps(result))
    return result


def mu_std(x: np.ndarray) -> np.ndarray:
    return x / np.sqrt(1.0 + x * x)


def d9_total_acceleration(g_bar: np.ndarray, a0: float, lambda_s: float) -> np.ndarray:
    """Restricted D9 scalar-channel total acceleration from its parametric y(u)."""
    if lambda_s < 0:
        raise ValueError("lambda_s must be nonnegative")
    y = np.maximum(g_bar, 0.0) / a0
    q = y / ((1.0 + lambda_s) ** 2)
    u2 = 0.5 * (q * q + q * np.sqrt(q * q + 4.0))
    u = np.sqrt(u2)
    mu = mu_std(u)
    x_total = (1.0 + lambda_s) * u * (1.0 + lambda_s * mu)
    return a0 * x_total


def total_law_acceleration(g_bar: np.ndarray, a0: float) -> np.ndarray:
    """Reference total-law acceleration y=x*mu_std(x), algebraically inverted."""
    y = np.maximum(g_bar, 0.0) / a0
    x2 = 0.5 * y * y + np.sqrt(0.25 * y**4 + y * y)
    return a0 * np.sqrt(x2)


def baryon_sq(g: dict, yd: float, yb: float, fd: float) -> np.ndarray:
    scale = math.sqrt(fd)
    vg, vd, vb = g["vgas"] * scale, g["vdisk"] * scale, g["vbul"] * scale
    return np.maximum(vg * np.abs(vg) + yd * vd**2 + yb * vb**2, 1e-12)


def predict_velocity(g: dict, a0: float, lambda_s: float,
                     yd: float, yb: float, fd: float) -> np.ndarray:
    vb2 = baryon_sq(g, yd, yb, fd)
    r_m = g["r"] * fd * KPC_TO_M
    g_bar = vb2 * KM_TO_M**2 / r_m
    g_total = d9_total_acceleration(g_bar, a0, lambda_s)
    return np.sqrt(np.maximum(vb2 * g_total / np.maximum(g_bar, 1e-30), 0.0))


def chi2_data(g: dict, prediction: np.ndarray) -> float:
    return float(np.sum(((g["vobs"] - prediction) / g["verr"]) ** 2))


def summarize(per_galaxy: list[float], total_chi2: float, total_points: int) -> dict[str, Any]:
    vals = sorted(per_galaxy)
    return {
        "n_galaxies": len(vals),
        "n_points": total_points,
        "median_reduced_chi2": float(statistics.median(vals)),
        "mean_reduced_chi2": float(statistics.mean(vals)),
        "aggregate_chi2_per_point": float(total_chi2 / total_points),
        "fraction_under_1": int(sum(v < 1.0 for v in vals)),
        "fraction_under_2": int(sum(v < 2.0 for v in vals)),
        "fraction_under_5": int(sum(v < 5.0 for v in vals)),
    }


def fixed_ml_metrics(galaxies: list[dict], a0: float, lambda_s: float,
                     yd: float = YD_MEAN, yb: float = YB_MEAN) -> dict[str, Any]:
    per_galaxy, total_chi2, total_points = [], 0.0, 0
    for g in galaxies:
        yb_use = yb if g["has_bulge"] else 0.0
        vp = predict_velocity(g, a0, lambda_s, yd, yb_use, 1.0)
        c2 = chi2_data(g, vp)
        per_galaxy.append(c2 / g["n_points"])
        total_chi2 += c2
        total_points += g["n_points"]
    return summarize(per_galaxy, total_chi2, total_points)


def deterministic_split(galaxies: list[dict]) -> tuple[list[dict], list[dict]]:
    train, heldout = [], []
    for g in galaxies:
        token = hashlib.sha256(f"{SEED}:{g['name']}".encode()).hexdigest()[:8]
        (heldout if int(token, 16) % 5 == 0 else train).append(g)
    if not train or not heldout:
        raise RuntimeError("Deterministic split produced an empty partition")
    return train, heldout


def strict_profile(galaxies: list[dict], a0: float, lambda_grid: np.ndarray) -> list[dict]:
    rows = []
    for lambda_s in lambda_grid:
        metrics = fixed_ml_metrics(galaxies, a0, float(lambda_s))
        rows.append({"lambda_s": float(lambda_s), **metrics})
    return rows


def fit_one_galaxy(g: dict, a0: float, lambda_s: float) -> dict[str, Any]:
    """Same Yd/Yb/fd priors, bounds, and optimizer as parameter_ledger.py."""
    n_bary = 1 + (1 if g["has_bulge"] else 0)

    def objective(t: np.ndarray) -> float:
        yd = float(t[0])
        yb = float(t[1]) if g["has_bulge"] else 0.0
        fd = float(t[-1])
        prior = ((yd - YD_MEAN) / YD_STD) ** 2 + ((fd - 1.0) / FD_STD) ** 2
        if g["has_bulge"]:
            prior += ((yb - YB_MEAN) / YB_STD) ** 2
        return chi2_data(g, predict_velocity(g, a0, lambda_s, yd, yb, fd)) + float(prior)

    x0 = [YD_MEAN] + ([YB_MEAN] if g["has_bulge"] else []) + [1.0]
    bounds = [(0.01, 5.0)] * n_bary + [(0.5, 2.0)]
    result = minimize(objective, x0, bounds=bounds, method="L-BFGS-B")
    yd = float(result.x[0])
    yb = float(result.x[1]) if g["has_bulge"] else 0.0
    fd = float(result.x[-1])
    data_c2 = chi2_data(g, predict_velocity(g, a0, lambda_s, yd, yb, fd))
    return {
        "chi2_data": data_c2,
        "chi2_with_priors": float(result.fun),
        "n_free": n_bary + 1,
        "dof": max(g["n_points"] - n_bary - 1, 1),
        "yd": yd, "yb": yb, "fd": fd,
        "optimizer_success": bool(result.success),
    }


def nuisance_metrics(galaxies: list[dict], a0: float, lambda_s: float,
                     global_lambda_count: int) -> dict[str, Any]:
    per_galaxy = []
    total_data = total_objective = 0.0
    total_points = total_local_free = optimizer_failures = 0
    for g in galaxies:
        fit = fit_one_galaxy(g, a0, lambda_s)
        per_galaxy.append(fit["chi2_with_priors"] / fit["dof"])
        total_data += fit["chi2_data"]
        total_objective += fit["chi2_with_priors"]
        total_points += g["n_points"]
        total_local_free += fit["n_free"]
        optimizer_failures += int(not fit["optimizer_success"])
    total_free = total_local_free + global_lambda_count
    dof = max(total_points - total_free, 1)
    result = summarize(per_galaxy, total_objective, total_points)
    result.update({
        "total_data_chi2": total_data,
        "total_chi2_including_priors": total_objective,
        "total_local_nuisance_parameters": total_local_free,
        "global_lambda_s_parameters": global_lambda_count,
        "total_parameters_counted": total_free,
        "aggregate_reduced_chi2_including_priors": total_objective / dof,
        "aggregate_reduced_chi2_data_only": total_data / dof,
        "optimizer_failures": optimizer_failures,
    })
    return result


def x_total_at_y_one(lambda_s: float) -> float:
    q = 1.0 / ((1.0 + lambda_s) ** 2)
    u2 = 0.5 * (q * q + q * math.sqrt(q * q + 4.0))
    u = math.sqrt(u2)
    mu = float(mu_std(np.asarray([u]))[0])
    return (1.0 + lambda_s) * u * (1.0 + lambda_s * mu)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--data-dir", type=Path, required=True)
    ap.add_argument("--repo-root", type=Path, default=Path(__file__).resolve().parents[1])
    ap.add_argument("--out-dir", type=Path, required=True)
    args = ap.parse_args()
    args.out_dir.mkdir(parents=True, exist_ok=True)

    manifest = verify_data_manifest(args.data_dir, args.repo_root)
    galaxies = load_galaxies(args.data_dir)
    n_points = sum(g["n_points"] for g in galaxies)
    # parameter_ledger.py's parser and mask keep 171 of the 175 SPARC files (each needs >= 5 valid points);
    # the ledger's 374 Tier-1 parameters are 171 x 2 + 32 bulges. Fail closed unless the sample matches it.
    ledger = json.loads((args.repo_root / "02_galaxy_dynamics" / "PARAMETER_LEDGER.json").read_text())
    want_points = int(ledger["tier1_GOD"]["total_points"])
    if len(galaxies) != 171 or n_points != want_points:
        raise RuntimeError(f"Expected the ledger sample (171 galaxies, {want_points} points), "
                           f"loaded {len(galaxies)} galaxies, {n_points} points")
    train, heldout = deterministic_split(galaxies)

    lambda_grid = np.concatenate(([0.0], np.geomspace(1e-4, 1000.0, 141)))
    profiles = {}
    best_lambdas = {}
    for label, a0 in (("horizon_a0", A0_HORIZON), ("empirical_a0_sensitivity", A0_MOND)):
        profile = strict_profile(train, a0, lambda_grid)
        best = min(profile, key=lambda row: row["aggregate_chi2_per_point"])
        profiles[label] = {
            "best_train_lambda": best,
            "lambda_zero_train": next(row for row in profile if row["lambda_s"] == 0.0),
            "selected_lambda_heldout": fixed_ml_metrics(heldout, a0, best["lambda_s"]),
            "lambda_zero_heldout": fixed_ml_metrics(heldout, a0, 0.0),
            "lambda_zero_full": fixed_ml_metrics(galaxies, a0, 0.0),
            "selected_lambda_full": fixed_ml_metrics(galaxies, a0, best["lambda_s"]),
            "lambda_zero_unit_mlr_full": fixed_ml_metrics(galaxies, a0, 0.0, yd=1.0, yb=1.0),
            "selected_lambda_unit_mlr_full": fixed_ml_metrics(galaxies, a0, best["lambda_s"], yd=1.0, yb=1.0),
            "profile": profile,
        }
        best_lambdas[label] = float(best["lambda_s"])

    lambda_best = best_lambdas["horizon_a0"]
    nuisance = {
        "lambda_zero_total_law_reference": nuisance_metrics(galaxies, A0_HORIZON, 0.0, 0),
        "selected_d9_scalar_channel_full_sample": nuisance_metrics(
            galaxies, A0_HORIZON, lambda_best, 1 if lambda_best > 0 else 0
        ),
        "selected_d9_scalar_channel_heldout": nuisance_metrics(
            heldout, A0_HORIZON, lambda_best, 0
        ),
        "lambda_zero_total_law_heldout": nuisance_metrics(heldout, A0_HORIZON, 0.0, 0),
    }

    # Regression gate against the repository's established matched SPARC ledger.
    # At lambda_s=0 the D9 scalar-channel formula must be the exact total-law
    # mu_std reference, both at fixed prior-mean M/L and with fitted nuisances.
    ledger_path = args.repo_root / "02_galaxy_dynamics/PARAMETER_LEDGER.json"
    expected_ledger = json.loads(ledger_path.read_text())
    tier0_expected = expected_ledger["tier0_GOD"]
    tier0_observed = profiles["horizon_a0"]["lambda_zero_full"]
    tier1_expected = expected_ledger["tier1_GOD"]
    tier1_observed = nuisance["lambda_zero_total_law_reference"]
    ledger_regression = {
        "tier0": {
            "expected": tier0_expected,
            "observed": tier0_observed,
            "median_abs_delta": abs(tier0_observed["median_reduced_chi2"] - tier0_expected["median_reduced_chi2"]),
            "aggregate_abs_delta": abs(tier0_observed["aggregate_chi2_per_point"] - tier0_expected["aggregate_chi2_per_dof"]),
        },
        "tier1": {
            "expected": tier1_expected,
            "observed": tier1_observed,
            "median_abs_delta": abs(tier1_observed["median_reduced_chi2"] - tier1_expected["median_reduced_chi2"]),
            "aggregate_abs_delta": abs(tier1_observed["aggregate_reduced_chi2_including_priors"] - tier1_expected["aggregate_chi2_per_dof"]),
            "parameter_count_matches": tier1_observed["total_local_nuisance_parameters"] == tier1_expected["total_free_params"],
        },
    }
    if (ledger_regression["tier0"]["median_abs_delta"] > 0.05
            or ledger_regression["tier0"]["aggregate_abs_delta"] > 0.10
            or ledger_regression["tier1"]["median_abs_delta"] > 0.05
            or ledger_regression["tier1"]["aggregate_abs_delta"] > 0.10
            or not ledger_regression["tier1"]["parameter_count_matches"]):
        raise AssertionError("lambda_s=0 does not reproduce PARAMETER_LEDGER.json: " + json.dumps(ledger_regression))

    # Exact algebraic regression: lambda_s=0 must reduce to total-law mu_std.
    test_g = galaxies[0]
    vb2 = baryon_sq(test_g, 1.0, YB_MEAN if test_g["has_bulge"] else 0.0, 1.0)
    gbar = vb2 * KM_TO_M**2 / (test_g["r"] * KPC_TO_M)
    ref = total_law_acceleration(gbar, A0_HORIZON)
    d9_zero = d9_total_acceleration(gbar, A0_HORIZON, 0.0)
    max_identity_error = float(np.max(np.abs(d9_zero - ref) / np.maximum(ref, 1e-30)))
    if max_identity_error > 1e-12:
        raise AssertionError(f"lambda_s=0 identity failed: {max_identity_error}")

    output = {
        "model": "D9 live scalar-channel branch: restricted spherical/aligned/quasistatic/mass-negligible total response",
        "equations": {
            "scalar_channel": "J'_std = lambda_s * mu_std(u), u = g_phi / ((1+lambda_s)*a0)",
            "baryon_relation": "y = g_N/a0 = (1+lambda_s)^2 * u * mu_std(u)",
            "total_relation": "x = g_total/a0 = (1+lambda_s) * u * (1+lambda_s*mu_std(u))",
            "reference": "y = x * mu_std(x)",
        },
        "scope": {
            "not_tested": ["nonspherical systems", "external-field effects", "finite AeST mass term", "lensing", "cosmological perturbations"],
            "lambda_s_role": "one global AeST coupling profiled on training galaxies; lambda_s=0 is the exact total-law mu_std boundary/reference",
            "selection": "fixed prior-mean M/L on deterministic training split; no per-galaxy freedom used to select lambda_s",
            "heldout": "fixed selected lambda_s evaluated on held-out galaxies; nuisance fits reported separately",
        },
        "data": {
            "source": "Official CWRU SPARC Rotmod_LTG archive fetched and pinned by scripts/fetch_sparc.sh",
            **manifest,
            "usable_galaxies": len(galaxies),
            "usable_points": n_points,
            "training_galaxies": len(train),
            "heldout_galaxies": len(heldout),
            "split_seed": SEED,
            "a0_horizon_m_s2": A0_HORIZON,
            "a0_empirical_m_s2": A0_MOND,
        },
        "profiles": profiles,
        "matched_nuisance_comparison": nuisance,
        "parameter_ledger_regression": ledger_regression,
        "regression": {
            "lambda_zero_matches_total_law_mu_std": True,
            "max_relative_identity_error": max_identity_error,
            "x_total_at_y_one_lambda_1": x_total_at_y_one(1.0),
        },
        "caveats": [
            "lambda_s is an extra global coupling profiled from training data, not derived from the action here.",
            "The finite-lambda_s scalar-channel branch is distinct from the [O] finite-lambda_s total-law free-function alternative.",
            "The nuisance fit uses the parameter_ledger.py Yd/Yb/fd Gaussian priors and bounds; global lambda_s is counted as one parameter when nonzero.",
            "A SPARC pass does not establish full covariant stability, lensing, external-field consistency, or cosmological viability.",
        ],
    }
    out_json = args.out_dir / "d9_sparc_profile.json"
    out_md = args.out_dir / "d9_sparc_profile.md"
    out_json.write_text(json.dumps(output, indent=2))

    p = profiles["horizon_a0"]
    lines = [
        "# D9 scalar-channel SPARC profile", "",
        f"- Dataset: {len(galaxies)} galaxies, {n_points} points; manifest SHA-256 {manifest['manifest_sha256']}.",
        f"- Deterministic split: {len(train)} training / {len(heldout)} held-out galaxies (seed {SEED}).",
        f"- Horizon anchor: a0 = {A0_HORIZON:.8e} m/s^2 (the 2π divisor remains an open theoretical input).",
        f"- Selected D9 scalar-channel coupling from the training fixed-M/L profile: lambda_s = {lambda_best:.6g}.",
        "", "## Fixed prior-mean M/L profile", "",
        "| Metric | lambda=0 total-law reference (train) | selected D9 (train) | lambda=0 (held-out) | selected D9 (held-out) |",
        "|---|---:|---:|---:|---:|",
        f"| Median reduced chi2 | {p['lambda_zero_train']['median_reduced_chi2']:.4f} | {p['best_train_lambda']['median_reduced_chi2']:.4f} | {p['lambda_zero_heldout']['median_reduced_chi2']:.4f} | {p['selected_lambda_heldout']['median_reduced_chi2']:.4f} |",
        f"| Aggregate chi2 / point | {p['lambda_zero_train']['aggregate_chi2_per_point']:.4f} | {p['best_train_lambda']['aggregate_chi2_per_point']:.4f} | {p['lambda_zero_heldout']['aggregate_chi2_per_point']:.4f} | {p['selected_lambda_heldout']['aggregate_chi2_per_point']:.4f} |",
        "", "## Matched per-galaxy nuisance fit", "",
        f"- lambda=0 reference: median reduced objective chi2 = {nuisance['lambda_zero_total_law_reference']['median_reduced_chi2']:.4f}; aggregate data chi2/dof = {nuisance['lambda_zero_total_law_reference']['aggregate_reduced_chi2_data_only']:.4f}; local nuisance parameters = {nuisance['lambda_zero_total_law_reference']['total_local_nuisance_parameters']}.",
        f"- selected D9 full-sample diagnostic: median reduced objective chi2 = {nuisance['selected_d9_scalar_channel_full_sample']['median_reduced_chi2']:.4f}; aggregate data chi2/dof = {nuisance['selected_d9_scalar_channel_full_sample']['aggregate_reduced_chi2_data_only']:.4f}; local nuisance parameters = {nuisance['selected_d9_scalar_channel_full_sample']['total_local_nuisance_parameters']}; global lambda parameters counted = {nuisance['selected_d9_scalar_channel_full_sample']['global_lambda_s_parameters']}.",
        f"- selected D9 held-out nuisance fit: median reduced objective chi2 = {nuisance['selected_d9_scalar_channel_heldout']['median_reduced_chi2']:.4f}; lambda-zero held-out nuisance fit = {nuisance['lambda_zero_total_law_heldout']['median_reduced_chi2']:.4f}.",
        f"- PARAMETER_LEDGER Tier-0/Tier-1 reproduction deltas: median {ledger_regression['tier0']['median_abs_delta']:.3e}/{ledger_regression['tier1']['median_abs_delta']:.3e}; aggregate {ledger_regression['tier0']['aggregate_abs_delta']:.3e}/{ledger_regression['tier1']['aggregate_abs_delta']:.3e}.",
        "", "## Algebraic checks and limits", "",
        f"- lambda=0 identity maximum relative error: {max_identity_error:.3e} (must be <= 1e-12).",
        f"- At y=1 and lambda=1, D9 gives x={x_total_at_y_one(1.0):.6f}.",
        "- Restricted to spherical/aligned/quasistatic/mass-negligible fields; this is not a nonspherical or cosmological test.",
        "- lambda_s is profiled from galaxy data here; this is not a first-principles derivation of the coupling.",
    ]
    out_md.write_text("\n".join(lines) + "\n")
    print("\n".join(lines))
    print(f"\nJSON report: {out_json}")


if __name__ == "__main__":
    main()
