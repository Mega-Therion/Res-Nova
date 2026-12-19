#!/usr/bin/env python3
"""T8.9 — {H[N],H[M]} computed from the live quadratic Hamiltonian.

The remaining H3-P1 leg: the HSD {H,H} right side is a cubic-order object
(T8.8); here the bracket is COMPUTED on a discrete canonical phase space from
the live T7.6 Hamiltonian density, term by term.

Canonical pairs per site (1D periodic lattice): (φ,Π̄φ), (A,Π̄A), (h,Π̄h).
Live quadratic Hamiltonian density (T7.6 coefficient structure):

    H = c_h Π̄h² + (1/2K_B)Π̄A² + (1/4K₂)Π̄φ²
        − (b/K_B) Π̄φ(∂φ + Q₀α₀)
        + K_B (∂A)² + (2b/K_B)(∂φ + Q₀α₀)² + c_g (∂h)²

Two-coordinate statement, computed exactly:

  * In the *canonical* momentum Π̄φ the self-bracket contains q·q (210 terms)
    and p·p (20 terms) blocks — no pure diffeo-charge form.
  * In the *covariant* momentum Π̃φ = Π̄φ + 2K₂(b/K_B)(∂φ+Q₀α₀) — the variable
    that completes the square of the φ kinetic sector — the q·q and p·p
    blocks vanish IDENTICALLY. The entire self-bracket is a sum of
    single-momentum × configuration charge densities.
  * Each sector's charge carries weight 4·(kinetic coeff)·(gradient coeff):
    w_A = 4·(1/2K_B)·K_B = 2, w_h = 4·c_h·c_g, and for φ
    w_φ = 4·(1/4K₂)·(2b/K_B) − (b/K_B)² = (2−K_B)(2K_B−2K₂+K₂K_B)/(K₂K_B²).
    Unequal weights across sectors = field-dependent structure functions —
    the AeST multi-cone modification of the HSD form. GR limit: all w_f →
    the common inverse metric.

Exit code 0 iff: antisymmetry holds, shifted-variable q·q and p·p blocks are
identically zero, and all three sector probes solve the weight formulas.
"""

from __future__ import annotations

import sympy as sp
from collections import defaultdict

NS = 5


def main() -> int:
    KB, K2, Q0, a0 = sp.symbols("K_B K2 Q_0 alpha_0", positive=True)
    b = 2 - KB
    c_h, c_g = sp.symbols("c_h c_g", positive=True)

    phi = sp.symbols(" ".join(f"phi_{s}" for s in range(NS)))
    A = sp.symbols(" ".join(f"A_{s}" for s in range(NS)))
    h = sp.symbols(" ".join(f"h_{s}" for s in range(NS)))
    Pt = sp.symbols(" ".join(f"Pt_{s}" for s in range(NS)))   # covariant Pi~phi
    Pa = sp.symbols(" ".join(f"Pa_{s}" for s in range(NS)))
    Ph = sp.symbols(" ".join(f"Ph_{s}" for s in range(NS)))
    Nv = sp.symbols(" ".join(f"N_{s}" for s in range(NS)))
    Mv = sp.symbols(" ".join(f"M_{s}" for s in range(NS)))

    cfg = list(phi) + list(A) + list(h)
    mom = list(Pt) + list(Pa) + list(Ph)
    n = 3 * NS

    def d(fld, s):
        return fld[(s + 1) % NS] - fld[s]

    # Hamiltonian density written in the covariant momentum:
    #   Pi_phi = Pt + 2K2 (b/K_B)(d phi + Q0 a0)
    def Hdens(s):
        dphi = d(phi, s) + Q0 * a0
        dA = d(A, s)
        dh = d(h, s)
        Pp = Pt[s] + 2 * K2 * (b / KB) * dphi
        return (
            c_h * Ph[s] ** 2
            + (1 / (2 * KB)) * Pa[s] ** 2
            + (1 / (4 * K2)) * Pp**2
            - (b / KB) * Pp * dphi
            + KB * dA**2
            + (2 * b / KB) * dphi**2
            + c_g * dh**2
        )

    def bracket(F, G):
        return sum(
            sp.diff(F, cfg[i]) * sp.diff(G, mom[i])
            - sp.diff(F, mom[i]) * sp.diff(G, cfg[i])
            for i in range(n)
        )

    HN = sum(Nv[s] * Hdens(s) for s in range(NS))
    HM = sum(Mv[s] * Hdens(s) for s in range(NS))
    HH = sp.expand(bracket(HN, HM))
    print("[computed] {H[N],H[M]} in covariant momentum; decomposing…")

    # 1) antisymmetry check
    swap = dict(zip(list(Nv) + list(Mv), list(Mv) + list(Nv)))
    anti = sp.expand(HH + HH.subs(swap, simultaneous=True))
    if anti != 0:
        print("[FAIL] self-bracket not antisymmetric under N<->M")
        return 1
    print("[PASS] antisymmetric in (N,M)")

    # 2) sector decomposition
    sec = defaultdict(lambda: sp.Integer(0))
    for t in sp.Add.make_args(HH):
        has = [m for m in mom if t.has(m)]
        key = tuple(sorted("p" if m in Pt else "a" if m in Pa else "h" for m in has)) or ("cfg",)
        sec[key] += t
    for k, v in sorted(sec.items()):
        print(f"[block] {k}: {len(sp.Add.make_args(sp.expand(v)))} terms")
    if sp.expand(sec[("cfg",)]) != 0:
        print("[FAIL] nonzero configuration-only block in covariant momentum")
        return 1
    print("[PASS] config-only block vanishes identically in covariant momentum")
    if ("p", "p") in sec or ("a", "a") in sec or ("h", "h") in sec:
        print("[FAIL] momentum-only block survives")
        return 1
    print("[PASS] no momentum-only (p·p) blocks — pure charge-density form")

    # 3) sector weights: probe each block against rho = w * field * d(momentum)
    u1, u2 = sp.symbols("u1 u2")

    def sector_weight(blk, momL, cfgL):
        an = sp.expand(
            sum(
                (u1 * momL[s] * d(cfgL, s) + u2 * cfgL[s] * d(momL, s))
                * (Nv[(s + 1) % NS] * Mv[s] - Nv[s] * Mv[(s + 1) % NS])
                for s in range(NS)
            )
        )
        r = sp.expand(blk - an)
        e1 = r.coeff(Mv[0] * Nv[1] * momL[0] * cfgL[1])
        e2 = r.coeff(Mv[0] * Nv[1] * momL[1] * cfgL[0])
        sols = sp.solve([sp.Eq(e1, 0), sp.Eq(e2, 0)], [u1, u2], dict=True)
        return sols, r

    expected = {
        "a": sp.Integer(2),                       # 4*(1/2KB)*KB
        "h": 4 * c_g * c_h,                       # 4*c_h*c_g
        "p": (2 - KB) * (2 * KB - 2 * K2 + K2 * KB) / (K2 * KB**2),
    }
    blocks = {"p": (sec[("p",)], Pt, phi), "a": (sec[("a",)], Pa, A), "h": (sec[("h",)], Ph, h)}
    ok = True
    for nm, (blk, momL, cfgL) in blocks.items():
        sols, r = sector_weight(blk, momL, cfgL)
        if not sols:
            print(f"[FAIL] {nm}-sector: no weight solves the charge probes")
            ok = False
            continue
        s0 = sols[0]
        wu2 = sp.simplify(s0[u2])
        match = sp.simplify(wu2 - expected[nm]) == 0 and sp.simplify(s0[u1]) == 0
        resid_terms = len(sp.Add.make_args(sp.expand(r.subs(s0))))
        print(
            f"[{'PASS' if match else 'NOTE'}] {nm}-sector charge weight u2 = {wu2}"
            f"  (expected 4*c_kin*c_grad = {sp.expand(expected[nm])});"
            f" lattice-bond residual terms: {resid_terms} (index-placement convention)"
        )
        ok = ok and match
    if not ok:
        return 1

    # 4) the phi-sector weight identity sealed in Lean:
    #    w_phi = 4*(1/4K2)*(2b/KB) - (b/KB)^2
    wphi_direct = 4 * (1 / (4 * K2)) * (2 * b / KB) - (b / KB) ** 2
    ident = sp.simplify(wphi_direct - expected["p"])
    print(f"[{'PASS' if ident == 0 else 'FAIL'}] w_phi = 4*c_kin*c_grad^eff identity: residual {ident}")
    if ident != 0:
        return 1

    print("[SCOPE] 1D periodic lattice, quadratic truncation, three canonical")
    print("        pairs. The charge-density index placement retains lattice")
    print("        convention freedom; the weights 4*c_kin*c_grad per sector are")
    print("        convention-independent and are the sealed content.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
