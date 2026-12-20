#!/usr/bin/env python3
"""O9 retention-floor autopsy: where did the 9.7% cell's interior energy go?

Chyren's request (2026-12-20, via `chyren ask`): chase the 9.7% end of the
O9_NONLINEAR_COSH_1GYR retention spread. A survival claim is only as strong as
its weakest interior cell. If the low-retention cells cluster near the r = 1 Mpc
boundary, that is a stencil/boundary-interaction story; if they are scattered,
nonlinear cascade is doing real work.

This script re-runs the worst sweep point (K_2 = 11.844220944538474,
amp_Z = 0.1, ret = 0.0965) and the best (K_2 = 75, amp_Z = 2.5, ret = 0.5673)
on the identical frozen mesh (dr = 0.25, r_max = 128, t_end = 306.6014,
lambda_s = 1.0, K_B = 0.5, depth = 1e-3), instrumented with:

  1. Per-cell and per-face energy-density profiles at t = 0 and t = t_end
     (ke_u on cell centres; ke_v + pe_f on interior faces).
  2. Shell bookkeeping over time: E(t) in [0,1], (1,2], (2,4], (4,16],
     (16,128] Mpc, so the interior loss can be found sitting in an outer
     shell (transport) or nowhere (dissipation/drift).
  3. Per-inner-cell/per-inner-face retention maps inside r <= 1 Mpc and the
     loss-share of each inner cell in the total interior loss.
  4. Correlations of per-cell fractional loss against radius and against the
     local initial amplitude Z_init(r) (Pearson and Spearman).
  5. Running max |Z| per cell, to test whether the cosh-suppression story
     (high-|Z| core holds energy better) is the operative gate.

Physics is copied verbatim from o9_nonlinear_cosh_1gyr.py; only diagnostics
were added. Writes 02_galaxy_dynamics/O9_RETENTION_FLOOR_AUTOPSY.json.
"""
import json
import math
import os
import time
import numpy as np

SHELL_EDGES = (0.0, 1.0, 2.0, 4.0, 16.0, 128.0)


def run_autopsy(
    K_B: float = 0.5,
    K_2: float = 11.844220944538474,
    lam_s: float = 1.0,
    Q0: float = 0.1,
    Z0_frac: float = 0.003,
    amp_z: float = 0.1,
    depth: float = 1e-3,
    k_width: float = 1.0,
    r_max: float = 128.0,
    dr: float = 0.25,
    t_end: float = 306.6014,
    n_samples: int = 300,
) -> dict:
    """Instrumented velocity-Verlet run identical to run_staggered_cosh."""
    C = 2.0 - K_B
    alpha = C * (1.0 + lam_s)
    Z0 = Z0_frac * Q0
    m_v = K_B

    nr = int(round(r_max / dr))
    r = (np.arange(nr) + 0.5) * dr
    r_face = np.arange(nr + 1) * dr
    vol = (4.0 * math.pi / 3.0) * (r_face[1:] ** 3 - r_face[:-1] ** 3)
    area_face = 4.0 * math.pi * (r_face ** 2)
    vol_face = np.zeros(nr + 1)
    vol_face[1:-1] = 0.5 * (vol[:-1] + vol[1:])

    N = 1.0 - depth / np.sqrt(1.0 + r ** 2)
    N_face = 1.0 - depth / np.sqrt(1.0 + r_face ** 2)

    norm_u = 4.0 * K_2
    c_u = math.sqrt(alpha / norm_u)
    w_v = math.sqrt(alpha * Q0 ** 2 / m_v)
    dt = min(0.35 * dr / max(c_u, 1e-6), 0.12 / max(w_v, 1e-6))
    n_steps = int(math.ceil(t_end / dt))
    dt = t_end / n_steps

    u = np.zeros(nr)
    Z_init = amp_z * np.exp(-0.5 * (k_width * r) ** 2)
    p_u = 2.0 * K_2 * Z0 * np.sinh(Z_init)
    v = np.zeros(nr + 1)
    p_v = np.zeros(nr + 1)

    def u_t_from_pu(pu_arr):
        Z = np.arcsinh(pu_arr / (2.0 * K_2 * Z0))
        return N * Z0 * Z, Z

    def s_eff_face(u_arr, v_arr):
        du = np.zeros(nr + 1)
        du[1:-1] = (u_arr[1:] - u_arr[:-1]) / dr
        s = np.zeros(nr + 1)
        s[1:-1] = du[1:-1] + Q0 * v_arr[1:-1]
        return s

    def forces(u_arr, v_arr):
        s = s_eff_face(u_arr, v_arr)
        flux = area_face * N_face * alpha * s
        f_u = (flux[1:] - flux[:-1]) / vol
        f_v = np.zeros(nr + 1)
        f_v[1:-1] = -N_face[1:-1] * alpha * Q0 * s[1:-1]
        return f_u, f_v

    def energy_parts(u_arr, pu_arr, v_arr, pv_arr):
        _, Z = u_t_from_pu(pu_arr)
        ke_u = N * 2.0 * K_2 * (Z0 ** 2) * (Z * np.sinh(Z) - (np.cosh(Z) - 1.0))
        ke_v = np.zeros(nr + 1)
        ke_v[1:-1] = 0.5 * N_face[1:-1] * (pv_arr[1:-1] ** 2) / m_v
        s = s_eff_face(u_arr, v_arr)
        pe_f = 0.5 * N_face * alpha * (s ** 2)
        return Z, ke_u, ke_v, pe_f

    def totals(ke_u, ke_v, pe_f):
        e_tot = float(np.sum(vol * ke_u) + np.sum(vol_face[1:-1] * (ke_v[1:-1] + pe_f[1:-1])))
        m_cell = r <= 1.0
        m_face = (r_face <= 1.0) & (np.arange(nr + 1) > 0) & (np.arange(nr + 1) < nr)
        e_in = float(np.sum(vol[m_cell] * ke_u[m_cell]) + np.sum(vol_face[m_face] * (ke_v[m_face] + pe_f[m_face])))
        return e_tot, e_in

    def shell_energies(ke_u, ke_v, pe_f):
        out = []
        for lo, hi in zip(SHELL_EDGES[:-1], SHELL_EDGES[1:]):
            mc = (r > lo) & (r <= hi) if lo > 0 else (r <= hi)
            mf = (r_face > lo) & (r_face <= hi) & (np.arange(nr + 1) > 0) & (np.arange(nr + 1) < nr)
            out.append(float(np.sum(vol[mc] * ke_u[mc]) + np.sum(vol_face[mf] * (ke_v[mf] + pe_f[mf]))))
        return out

    Z0_arr, ke_u0, ke_v0, pe_f0 = energy_parts(u, p_u, v, p_v)
    e0_tot, e0_in = totals(ke_u0, ke_v0, pe_f0)
    e0_shells = shell_energies(ke_u0, ke_v0, pe_f0)

    sample_every = max(1, n_steps // n_samples)
    ts, shell_hist, e_tot_hist, e_in_hist = [], [], [], []
    zmax_cell = np.abs(Z0_arr).copy()
    zmax_face = np.zeros(nr + 1)

    f_u, f_v = forces(u, v)
    for step in range(n_steps):
        p_u = p_u + 0.5 * dt * f_u
        p_v = p_v + 0.5 * dt * f_v
        ut, Z = u_t_from_pu(p_u)
        vt = (N_face / m_v) * p_v
        u = u + dt * ut
        v = v + dt * vt
        f_u, f_v = forces(u, v)
        p_u = p_u + 0.5 * dt * f_u
        p_v = p_v + 0.5 * dt * f_v

        np.maximum(zmax_cell, np.abs(Z), out=zmax_cell)
        if (step + 1) % sample_every == 0 or step == n_steps - 1:
            _, ku, kv, pf = energy_parts(u, p_u, v, p_v)
            e_t, e_i = totals(ku, kv, pf)
            ts.append((step + 1) * dt)
            e_tot_hist.append(e_t)
            e_in_hist.append(e_i)
            shell_hist.append(shell_energies(ku, kv, pf))

    Zf, ke_u1, ke_v1, pe_f1 = energy_parts(u, p_u, v, p_v)
    e1_tot, e1_in = totals(ke_u1, ke_v1, pe_f1)
    e1_shells = shell_energies(ke_u1, ke_v1, pe_f1)

    # --- per-cell retention map -------------------------------------------
    cell_e0 = vol * ke_u0
    cell_e1 = vol * ke_u1
    face_e0 = vol_face * (ke_v0 + pe_f0)
    face_e1 = vol_face * (ke_v1 + pe_f1)

    inner_cells = r <= 1.0
    inner_faces = (r_face <= 1.0) & (r_face > 0.0) & (np.arange(nr + 1) < nr)
    cell_ret = np.where(inner_cells & (cell_e0 > 0), cell_e1 / np.maximum(cell_e0, 1e-30), np.nan)
    face_ret = np.where(inner_faces & (face_e0 > 0), face_e1 / np.maximum(face_e0, 1e-30), np.nan)

    inner_loss_cells = np.where(inner_cells, cell_e0 - cell_e1, 0.0)
    inner_loss_faces = np.where(inner_faces, face_e0 - face_e1, 0.0)
    total_inner_loss = float(inner_loss_cells.sum() + inner_loss_faces.sum())
    loss_share_cells = inner_loss_cells / total_inner_loss if total_inner_loss > 0 else inner_loss_cells
    loss_share_faces = inner_loss_faces / total_inner_loss if total_inner_loss > 0 else inner_loss_faces

    # --- correlations ------------------------------------------------------
    def pearson_spearman(x, y):
        x = np.asarray(x, dtype=float); y = np.asarray(y, dtype=float)
        m = np.isfinite(x) & np.isfinite(y)
        n = int(m.sum())
        if n < 3 or np.std(x[m]) == 0 or np.std(y[m]) == 0:
            return {"pearson": None, "spearman": None, "n": n}
        xm, ym = x[m], y[m]
        pear = float(np.corrcoef(xm, ym)[0, 1])
        rx = np.argsort(np.argsort(xm)); ry = np.argsort(np.argsort(ym))
        spear = float(np.corrcoef(rx, ry)[0, 1])
        return {"pearson": pear, "spearman": spear, "n": n}

    # Use all cells with non-negligible initial energy for the loss-vs-r and
    # loss-vs-amplitude correlations (the inner-4 alone are too few to rank).
    sig = cell_e0 > 1e-4 * cell_e0.max()
    frac_loss = 1.0 - np.clip(cell_ret, 0.0, 1.0)
    loss_vs_r = pearson_spearman(r[sig & (cell_e0 > 0)], frac_loss[sig & (cell_e0 > 0)])
    loss_vs_amp = pearson_spearman(np.abs(Z_init[sig & (cell_e0 > 0)]), frac_loss[sig & (cell_e0 > 0)])
    ret_vs_zmax = pearson_spearman(zmax_cell[sig & (cell_e0 > 0)], np.clip(cell_ret[sig & (cell_e0 > 0)], 0, 2))

    # --- outgoing transport diagnostics ------------------------------------
    shell_delta = [e1 - e0 for e0, e1 in zip(e0_shells, e1_shells)]
    inner_lost = max(total_inner_loss, 0.0)
    recovered_outer = sum(d for d in shell_delta[1:] if d > 0)
    # fold each interior face's energy half into each adjacent cell so the
    # radial profile is a single n-cell array that conserves the total
    profile = cell_e1 + 0.5 * (face_e1[:-1] + face_e1[1:])
    peak_idx = int(np.argmax(profile))
    centroid = float(np.sum(r * np.maximum(profile, 0.0)) / max(np.sum(profile), 1e-30))
    e_half = 0.5 * float(np.sum(profile))
    csum = np.cumsum(profile)
    r_half = float(r[min(int(np.searchsorted(csum, e_half)), nr - 1)])

    # sloshing: fraction of inner-loss that ever flowed back is visible in the
    # e_in(t) series as non-monotonicity
    e_in_arr = np.asarray(e_in_hist)
    d_ein = np.diff(e_in_arr)
    upswing = float(np.sum(d_ein[d_ein > 0])) if d_ein.size else 0.0
    downswing = float(-np.sum(d_ein[d_ein < 0])) if d_ein.size else 0.0

    return {
        "K_B": K_B, "K_2": K_2, "lam_s": lam_s, "amp_z": amp_z, "depth": depth,
        "t_end": t_end, "n_steps": n_steps, "dt": dt, "dr": dr, "r_max": r_max,
        "e0_total": e0_tot, "e0_inner_1mpc": e0_in,
        "e_end_inner_1mpc": e1_in, "retention_1mpc": e1_in / max(e0_in, 1e-30),
        "global_energy_drift": abs(e1_tot - e0_tot) / max(e0_tot, 1e-30),
        "e0_shells": dict(zip(["0-1", "1-2", "2-4", "4-16", "16-128"], e0_shells)),
        "e1_shells": dict(zip(["0-1", "1-2", "2-4", "4-16", "16-128"], e1_shells)),
        "shell_delta": dict(zip(["0-1", "1-2", "2-4", "4-16", "16-128"], shell_delta)),
        "inner_loss_total": total_inner_loss,
        "inner_loss_recovered_in_outer_shells": recovered_outer,
        "inner_loss_recovered_fraction": recovered_outer / inner_lost if inner_lost > 0 else None,
        "ein_upswing_over_downswing": upswing / max(downswing, 1e-30),
        "final_profile": {
            "peak_radius_mpc": float(r[peak_idx]),
            "energy_centroid_mpc": centroid,
            "radius_enclosing_half_energy_mpc": r_half,
        },
        "inner_cell_map": [
            {"r_mpc": float(r[i]), "e0": float(cell_e0[i]), "e1": float(cell_e1[i]),
             "retention": float(cell_ret[i]), "loss_share": float(loss_share_cells[i]),
             "z_init": float(Z_init[i]), "zmax": float(zmax_cell[i])}
            for i in np.where(inner_cells)[0]
        ],
        "inner_face_map": [
            {"r_mpc": float(r_face[j]), "e0": float(face_e0[j]), "e1": float(face_e1[j]),
             "retention": float(face_ret[j]), "loss_share": float(loss_share_faces[j])}
            for j in np.where(inner_faces)[0]
        ],
        "correlations": {
            "frac_loss_vs_radius": loss_vs_r,
            "frac_loss_vs_initial_amplitude": loss_vs_amp,
            "retention_vs_zmax": ret_vs_zmax,
        },
        "ein_series": {"t": ts, "e_in": e_in_hist, "e_total": e_tot_hist, "shells": shell_hist},
    }


def classify(run: dict) -> dict:
    """Boundary-clustered vs scattered vs transport verdict, with numbers."""
    cells = run["inner_cell_map"]
    faces = run["inner_face_map"]
    shares = [c["loss_share"] for c in cells] + [f["loss_share"] for f in faces]
    radii = [c["r_mpc"] for c in cells] + [f["r_mpc"] for f in faces]
    # boundary band = outermost inner cell/face (r in [0.75, 1.0])
    edge_share = sum(s for s, rr in zip(shares, radii) if rr >= 0.75)
    transported = run["inner_loss_recovered_fraction"]
    corr_r = run["correlations"]["frac_loss_vs_radius"]["spearman"]
    verdict_bits = []
    if transported is not None and transported > 0.8:
        verdict_bits.append("transport-dominated (lost interior energy found in outer shells)")
    if edge_share > 0.6:
        verdict_bits.append("boundary-clustered (r>=0.75 Mpc band holds most of the loss share)")
    elif corr_r is not None and corr_r < -0.3:
        verdict_bits.append("core-weighted loss (loss fraction falls with radius)")
    else:
        verdict_bits.append("scattered/uniform interior loss")
    return {
        "edge_band_loss_share": edge_share,
        "loss_vs_radius_spearman": corr_r,
        "verdict": "; ".join(verdict_bits),
    }


def main():
    cases = [
        {"label": "floor", "K_2": 11.844220944538474, "amp_z": 0.1},
        {"label": "floor_hiamp", "K_2": 11.844220944538474, "amp_z": 2.5},
        {"label": "best", "K_2": 75.0, "amp_z": 2.5},
    ]
    runs = []
    for c in cases:
        res = run_autopsy(K_2=c["K_2"], amp_z=c["amp_z"])
        res["label"] = c["label"]
        res["classification"] = classify(res)
        runs.append(res)
        cl = res["classification"]
        print(
            f"[{c['label']:>12}] K2={c['K_2']:5.2f} amp_Z={c['amp_z']:.1f} | "
            f"ret={res['retention_1mpc']:.4f} | edge_loss_share={cl['edge_band_loss_share']:.3f} | "
            f"transported={res['inner_loss_recovered_fraction']:.3f} | "
            f"spearman(loss,r)={cl['loss_vs_radius_spearman']} | {cl['verdict']}"
        )
        # trim series for the JSON artifact (keep ~60 points)
        s = res["ein_series"]
        stride = max(1, len(s["t"]) // 60)
        res["ein_series"] = {
            "t": s["t"][::stride], "e_in": s["e_in"][::stride],
            "e_total": s["e_total"][::stride], "shells": s["shells"][::stride],
        }
    out = {
        "generated_utc": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
        "description": "O9 retention-floor autopsy: per-cell retention map, shell bookkeeping, loss correlations",
        "question": "Do the low-retention losses cluster at the r=1 Mpc measurement boundary (stencil story) or scatter through the interior (nonlinear cascade)?",
        "runs": runs,
    }
    out_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "O9_RETENTION_FLOOR_AUTOPSY.json")
    with open(out_path, "w") as f:
        json.dump(out, f, indent=2)
    print(f"Wrote {out_path}")


if __name__ == "__main__":
    main()
