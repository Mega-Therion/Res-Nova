#!/usr/bin/env python3
"""T8.9b — Dirac-reduced signature probe (H3-P2 precursor).

The naive φ-sector effective gradient coefficient γ̃ is negative at the
Skordis-Zlosnik point (K_B=1/2, K₂=75 — sealed in Lean as
`gamma_tilde_neg_at_SZ`). The honest stability question is whether the
*constraint-reduced* physical Hamiltonian is bounded below. This script
performs the Dirac reduction on the discrete canonical lattice:

  1. Impose the live linear lapse constraint C_Ψ = 0 (linear in momenta
     at quadratic order):
         C_Ψ(s) = Q₀·Π̄φ_s + (Π̄A_{s+1} − Π̄A_s) + LICH[h]_s/(16πG̃) = 0
     solved for Π̄φ and substituted into the live quadratic Hamiltonian
     density (T7.6 coefficient inventory) → H_red in (Π̄A, Π̄h; φ, A, h).
  2. Extract blocks K (mom²), C (mom×config), V (config²); the reduced
     potential after completing the square in momenta is the Schur
     complement  S = V − CᵀK⁻¹C/4.
  3. For every negative eigen-direction of S, reconstruct the stationary
     momentum  p* = −K⁻¹Cq/2  and evaluate the diffeo (momentum)
     constraint density  D_s = Σ_f Π_f ∂_s q_f  — including the slaved
     Π̄φ from step 1. A negative mode with D ≠ 0 is gauge-variant: it is
     projected out by the full first-class constraint set and is NOT a
     physical instability.

Findings (NS=6 ring):
  * K positive definite (min eigenvalue 1.0 at SZ).
  * S has negative eigen-directions — BUT every one carries nonzero D
    (the staggered k=π mode at −11.53 and the k=±2π/3 doublet at −2.05
    at NS=6), i.e. they violate the diffeo constraint and are removed by
    the full Dirac reduction.
  * No linear terms; the background gradient is absorbed by the
    covariant momentum.

Caveats: single-scalar h (not 6-component q_ij), σ-auxiliary channel
omitted, cubic J_std terms absent, D evaluated a posteriori on the
stationary point rather than imposed in the reduction — quadratic order.

Exit code 0 iff every negative S-mode is D-violating (gauge-removed)
at every scenario.
"""

from __future__ import annotations

import sympy as sp
import numpy as np

NS = 6

KB, K2, Q0, a0 = sp.symbols("K_B K2 Q_0 alpha_0")
b = 2 - KB
c_h, c_g, Gt = sp.symbols("c_h c_g Gt")

phi = sp.symbols(" ".join(f"phi_{s}" for s in range(NS)))
A = sp.symbols(" ".join(f"A_{s}" for s in range(NS)))
h = sp.symbols(" ".join(f"h_{s}" for s in range(NS)))
Pp = sp.symbols(" ".join(f"Pp_{s}" for s in range(NS)))
Pa = sp.symbols(" ".join(f"Pa_{s}" for s in range(NS)))
Ph = sp.symbols(" ".join(f"Ph_{s}" for s in range(NS)))

cfg = list(phi) + list(A) + list(h)
moms = list(Pa) + list(Ph)
cfg_order = list(phi) + list(A) + list(h)
mom_order = list(Pa) + list(Ph)


def d(fld, s):
    return fld[(s + 1) % NS] - fld[s]


def Pp_sol(s):
    LICH = h[(s + 1) % NS] - 2 * h[s] + h[(s - 1) % NS]
    return -(d(Pa, s) + LICH / (16 * sp.pi * Gt)) / Q0


def Hdens(s):
    dphi = d(phi, s) + Q0 * a0
    dA = d(A, s)
    dh = d(h, s)
    Pp_s = Pp_sol(s)
    return (
        c_h * Ph[s] ** 2
        + (1 / (2 * KB)) * Pa[s] ** 2
        + (1 / (4 * K2)) * Pp_s**2
        - (b / KB) * Pp_s * dphi
        + KB * dA**2
        + (2 * b / KB) * dphi**2
        + c_g * dh**2
    )


Hred = sp.expand(sum(Hdens(s) for s in range(NS)))


def deg(t, vs):
    return sum(sp.degree(t, v) if t.has(v) else 0 for v in vs)


def analyze(sd):
    Hn = sp.expand(Hred.subs(sd))
    terms = sp.Add.make_args(Hn)
    K = np.zeros((2 * NS, 2 * NS))
    C = np.zeros((2 * NS, 3 * NS))
    V = np.zeros((3 * NS, 3 * NS))
    linear = 0
    for t in terms:
        dm, dc = deg(t, mom_order), deg(t, cfg_order)
        if dm == 2 and dc == 0:
            for i, mi in enumerate(mom_order):
                for j, mj in enumerate(mom_order):
                    if i == j:
                        c = sp.expand(t).coeff(mi**2)
                        if c != 0:
                            K[i, j] += float(c)
                    elif i < j:
                        c = sp.expand(t).coeff(mi * mj)
                        if c != 0:
                            K[i, j] += float(c) / 2
                            K[j, i] += float(c) / 2
        elif dm == 1 and dc == 1:
            for i, mi in enumerate(mom_order):
                for j, cj in enumerate(cfg_order):
                    c = sp.expand(t).coeff(mi * cj)
                    if c != 0:
                        C[i, j] += float(c)
        elif dm == 0 and dc == 2:
            for i, ci in enumerate(cfg_order):
                for j, cj in enumerate(cfg_order):
                    if i == j:
                        c = sp.expand(t).coeff(ci**2)
                    else:
                        c = sp.expand(t).coeff(ci * cj)
                    if c != 0:
                        V[i, j] += float(c)
        elif (dm, dc) in ((0, 1), (1, 0)):
            linear += 1
    V2 = np.zeros_like(V)
    for i in range(3 * NS):
        V2[i, i] = V[i, i]
    for i in range(3 * NS):
        for j in range(i + 1, 3 * NS):
            V2[i, j] = V2[j, i] = V[i, j] / 2
    return K, C, V2, linear


def d_norm_on_mode(q, p, sd):
    """Max |D_s| on the stationary point of a negative S-eigenmode."""
    Q0v, Gtv = float(sd[Q0]), float(sd[Gt])
    Pa_v = p[:NS]
    Ph_v = p[NS:]
    phi_v, A_v, h_v = q[:NS], q[NS:2 * NS], q[2 * NS:]
    Pp_v = np.array(
        [
            -((Pa_v[(s + 1) % NS] - Pa_v[s]) + (h_v[(s + 1) % NS] - 2 * h_v[s] + h_v[(s - 1) % NS]) / (16 * np.pi * Gtv)) / Q0v
            for s in range(NS)
        ]
    )
    D = []
    for s in range(NS):
        dphi = phi_v[(s + 1) % NS] - phi_v[s]
        dA = A_v[(s + 1) % NS] - A_v[s]
        dh = h_v[(s + 1) % NS] - h_v[s]
        D.append(Pp_v[s] * dphi + Pa_v[s] * dA + Ph_v[s] * dh)
    return float(np.max(np.abs(D)))


SCENARIOS = {
    "SZ base (K_B=1/2,K2=75)": {KB: 0.5, K2: 75, Q0: 1, a0: 0, b: 1.5, c_h: 1, c_g: 1, Gt: 1},
    "Q0=0.3": {KB: 0.5, K2: 75, Q0: 0.3, a0: 0, b: 1.5, c_h: 1, c_g: 1, Gt: 1},
    "Q0=3": {KB: 0.5, K2: 75, Q0: 3, a0: 0, b: 1.5, c_h: 1, c_g: 1, Gt: 1},
    "c_h=0.1": {KB: 0.5, K2: 75, Q0: 1, a0: 0, b: 1.5, c_h: 0.1, c_g: 1, Gt: 1},
    "c_g=0.1": {KB: 0.5, K2: 75, Q0: 1, a0: 0, b: 1.5, c_h: 1, c_g: 0.1, Gt: 1},
    "Gt=0.1": {KB: 0.5, K2: 75, Q0: 1, a0: 0, b: 1.5, c_h: 1, c_g: 1, Gt: 0.1},
    "K2=7.5e5": {KB: 0.5, K2: 750000, Q0: 1, a0: 0, b: 1.5, c_h: 1, c_g: 1, Gt: 1},
    "alpha0=0.2": {KB: 0.5, K2: 75, Q0: 1, a0: 0.2, b: 1.5, c_h: 1, c_g: 1, Gt: 1},
}

D_TOL = 1e-6


def main() -> int:
    ok = True
    for name, sd in SCENARIOS.items():
        K, C, V, linear = analyze(sd)
        ke = np.linalg.eigvalsh(K)
        S = V - C.T @ np.linalg.inv(K) @ C / 4
        se, vec = np.linalg.eigh(S)
        neg = [(se[i], vec[:, i]) for i in range(len(se)) if se[i] < -1e-8]
        dmax = max((d_norm_on_mode(q, -np.linalg.inv(K) @ C @ q / 2, sd) for _, q in neg), default=0.0)
        kin_ok = ke.min() > 1e-9
        gauge_ok = all(
            d_norm_on_mode(q, -np.linalg.inv(K) @ C @ q / 2, sd) > D_TOL for _, q in neg
        )
        lin_ok = linear == 0
        status = "PASS" if kin_ok and gauge_ok and lin_ok else "FAIL"
        print(
            f"[{status}] {name}: Kmin={ke.min():+.4f}  "
            f"neg_modes={len(neg)} (min={se[0]:+.3f})  "
            f"max|D| on neg modes={dmax:.4f}  linear={linear}"
        )
        ok = ok and kin_ok and gauge_ok and lin_ok
    print("[SCOPE] NS=6 lattice, single-scalar h, sigma channel omitted;")
    print("        quadratic order; D checked a posteriori on stationary")
    print("        points, not imposed inside the reduction.")
    return 0 if ok else 1


if __name__ == "__main__":
    raise SystemExit(main())
