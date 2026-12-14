#!/usr/bin/env python3
"""Exploratory branch-resolved satellite orbital residual simulator.

This is a transparent toy tool, not a validated AeST solver. It integrates a
near-circular two-body orbit with a phenomenological long-range correction
and reports residuals relative to a Newtonian/GR baseline. The live minimal
single-metric AeST benchmark has zero composition-dependent active coupling.
The dragged and held labels are retained for branch bookkeeping; no finalized
branch posterior is available in the restored workspace.

Usage:
    python3 simulate_branch_resolved_satellite_residuals.py \
        --output-dir satellite_residuals_demo --orbits 2 --samples-per-orbit 720

The default run is deterministic and writes:
    branch_residual_summary.json
    branch_residual_timeseries.csv
"""
from __future__ import annotations

import argparse
import csv
import json
import math
from dataclasses import dataclass, asdict
from pathlib import Path
from typing import Dict, List, Tuple

import numpy as np

MU_EARTH = 3.986004418e14  # m^3 s^-2
R_EARTH = 6.3781363e6      # m
DAY = 86400.0

# Live conditional summary bounds from the stored Res Nova analysis.
ETA_ACTIVE_95 = (-7.6643e-14, 7.6592e-14)
# Live scalar-sector range quoted in the authority map / observational report.
LAMBDA_RANGE_M = (110.0e-6, 118.1e-6)


@dataclass(frozen=True)
class Branch:
    name: str
    status: str
    alpha_min: float
    alpha_max: float
    alpha_used: float
    range_m: float
    correction_note: str


def acceleration(state: np.ndarray, mu: float, alpha: float, correction_range_m: float) -> np.ndarray:
    """Newtonian acceleration plus a transparent range-controlled toy correction."""
    rvec = state[:2]
    r = float(np.linalg.norm(rvec))
    if r == 0.0:
        raise ValueError("zero radius encountered")
    newton = -mu * rvec / r**3
    if math.isinf(correction_range_m):
        range_factor = 1.0
    else:
        range_factor = math.exp(-r / correction_range_m) * (1.0 + r / correction_range_m)
    return newton * (1.0 + alpha * range_factor)


def rhs(state: np.ndarray, mu: float, alpha: float, correction_range_m: float) -> np.ndarray:
    out = np.zeros(4, dtype=float)
    out[:2] = state[2:]
    out[2:] = acceleration(state, mu, alpha, correction_range_m)
    return out


def rk4_step(state: np.ndarray, dt: float, mu: float, alpha: float, correction_range_m: float) -> np.ndarray:
    k1 = rhs(state, mu, alpha, correction_range_m)
    k2 = rhs(state + 0.5 * dt * k1, mu, alpha, correction_range_m)
    k3 = rhs(state + 0.5 * dt * k2, mu, alpha, correction_range_m)
    k4 = rhs(state + dt * k3, mu, alpha, correction_range_m)
    return state + dt * (k1 + 2*k2 + 2*k3 + k4) / 6.0


def integrate(radius_m: float, orbits: float, samples_per_orbit: int,
              alpha: float, correction_range_m: float) -> Tuple[np.ndarray, np.ndarray]:
    period = 2.0 * math.pi * math.sqrt(radius_m**3 / MU_EARTH)
    n = max(2, int(round(orbits * samples_per_orbit)))
    dt = period / samples_per_orbit
    times = np.arange(n + 1, dtype=float) * dt
    state = np.array([radius_m, 0.0, 0.0, math.sqrt(MU_EARTH / radius_m)], dtype=float)
    states = np.empty((n + 1, 4), dtype=float)
    states[0] = state
    for i in range(n):
        state = rk4_step(state, dt, MU_EARTH, alpha, correction_range_m)
        states[i + 1] = state
    return times, states


def make_branches(held_alpha: float, range_m: float) -> List[Branch]:
    return [
        Branch(
            name="gr_minimal_universal",
            status="live benchmark",
            alpha_min=0.0,
            alpha_max=0.0,
            alpha_used=0.0,
            range_m=range_m,
            correction_note="Minimal single-metric AeST benchmark: universal matter coupling, so the composition-dependent active residual is zero.",
        ),
        Branch(
            name="dragged_live_bound_low",
            status="exploratory conditional envelope",
            alpha_min=ETA_ACTIVE_95[0],
            alpha_max=ETA_ACTIVE_95[0],
            alpha_used=ETA_ACTIVE_95[0],
            range_m=range_m,
            correction_note="Toy universal orbital correction evaluated at the lower endpoint of the stored conditional active summary interval.",
        ),
        Branch(
            name="dragged_live_bound_high",
            status="exploratory conditional envelope",
            alpha_min=ETA_ACTIVE_95[1],
            alpha_max=ETA_ACTIVE_95[1],
            alpha_used=ETA_ACTIVE_95[1],
            range_m=range_m,
            correction_note="Toy universal orbital correction evaluated at the upper endpoint of the stored conditional active summary interval.",
        ),
        Branch(
            name="held_unresolved_placeholder",
            status="open D7 branch placeholder",
            alpha_min=held_alpha,
            alpha_max=held_alpha,
            alpha_used=held_alpha,
            range_m=range_m,
            correction_note="No finalized held-branch posterior is present; alpha is an explicit user-overridable placeholder and defaults to zero.",
        ),
    ]


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--output-dir", type=Path, default=Path("satellite_residuals_demo"))
    parser.add_argument("--altitude-km", type=float, default=700.0)
    parser.add_argument("--orbits", type=float, default=2.0)
    parser.add_argument("--samples-per-orbit", type=int, default=720)
    parser.add_argument("--range-micrometers", type=float, default=110.0,
                        help="Recorded live scalar-sector range; not applied to the long-range orbital toy by default.")
    parser.add_argument("--correction-range-m", type=float, default=float("inf"),
                        help="Range of the toy orbital correction; default inf means long-range.")
    parser.add_argument("--held-alpha", type=float, default=0.0)
    args = parser.parse_args()

    if args.altitude_km <= 0 or args.orbits <= 0 or args.samples_per_orbit < 8:
        raise SystemExit("altitude, orbits, and samples-per-orbit must be positive; samples-per-orbit >= 8")
    scalar_range_m = args.range_micrometers * 1e-6
    correction_range_m = args.correction_range_m
    branches = make_branches(args.held_alpha, scalar_range_m)
    radius_m = R_EARTH + args.altitude_km * 1000.0

    # Baseline and branch runs use identical integration settings.
    t, baseline = integrate(radius_m, args.orbits, args.samples_per_orbit, 0.0, correction_range_m)
    baseline_r = np.linalg.norm(baseline[:, :2], axis=1)
    rows: List[Dict[str, float | str]] = []
    summaries = []
    for branch in branches:
        _, states = integrate(radius_m, args.orbits, args.samples_per_orbit, branch.alpha_used, correction_range_m)
        radius = np.linalg.norm(states[:, :2], axis=1)
        radial_residual = radius - baseline_r
        speed = np.linalg.norm(states[:, 2:], axis=1)
        baseline_speed = np.linalg.norm(baseline[:, 2:], axis=1)
        speed_residual = speed - baseline_speed
        for ti, rr, sr in zip(t, radial_residual, speed_residual):
            rows.append({
                "branch": branch.name,
                "time_s": float(ti),
                "time_days": float(ti / DAY),
                "radial_residual_m": float(rr),
                "speed_residual_m_s": float(sr),
                "alpha_used": branch.alpha_used,
                "range_m": branch.range_m,
            })
        summaries.append({
            **asdict(branch),
            "max_abs_radial_residual_m": float(np.max(np.abs(radial_residual))),
            "rms_radial_residual_m": float(np.sqrt(np.mean(radial_residual**2))),
            "max_abs_speed_residual_m_s": float(np.max(np.abs(speed_residual))),
            "period_s": float(2.0 * math.pi * math.sqrt(radius_m**3 / MU_EARTH)),
        })

    args.output_dir.mkdir(parents=True, exist_ok=True)
    with (args.output_dir / "branch_residual_timeseries.csv").open("w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=list(rows[0]))
        writer.writeheader()
        writer.writerows(rows)
    payload = {
        "status": "exploratory_conditional_toy_simulator",
        "warning": "These residuals are not a validated AeST prediction and do not constitute a D7 satellite exclusion.",
        "model": "Newtonian two-body orbit plus phenomenological range-controlled correction",
        "inputs": {
            "altitude_km": args.altitude_km,
            "radius_m": radius_m,
            "orbits": args.orbits,
            "samples_per_orbit": args.samples_per_orbit,
            "live_scalar_range_m": scalar_range_m,
            "correction_range_m": correction_range_m,
            "held_alpha": args.held_alpha,
            "mu_earth_m3_s2": MU_EARTH,
        },
        "live_bounds": {
            "eta_active_conditional_95": ETA_ACTIVE_95,
            "scalar_range_m": LAMBDA_RANGE_M,
            "minimal_single_metric_active_benchmark": 0.0,
        },
        "branches": summaries,
        "provenance": {
            "authority_map": "../../CURRENT_STATE_READ_THIS_FIRST.md",
            "sensitivity_report": "LLR_COMPRESSION_SENSITIVITY_AND_AEST_OBSERVATIONAL_TESTS.md",
            "comparison_report": "LLR_MICROSCOPE_ACTIVE_PASSIVE_COMPARISON.md",
        },
    }
    with (args.output_dir / "branch_residual_summary.json").open("w") as f:
        json.dump(payload, f, indent=2)
    print(json.dumps({"output_dir": str(args.output_dir), "branches": summaries}, indent=2))


if __name__ == "__main__":
    main()
