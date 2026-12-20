#!/usr/bin/env python3
"""O5 — Harmonic Egg EP-1 (SGWB) and EP-2 (late-pinch w(z)) benchmark receipt."""

from __future__ import annotations

import json
import math
import sys
from pathlib import Path


def sgwb_peak_freq_hz(t_star_gev: float, g_star: float = 106.75, beta_over_h: float = 1.0) -> float:
    """Redshifted peak frequency for a first-order transition SGWB (sound-wave/bubble scale)."""
    return 2.6e-5 * (t_star_gev / 100.0) * (g_star / 106.75) ** (1.0 / 6.0) * beta_over_h


def wz_step(z: float, z_star: float, delta_w: float, sigma_z: float) -> float:
    """Late-pinch smooth step in effective equation of state w(z)."""
    return -1.0 + 0.5 * delta_w * (1.0 + math.tanh((z - z_star) / sigma_z))


def build_receipt() -> dict:
    ep1_benchmarks = []
    for label, t_gev, g_star, beta_h in [
        ("EW_beta1", 100.0, 106.75, 1.0),
        ("EW_beta10", 100.0, 106.75, 10.0),
        ("EW_beta100", 100.0, 106.75, 100.0),
        ("EW_500GeV_beta10", 500.0, 106.75, 10.0),
        ("TeV_beta100", 1000.0, 106.75, 100.0),
        ("QCD_100MeV_beta10", 0.1, 17.25, 10.0),
        ("QCD_1GeV_beta10", 1.0, 75.75, 10.0),
    ]:
        ep1_benchmarks.append(
            {
                "label": label,
                "T_star_GeV": t_gev,
                "g_star": g_star,
                "beta_over_H": beta_h,
                "f_star_Hz": sgwb_peak_freq_hz(t_gev, g_star, beta_h),
            }
        )

    ep2_benchmarks = []
    for z_star in [0.5, 1.0, 1.5, 2.5]:
        row = {
            "z_star": z_star,
            "delta_w": 0.05,
            "sigma_z": 0.15,
            "w_values": {f"z={z:.1f}": round(wz_step(z, z_star, 0.05, 0.15), 6) for z in [0.3, 0.7, 1.0, 1.5, 2.0, 3.0]},
        }
        ep2_benchmarks.append(row)

    return {
        "protocol_id": "RN-EGG-O5-2026-12-19",
        "status": "PROTOCOL_FILED_NUMERIC_BENCHMARKS",
        "ep1_sgwb_benchmarks": ep1_benchmarks,
        "ep2_wz_benchmarks": ep2_benchmarks,
    }


def self_test() -> None:
    assert math.isclose(sgwb_peak_freq_hz(100.0, 106.75, 1.0), 2.6e-5, rel_tol=1e-12)
    assert math.isclose(wz_step(1.0, 1.0, 0.1, 0.15), -0.95, rel_tol=1e-12)
    assert math.isclose(wz_step(0.0, 1.0, 0.0, 0.15), -1.0, rel_tol=1e-12)
    print("O5 self-test PASS")


def main() -> int:
    if "--self-test" in sys.argv:
        self_test()
        return 0
    out_path = Path(__file__).with_name("O5_EGG_EP1_EP2_RECEIPT.json")
    out_path.write_text(json.dumps(build_receipt(), indent=2) + "\n", encoding="utf-8")
    print(f"Wrote {out_path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
