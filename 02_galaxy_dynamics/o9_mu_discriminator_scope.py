#!/usr/bin/env python3
"""O9 mu-discriminator scope: does a mu-dependent frozen lapse split the
mu_std / mu_simple / mu_rar predictions on the proven cosh-Z mesh?

Chyren's second ask (2026-12-20): find the observable that best discriminates
the three mu prescriptions on the O9 mesh at t ~ 300 Mpc, so the mu ruling
becomes a measurement instead of a judgment call. Candidates she named: the
wave-energy budget (retention), the drift spectrum, the overshoot statistics.

Method: the mesh's frozen lapse N(r) is where the quasi-static total law
enters this instrument. Hold the baryon field fixed at the toy cluster field
    g_N(r) = depth * r / (1 + r^2)^(3/2)
(the Newtonian reading of the existing toy lapse), and for each candidate
total law x*mu(x) = y = g_N/a0 build g_mu(r) = a0 * x_mu(y(r)) via the same
monotone inverse used in sparc_mu_shape_sweep.py / sparc_tier1_qumond_2d.py.
Then Phi_mu(r) = -int_r^rmax g_mu dr' anchored so Phi_mu(r_max) = Phi_N(r_max)
(same boundary gauge for every prescription), giving N_mu(r) = 1 + Phi_mu.
The O9 instrument runs unmodified on each N_mu.

Because a0 sets where the mesh sits on the mu transition, the experiment
sweeps a0_band = g_N(r=1) * {0.5, 1.0, 2.0} and reports the max
prescription-to-prescription divergence per observable against the
instrument's own drift floor — the honest discriminator ranking.

Candidates: mu_std, mu_simple, mu_rar, mu_exp, (p,k)=(1,1.75).

Writes 02_galaxy_dynamics/O9_MU_DISCRIMINATOR_SCOPE.json.
"""
import json
import math
import os
import time
import numpy as np

import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import sparc_mu_shape_sweep as mu_lib


def mu_rar_x_of_y(y: np.ndarray) -> np.ndarray:
    """McGaugh, Lelli & Schombert (2016) RAR relation x(y) = y / (1 - exp(-sqrt(y)))."""
    yc = np.clip(np.asarray(y, dtype=float), 1.0e-30, None)
    denom = -np.expm1(-np.sqrt(yc))
    return yc / np.maximum(denom, 1.0e-30)


MODELS = {
    "mu_std": mu_lib.build_inverse(mu_fn=mu_lib.RIVALS["mu_std"]),
    "mu_simple": mu_lib.build_inverse(mu_fn=mu_lib.RIVALS["mu_simple"]),
    "mu_rar": mu_rar_x_of_y,
    "mu_exp": mu_lib.build_inverse(mu_fn=mu_lib.RIVALS["mu_exp"]),
    "pk_1_1.75": mu_lib.build_inverse(pk=(1.0, 1.75)),
}


def lapse_from_mu(gN_r: np.ndarray, x_of_y, a0: float, dr: float, r_max: float):
    """g_mu = a0 x_mu(g_N/a0); Phi from cumulative integral, edge-anchored."""
    g_mu = a0 * x_of_y(gN_r / a0)
    # Phi(r) = -int_r^rmax g dr'; anchor at the outer edge to the Newtonian
    # potential there so all prescriptions share the boundary gauge.
    phi_mu = -np.concatenate([[0.0], np.cumsum((g_mu[1:] + g_mu[:-1]) * 0.5 * dr)])
    gN_int = -np.concatenate([[0.0], np.cumsum((gN_r[1:] + gN_r[:-1]) * 0.5 * dr)])
    phi_mu += (gN_int[-1] - phi_mu[-1])
    return phi_mu, g_mu


def scalar_channel_kappa(mu_of_x, x_tab, lam_s=1.0):
    """Scalar-channel constitutive kappa(s) = J'(Y)/J'(0) implied by a total
    law x*mu(x)=y, via the corpus correspondence (aest_total_scalar_corre-
    spondence.py): s(x) = x(1 - eta mu(x)), J' = eta mu / (1 - eta mu),
    eta = lam_s/(1+lam_s); J'(0 regime) -> lam_s. Returns (s_tab, kappa_tab).
    s monotone for lam_s < 11.28 (correspondence A8); lam_s=1 -> eta=0.5."""
    eta = lam_s / (1.0 + lam_s)
    mu = np.clip(mu_of_x(x_tab), 1e-12, 1.0 - 1e-12)
    s = x_tab * (1.0 - eta * mu)
    jp = eta * mu / (1.0 - eta * mu)
    kappa = jp / lam_s
    keep = np.concatenate(([True], np.diff(s) > 0))
    return s[keep], np.clip(kappa[keep], 0.0, 1.0)


def make_constitutive(mu_name, s_scale, lam_s=1.0):
    """kappa(|s|/s_scale) interpolant for each prescription + its energy
    density e_s(s) = int_0^s alpha s' kappa(s') ds' on a fine grid."""
    x_tab = np.logspace(-5, 5, 4000)
    if mu_name == "mu_rar":
        # RAR gives x(y); invert to mu(x) = y(x)/x on the x table
        x_of_y = mu_rar_x_of_y
        y_tab = x_tab  # treat x_tab as y, recover x, then mu = y/x
        xs = np.clip(x_of_y(y_tab), 1e-12, None)
        mu_of_x = lambda xx: 10.0 ** np.interp(np.log10(np.clip(xx, 1e-12, None)),
                                               np.log10(xs), np.log10(y_tab / xs),
                                               left=np.log10(y_tab[0] / xs[0]),
                                               right=0.0)
    elif mu_name == "pk_1_1.75":
        mu_arr, x_arr = mu_lib.x_of_mu_ode(1.0, 1.75)
        mu_of_x = lambda xx: np.interp(np.log10(np.clip(xx, 1e-12, None)),
                                       np.log10(x_arr), mu_arr,
                                       left=mu_arr[0], right=mu_arr[-1])
    else:
        mu_of_x = mu_lib.RIVALS[mu_name]
    s_tab, k_tab = scalar_channel_kappa(mu_of_x, x_tab, lam_s)
    ls = np.log10(np.clip(s_tab, 1e-30, None))
    def kappa(sv):
        q = np.clip(np.abs(sv) / s_scale, s_tab[0], s_tab[-1])
        return np.interp(np.log10(q), ls, k_tab)
    return kappa


def run_mesh(N_r, N_face, K_B=0.5, K_2=11.844220944538474, lam_s=1.0,
             Q0=0.1, Z0_frac=0.003, amp_z=0.1, dr=0.25, r_max=128.0,
             t_end=306.6014, k_width=1.0, kappa_fn=None, dt_shrink=1.0):
    """Same staggered cosh integrator; lapse + optional scalar-channel
    constitutive kappa(s) are injected. kappa_fn=None is the linear law."""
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

    norm_u = 4.0 * K_2
    c_u = math.sqrt(alpha / norm_u)
    w_v = math.sqrt(alpha * Q0 ** 2 / m_v)
    dt = min(0.35 * dr / max(c_u, 1e-6), 0.12 / max(w_v, 1e-6)) * dt_shrink
    n_steps = int(math.ceil(t_end / dt))
    dt = t_end / n_steps

    u = np.zeros(nr)
    Z_init = amp_z * np.exp(-0.5 * (k_width * r) ** 2)
    p_u = 2.0 * K_2 * Z0 * np.sinh(Z_init)
    v = np.zeros(nr + 1)
    p_v = np.zeros(nr + 1)

    def u_t_from_pu(pu_arr):
        Z = np.arcsinh(pu_arr / (2.0 * K_2 * Z0))
        return N_r * Z0 * Z, Z

    if kappa_fn is not None:
        sg = np.linspace(0.0, 0.1, 20001)
        es_tab = np.concatenate([[0.0], np.cumsum(
            alpha * sg[1:] * kappa_fn(sg[1:]) * np.diff(sg))])
        def e_strain(sv):
            return np.interp(np.abs(sv), sg, es_tab)
    else:
        def e_strain(sv):
            return 0.5 * alpha * sv ** 2

    def s_eff_face(u_arr, v_arr):
        du = np.zeros(nr + 1)
        du[1:-1] = (u_arr[1:] - u_arr[:-1]) / dr
        s = np.zeros(nr + 1)
        s[1:-1] = du[1:-1] + Q0 * v_arr[1:-1]
        return s

    def f_strain(sv):
        """constitutive flux density alpha*s*kappa(|s|); odd in s."""
        if kappa_fn is None:
            return alpha * sv
        return alpha * sv * kappa_fn(sv)

    def forces(u_arr, v_arr):
        s = s_eff_face(u_arr, v_arr)
        flux = area_face * N_face * f_strain(s)
        f_u = (flux[1:] - flux[:-1]) / vol
        f_v = np.zeros(nr + 1)
        f_v[1:-1] = -N_face[1:-1] * Q0 * f_strain(s[1:-1])
        return f_u, f_v

    def energies(u_arr, pu_arr, v_arr, pv_arr):
        _, Z = u_t_from_pu(pu_arr)
        ke_u = N_r * 2.0 * K_2 * (Z0 ** 2) * (Z * np.sinh(Z) - (np.cosh(Z) - 1.0))
        ke_v = np.zeros(nr + 1)
        ke_v[1:-1] = 0.5 * N_face[1:-1] * (pv_arr[1:-1] ** 2) / m_v
        s = s_eff_face(u_arr, v_arr)
        pe_f = N_face * e_strain(s)
        e_tot = float(np.sum(vol * ke_u) + np.sum(vol_face[1:-1] * (ke_v[1:-1] + pe_f[1:-1])))
        m_cell = r <= 1.0
        m_face = (r_face <= 1.0) & (np.arange(nr + 1) > 0) & (np.arange(nr + 1) < nr)
        e_in = float(np.sum(vol[m_cell] * ke_u[m_cell]) + np.sum(vol_face[m_face] * (ke_v[m_face] + pe_f[m_face])))
        return e_tot, e_in, ke_u, ke_v, pe_f

    e0_tot, e0_in, _, _, _ = energies(u, p_u, v, p_v)
    f_u, f_v = forces(u, v)
    ein_hist = []
    t_hist = []
    overshoot_peak = 0.0
    for step in range(n_steps):
        p_u = p_u + 0.5 * dt * f_u
        p_v = p_v + 0.5 * dt * f_v
        ut, _ = u_t_from_pu(p_u)
        vt = (N_face / m_v) * p_v
        u = u + dt * ut
        v = v + dt * vt
        f_u, f_v = forces(u, v)
        p_u = p_u + 0.5 * dt * f_u
        p_v = p_v + 0.5 * dt * f_v
        if (step + 1) % 25 == 0 or step == n_steps - 1:
            _, e_i, _, _, _ = energies(u, p_u, v, p_v)
            ein_hist.append(e_i)
            t_hist.append((step + 1) * dt)
            overshoot_peak = max(overshoot_peak, float(np.max(s_eff_face(u, v) / max(np.abs(Z_init).max(), 1e-30))))

    e1_tot, e1_in, _, _, _ = energies(u, p_u, v, p_v)
    ein = np.asarray(ein_hist)
    th = np.asarray(t_hist)
    half = th[np.searchsorted(-ein, -0.5 * e0_in)] if np.any(ein <= 0.5 * e0_in) else None
    quarter = th[np.searchsorted(-ein, -0.25 * e0_in)] if np.any(ein <= 0.25 * e0_in) else None
    # drift-spectrum proxy: late-time slope of e_in on the last third
    n_third = len(ein) // 3
    slope = float(np.polyfit(th[-n_third:], ein[-n_third:], 1)[0]) if n_third > 2 else 0.0
    return {
        "retention_1mpc": e1_in / max(e0_in, 1e-30),
        "e0_inner": e0_in,
        "global_energy_drift": abs(e1_tot - e0_tot) / max(e0_tot, 1e-30),
        "e_in_t": {"t": th[::4].tolist(), "e_in": ein[::4].tolist()},
        "t_half_inner_energy": float(half) if half is not None else None,
        "t_quarter_inner_energy": float(quarter) if quarter is not None else None,
        "late_ein_slope": slope,
        "overshoot_peak_ratio": overshoot_peak,
    }


def main():
    dr, r_max = 0.25, 128.0
    r = (np.arange(int(round(r_max / dr))) + 0.5) * dr
    r_face = np.arange(int(round(r_max / dr)) + 1) * dr
    depth = 1e-3
    gN = depth * r / (1.0 + r ** 2) ** 1.5
    gN_face = depth * r_face / (1.0 + r_face ** 2) ** 1.5

    # Newtonian lapse (the instrument's original frozen lapse) as reference:
    phi_N = -np.concatenate([[0.0], np.cumsum((gN[1:] + gN[:-1]) * 0.5 * dr)])
    phi_N += (depth * (1.0 - 1.0 / math.sqrt(1.0 + r_max ** 2)) - phi_N[-1])
    N_ref = 1.0 + phi_N
    phi_Nf = -np.concatenate([[0.0], np.cumsum((gN_face[1:] + gN_face[:-1]) * 0.5 * dr)])
    phi_Nf += (depth * (1.0 - 1.0 / math.sqrt(1.0 + r_max ** 2)) - phi_Nf[-1])
    Nf_ref = 1.0 + phi_Nf

    a0_grid = gN[int(round(1.0 / dr))] * np.array([0.5, 1.0, 2.0])
    s_scale_grid = [1e-4, 1e-3, 1e-2]
    amp_cases = [0.1, 2.5]

    runs = []
    for amp_z in amp_cases:
        # reference run on the original toy lapse
        ref = run_mesh(N_ref, Nf_ref, amp_z=amp_z)
        ref["mu"] = "reference_toy_lapse"
        ref["amp_z"] = amp_z
        ref["channel"] = "reference"
        ref["a0_band"] = None
        runs.append(ref)
        for a0 in a0_grid:
            for name, x_of_y in MODELS.items():
                phi_mu, g_mu = lapse_from_mu(gN, x_of_y, a0, dr, r_max)
                phi_mf, _ = lapse_from_mu(gN_face, x_of_y, a0, dr, r_max)
                res = run_mesh(1.0 + phi_mu, 1.0 + phi_mf, amp_z=amp_z)
                res["mu"] = name
                res["amp_z"] = amp_z
                res["channel"] = "lapse"
                res["a0_band"] = float(a0)
                res["g_mu_over_gN_at_1mpc"] = float(g_mu[int(round(1.0 / dr))] / gN[int(round(1.0 / dr))])
                res["well_depth"] = float(-phi_mu[0])
                runs.append(res)
                print(f"lapse amp={amp_z} a0={a0:.2e} {name:>10}: ret={res['retention_1mpc']:.6f} "
                      f"drift={res['global_energy_drift']:.2e} overshoot={res['overshoot_peak_ratio']:.4f}")
        for s_scale in s_scale_grid:
            for name in MODELS:
                kap = make_constitutive(name, s_scale)
                res = run_mesh(N_ref, Nf_ref, amp_z=amp_z, kappa_fn=kap)
                res["mu"] = name
                res["amp_z"] = amp_z
                res["channel"] = "constitutive"
                res["s_scale"] = s_scale
                runs.append(res)
                print(f"const amp={amp_z} s_scale={s_scale:.0e} {name:>10}: ret={res['retention_1mpc']:.6f} "
                      f"drift={res['global_energy_drift']:.2e} overshoot={res['overshoot_peak_ratio']:.4f}")

    # divergence ranking: max pairwise spread per observable vs drift floor
    obs_keys = ["retention_1mpc", "t_half_inner_energy", "t_quarter_inner_energy",
                "late_ein_slope", "overshoot_peak_ratio"]
    ranking = {}
    for amp_z in amp_cases:
        for channel, band_grid, band_key in (("lapse", a0_grid, "a0_band"),
                                             ("constitutive", s_scale_grid, "s_scale")):
            for band in band_grid:
                subset = [rn for rn in runs
                          if rn.get("amp_z") == amp_z and rn.get("channel") == channel
                          and rn.get(band_key) == float(band) and rn.get("mu") in MODELS]
                for k in obs_keys:
                    vals = [rn[k] for rn in subset if rn[k] is not None]
                    if len(vals) >= 2:
                        key = (channel, amp_z, float(band), k)
                        ranking[str(key)] = {
                            "channel": channel, "amp_z": amp_z, band_key: float(band),
                            "observable": k,
                            "max_spread": float(max(vals) - min(vals)),
                            "spread_over_drift": float(max(vals) - min(vals)) / max(
                                max(rn["global_energy_drift"] for rn in subset), 1e-30),
                            "by_mu": {rn["mu"]: rn[k] for rn in subset},
                        }

    best = max(ranking.values(), key=lambda d: d["spread_over_drift"]) if ranking else None
    out = {
        "generated_utc": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
        "question": "Which O9 observable best discriminates mu_std / mu_simple / mu_rar on the proven cosh-Z mesh?",
        "method": ("two mu-injection channels on the identical integrator: "
                   "(a) frozen lapse N_mu(r) = 1 + Phi_mu from g_mu = a0 x_mu(g_N/a0), edge-anchored; "
                   "(b) scalar-channel constitutive kappa(s) = J'(s)/lam_s with J' = eta*mu/(1-eta*mu) "
                   "per the corpus correspondence, s_scale swept"),
        "runs": runs,
        "divergence_ranking": ranking,
        "best_discriminator": best,
    }
    out_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "O9_MU_DISCRIMINATOR_SCOPE.json")
    with open(out_path, "w") as f:
        json.dump(out, f, indent=2)
    print(f"Wrote {out_path}")
    if best:
        band = best.get("a0_band", best.get("s_scale"))
        print(f"BEST: [{best['channel']}] {best['observable']} at amp={best['amp_z']} "
              f"band={band:.2e} spread={best['max_spread']:.4f} = "
              f"{best['spread_over_drift']:.3f}x drift floor")


if __name__ == "__main__":
    main()
