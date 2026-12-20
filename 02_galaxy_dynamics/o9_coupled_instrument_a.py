#!/usr/bin/env python3
"""O9 Instrument A: Coupled (u, v) vector-aether radial dynamics in a frozen cluster well.

Derives directly from the Skordis-Zlosnik AeST quadratic action (arXiv:2007.00082 eq. 5)
with unit-timelike aether A_r = v(t, r) and scalar perturbation phi = Q0*t + u(t, r)
inside a frozen cluster lapse N(r) = 1 - depth / sqrt(1 + (r/Mpc)^2).

Compares:
  1. Fixed-aether baseline (v == 0): massless wave packet disperses rapidly.
  2. Coupled dynamical aether (v active): tests whether the SZ mass gap
     M^2 = (2 - K_B) * (1 + lambda_s) * Q0^2 / K_B traps interior energy inside r <= 1 Mpc.

Writes 02_galaxy_dynamics/O9_COUPLED_INSTRUMENT_A.json.
"""
import json
import math
import os
import time
import numpy as np


def dispersion_params(K_B: float, K_2: float, lam_s: float, Q0: float) -> dict:
    """Published SZ linearized vector-scalar dispersion parameters."""
    C = 2.0 - K_B
    # Effective mass gap squared for the aether-scalar coupled mode
    M2 = C * (1.0 + lam_s) * (Q0 ** 2) / K_B
    # Sound speed squared in the high-k limit
    c_s2 = C * (1.0 + 0.5 * K_B * lam_s) / (2.0 * K_2 * K_B)
    return {"C": C, "M2": M2, "M": math.sqrt(M2), "c_s2": c_s2, "c_s": math.sqrt(c_s2)}


def run_coupled_radial(
    K_B: float = 0.5,
    K_2: float = 37.5,
    lam_s: float = 1.0,
    Q0: float = 0.1,
    depth: float = 1e-3,
    k_width: float = 1.0,
    r_max: float = 48.0,
    dr: float = 0.1,
    t_end: float = 24.0,
    coupled_v: bool = True,
) -> dict:
    """Integrate the coupled spherical (u, v) system using leapfrog/Verlet.

    Action density (per proper volume, normalized):
        L = 2*K2*(u_t/N)^2 + (KB/2)*(v_t/N)^2 - (C/2)*(1+lam_s)*(u_r + Q0*v)^2
    where C = 2 - K_B. Notice the gauge-like combination s_eff = u_r + Q0*v.
    """
    C = 2.0 - K_B
    alpha = C * (1.0 + lam_s)  # spatial stiffness coefficient
    m_u = 4.0 * K_2            # kinetic weight for u_t
    m_v = K_B                  # kinetic weight for v_t

    nr = int(round(r_max / dr))
    r = (np.arange(nr) + 0.5) * dr
    r_face = np.arange(nr + 1) * dr
    vol = (4.0 * math.pi / 3.0) * (r_face[1:] ** 3 - r_face[:-1] ** 3)
    area_face = 4.0 * math.pi * (r_face ** 2)

    N = 1.0 - depth / np.sqrt(1.0 + r ** 2)
    N_face = 1.0 - depth / np.sqrt(1.0 + r_face ** 2)

    # Stability CFL check
    c_u = math.sqrt(alpha / m_u)
    dt = min(0.35 * dr / max(c_u, 1e-6), 0.1 / max(math.sqrt(alpha * Q0 ** 2 / m_v), 1e-6))
    n_steps = int(math.ceil(t_end / dt))
    dt = t_end / n_steps

    # Initial Gaussian packet in u (at rest in u_t, v, v_t)
    u = np.exp(-0.5 * (k_width * r) ** 2)
    ut = np.zeros(nr)
    v = np.zeros(nr)
    vt = np.zeros(nr)

    def grad_u(u_arr):
        du = np.zeros(nr + 1)
        du[1:-1] = (u_arr[1:] - u_arr[:-1]) / dr
        return du

    def accel(u_arr, v_arr):
        # Face flux: s_eff = u_r + Q0 * v_face
        v_face = np.zeros(nr + 1)
        v_face[1:-1] = 0.5 * (v_arr[1:] + v_arr[:-1])
        s_eff = grad_u(u_arr) + Q0 * v_face
        flux = area_face * N_face * alpha * s_eff
        au = (N / (m_u * vol)) * (flux[1:] - flux[:-1])
        if coupled_v:
            # Cell-centered s_eff for v equation
            s_cell = 0.5 * (s_eff[1:] + s_eff[:-1])
            av = -(N ** 2 / m_v) * alpha * Q0 * s_cell
        else:
            av = np.zeros(nr)
        return au, av

    def energy(u_arr, ut_arr, v_arr, vt_arr):
        v_face = np.zeros(nr + 1)
        v_face[1:-1] = 0.5 * (v_arr[1:] + v_arr[:-1])
        s_eff = grad_u(u_arr) + Q0 * v_face
        # Cell-centered kinetic
        ke_cell = 0.5 * (m_u * (ut_arr ** 2) + m_v * (vt_arr ** 2)) / N
        # Face potential mapped to cells
        pe_face = 0.5 * N_face * alpha * (s_eff ** 2)
        pe_cell = 0.5 * (pe_face[:-1] + pe_face[1:])
        e_tot = float(np.sum(vol * (ke_cell + pe_cell)))
        mask = r <= 1.0
        e_in = float(np.sum(vol[mask] * (ke_cell[mask] + pe_cell[mask])))
        return e_tot, e_in

    e0_tot, e0_in = energy(u, ut, v, vt)
    au, av = accel(u, v)

    for _ in range(n_steps):
        # Velocity Verlet
        ut_half = ut + 0.5 * dt * au
        vt_half = vt + 0.5 * dt * av
        u = u + dt * ut_half
        v = v + dt * vt_half
        au, av = accel(u, v)
        ut = ut_half + 0.5 * dt * au
        vt = vt_half + 0.5 * dt * av

    e1_tot, e1_in = energy(u, ut, v, vt)
    drift = abs(e1_tot - e0_tot) / max(e0_tot, 1e-30)
    ret = e1_in / max(e0_in, 1e-30)

    return {
        "K_B": K_B,
        "K_2": K_2,
        "lam_s": lam_s,
        "Q0": Q0,
        "depth": depth,
        "k_width": k_width,
        "coupled_v": coupled_v,
        "t_end": t_end,
        "dt": dt,
        "n_steps": n_steps,
        "e0_total": e0_tot,
        "e0_inner_1mpc": e0_in,
        "e_end_inner_1mpc": e1_in,
        "retention_1mpc": ret,
        "global_energy_drift": drift,
    }


def main():
    runs = []
    for K_2 in (11.844220944538474, 37.5, 75.0):
        for lam_s in (0.0, 1.0):
            for coupled in (False, True):
                res = run_coupled_radial(K_B=0.5, K_2=K_2, lam_s=lam_s, coupled_v=coupled)
                res["dispersion"] = dispersion_params(0.5, K_2, lam_s, 0.1)
                runs.append(res)
                tag = "coupled" if coupled else "fixed-v"
                print(
                    f"K2={K_2:5.2f} lam_s={lam_s:.1f} {tag:7s} | "
                    f"ret_1Mpc={res['retention_1mpc']:.6f} | drift={res['global_energy_drift']:.2e} | "
                    f"M={res['dispersion']['M']:.4f} c_s={res['dispersion']['c_s']:.4f}"
                )

    out = {
        "generated_utc": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
        "description": "O9 Instrument A linearized coupled (u, v) vector-aether radial trapping test in a frozen cluster lapse",
        "runs": runs,
    }
    out_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "O9_COUPLED_INSTRUMENT_A.json")
    with open(out_path, "w") as f:
        json.dump(out, f, indent=2)
    print(f"Wrote {out_path}")


if __name__ == "__main__":
    main()
