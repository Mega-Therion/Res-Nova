#!/usr/bin/env python3
"""O9 Nonlinear Instrument A: staggered-mesh coupled (u, v) with full cosh K(Q) to 1 Gyr.

Upgrades o9_coupled_instrument_a.py by:
  1. Placing v(t, r) directly on the radial faces alongside u_r, making
     s_eff = u_r + Q0 * v exact with zero cell-averaging overshoot.
  2. Using the full untruncated K(Q) = 2*K2*Z0^2*(cosh Z - 1), Z = (u_t/N)/Z0,
     inverted cleanly at each step via exact arcsinh on the canonical momentum
     p_u = K_Q = 2*K2*Z0*sinh(Z).
  3. Evolving to t_end = 306.6014 Mpc (1 Gyr) in a frozen cluster lapse
     N(r) = 1 - depth / sqrt(1 + (r/Mpc)^2).

Writes 02_galaxy_dynamics/O9_NONLINEAR_COSH_1GYR.json.
"""
import json
import math
import os
import time
import numpy as np


def run_staggered_cosh(
    K_B: float = 0.5,
    K_2: float = 37.5,
    lam_s: float = 1.0,
    Q0: float = 0.1,
    Z0_frac: float = 0.003,
    amp_z: float = 1.0,
    depth: float = 1e-3,
    k_width: float = 1.0,
    r_max: float = 128.0,
    dr: float = 0.25,
    t_end: float = 306.6014,
) -> dict:
    """Velocity-Verlet integration of the staggered spherical (u, v) cosh system."""
    C = 2.0 - K_B
    alpha = C * (1.0 + lam_s)
    Z0 = Z0_frac * Q0
    m_v = K_B
    norm_u = 4.0 * K_2  # small-Z limit of d(K_Q)/d(u_t/N)

    nr = int(round(r_max / dr))
    r = (np.arange(nr) + 0.5) * dr
    r_face = np.arange(nr + 1) * dr
    vol = (4.0 * math.pi / 3.0) * (r_face[1:] ** 3 - r_face[:-1] ** 3)
    area_face = 4.0 * math.pi * (r_face ** 2)
    # Dual face volumes for staggered v (interior faces only)
    vol_face = np.zeros(nr + 1)
    vol_face[1:-1] = 0.5 * (vol[:-1] + vol[1:])

    N = 1.0 - depth / np.sqrt(1.0 + r ** 2)
    N_face = 1.0 - depth / np.sqrt(1.0 + r_face ** 2)

    # CFL based on linear sound speed
    c_u = math.sqrt(alpha / norm_u)
    w_v = math.sqrt(alpha * Q0 ** 2 / m_v)
    dt = min(0.35 * dr / max(c_u, 1e-6), 0.12 / max(w_v, 1e-6))
    n_steps = int(math.ceil(t_end / dt))
    dt = t_end / n_steps

    # Initial packet in canonical momentum p_u (exact nonlinear cosh amplitude amp_z in Z)
    u = np.zeros(nr)
    Z_init = amp_z * np.exp(-0.5 * (k_width * r) ** 2)
    p_u = 2.0 * K_2 * Z0 * np.sinh(Z_init)  # p_u = K_Q
    v = np.zeros(nr + 1)
    p_v = np.zeros(nr + 1)

    def u_t_from_pu(pu_arr):
        # Exact inversion: p_u = 2*K2*Z0*sinh(Z) => Z = asinh(p_u/(2*K2*Z0))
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
        # dp_u / dt = r^-2 d_r (r^2 N alpha s_eff)
        f_u = (flux[1:] - flux[:-1]) / vol
        # dp_v / dt = -N_face * alpha * Q0 * s_eff (on interior faces)
        f_v = np.zeros(nr + 1)
        f_v[1:-1] = -N_face[1:-1] * alpha * Q0 * s[1:-1]
        return f_u, f_v

    def energies(u_arr, pu_arr, v_arr, pv_arr):
        _, Z = u_t_from_pu(pu_arr)
        # Legendre transform of K(Z) = 2*K2*Z0^2*(cosh Z - 1): H_u = Z*K_Q - K(Z)
        ke_u = N * 2.0 * K_2 * (Z0 ** 2) * (Z * np.sinh(Z) - (np.cosh(Z) - 1.0))
        ke_v = np.zeros(nr + 1)
        ke_v[1:-1] = 0.5 * N_face[1:-1] * (pv_arr[1:-1] ** 2) / m_v
        s = s_eff_face(u_arr, v_arr)
        pe_f = 0.5 * N_face * alpha * (s ** 2)
        e_tot = float(np.sum(vol * ke_u) + np.sum(vol_face[1:-1] * (ke_v[1:-1] + pe_f[1:-1])))
        m_cell = r <= 1.0
        m_face = (r_face <= 1.0) & (np.arange(nr + 1) > 0) & (np.arange(nr + 1) < nr)
        e_in = float(np.sum(vol[m_cell] * ke_u[m_cell]) + np.sum(vol_face[m_face] * (ke_v[m_face] + pe_f[m_face])))
        return e_tot, e_in

    e0_tot, e0_in = energies(u, p_u, v, p_v)
    f_u, f_v = forces(u, v)

    for _ in range(n_steps):
        p_u = p_u + 0.5 * dt * f_u
        p_v = p_v + 0.5 * dt * f_v
        ut, _ = u_t_from_pu(p_u)
        vt = (N_face / m_v) * p_v
        u = u + dt * ut
        v = v + dt * vt
        f_u, f_v = forces(u, v)
        p_u = p_u + 0.5 * dt * f_u
        p_v = p_v + 0.5 * dt * f_v

    e1_tot, e1_in = energies(u, p_u, v, p_v)
    drift = abs(e1_tot - e0_tot) / max(e0_tot, 1e-30)
    ret = e1_in / max(e0_in, 1e-30)

    return {
        "K_B": K_B,
        "K_2": K_2,
        "lam_s": lam_s,
        "amp_z": amp_z,
        "depth": depth,
        "t_end": t_end,
        "n_steps": n_steps,
        "dt": dt,
        "e0_total": e0_tot,
        "e0_inner_1mpc": e0_in,
        "e_end_inner_1mpc": e1_in,
        "retention_1mpc": ret,
        "global_energy_drift": drift,
    }


def main():
    runs = []
    for K_2 in (11.844220944538474, 37.5, 75.0):
        for amp_z in (0.1, 1.0, 2.5):
            res = run_staggered_cosh(K_2=K_2, lam_s=1.0, amp_z=amp_z)
            runs.append(res)
            print(
                f"K2={K_2:5.2f} amp_Z={amp_z:.1f} | ret_1Gyr={res['retention_1mpc']:.6e} | "
                f"drift={res['global_energy_drift']:.2e} | steps={res['n_steps']}"
            )
    out = {
        "generated_utc": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
        "description": "O9 nonlinear cosh K(Q) staggered-mesh 1 Gyr radial trapping sweep (frozen cluster lapse)",
        "runs": runs,
    }
    out_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "O9_NONLINEAR_COSH_1GYR.json")
    with open(out_path, "w") as f:
        json.dump(out, f, indent=2)
    print(f"Wrote {out_path}")


if __name__ == "__main__":
    main()
