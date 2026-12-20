"""Tests for sparc_tier1_qumond_2d: disk_shape fiducial parity, PARAMETER_LEDGER 1D parity, and optimizer recovery."""

from __future__ import annotations

import json
import math
from pathlib import Path

import numpy as np

import d9_sparc_profile as d9
import disk_shape as ds
import sparc_mu_shape_sweep as base
import sparc_tier1_qumond_2d as stq
from sparc_paths import resolve_sparc_dir


def test_precomputed_2d_qumond_matches_disk_shape_fiducial():
    sparc_dir = resolve_sparc_dir().resolve()
    for gname in ("DDO154", "NGC2841"):
        path = (sparc_dir / f"{gname}_rotmod.dat").resolve()
        _, ds_res = ds.fit(path)
        r, v, err, gas, stars, bul = np.loadtxt(path).T[:6]
        unit = base.KMS**2 / (base.KPC * r * base.A0_FROZEN)
        disk_t = unit * (gas * np.abs(gas) + base.YD * stars * np.abs(stars))
        bul_t = unit * base.YB * bul * np.abs(bul)
        mask = ((disk_t + bul_t) > 0) & (v > 0) & (err > 0)
        obs_g = (unit * v * v)[mask]
        sig_g = (2.0 * unit * v * err)[mask]

        solver = stq.PrecomputedQUMOND2D(r, mask, has_bulge=bool(np.any(bul != 0)), thickness=0.15, n=48)
        g_mid, R_f, Z_f = solver.newtonian_field(disk_t, bul_t)
        models = stq.build_models()
        for mname in ("mu_std", "mu_simple", "1,1.75"):
            g_q = solver.qumond_g(g_mid, R_f, Z_f, models[mname])
            chi2_g = float(np.sum(((g_q - obs_g) / sig_g) ** 2))
            ref_chi2_g = ds_res["0.15/48"]["scores"][mname][1]
            assert abs(chi2_g - ref_chi2_g) / max(ref_chi2_g, 1.0) < 1e-11


def test_parameter_ledger_1d_control_matches_canon():
    sparc_dir = resolve_sparc_dir().resolve()
    ledger = json.loads((Path(__file__).resolve().parent / "PARAMETER_LEDGER.json").read_text())
    gals = d9.load_galaxies(sparc_dir)
    ctrl = d9.nuisance_metrics(gals, d9.A0_HORIZON, 0.0, 0)
    assert abs(ctrl["median_reduced_chi2"] - ledger["tier1_GOD"]["median_reduced_chi2"]) < 1e-11
    assert ctrl["total_local_nuisance_parameters"] == 374


def test_di_optimizer_recovers_synthetic_scale():
    d0, e_d, inc0, e_inc = 12.0, 4.0, 58.0, 12.0
    d_true, i_true = 14.2, 51.5
    alpha_true = math.sqrt(d_true / d0) * (math.sin(math.radians(i_true)) / math.sin(math.radians(inc0)))
    v0 = np.linspace(50.0, 180.0, 18)
    err = np.full_like(v0, 0.4)
    v_obs = alpha_true * v0
    c_kin, c_di, db, ib = stq.optimize_di_li2018(
        float(np.sum((v_obs / err) ** 2)),
        float(np.sum(v_obs * v0 / (err**2))),
        float(np.sum((v0 / err) ** 2)),
        d0,
        e_d,
        inc0,
        e_inc,
    )
    alpha_fit = math.sqrt(db / d0) * (math.sin(math.radians(ib)) / math.sin(math.radians(inc0)))
    assert abs(alpha_fit - alpha_true) < 1e-3
    assert c_kin < 0.1 and c_di >= 0.0
