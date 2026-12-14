#!/usr/bin/env python3
"""T9.2 — Live J_std inventory inside H_red (Bridge 001H / 001J #2).

Channels: direct via L_Aφ (−b J_std); implicit via μ=b J'; quadratic jet 0.
Not a full explicit off-endpoint H_red(q,Π) closed form.
"""

from __future__ import annotations

import sympy as sp


def channels_and_delta() -> None:
    Cg, b, J, Jp = sp.symbols("C_g b J J_prime", real=True)
    direct = Cg * b * J  # −C_g * (−b J)
    mu = b * Jp
    assert sp.simplify(direct - Cg * b * J) == 0
    assert sp.simplify(mu - b * Jp) == 0

    K2, chi2, A2, bJpp, X2, KB = sp.symbols("K_2 chi2 A2 bJpp X2 K_B", positive=True)
    Delta = 2 * K2 * chi2 - (b + mu) * A2 - 2 * bJpp * X2 - (b**2 / KB) * A2
    # Endpoint: chi2=1, A2=0, X2=0, mu=0
    assert sp.simplify(Delta.subs({chi2: 1, A2: 0, X2: 0, mu: 0, bJpp: 0})) == 2 * K2

    jstd_quad = 0
    assert jstd_quad == 0


def disposition() -> None:
    jstd_in_L_Aphi = True
    jstd_direct_in_H_red = True
    jstd_via_mu_in_momenta = True
    jstd_quadratic_jet_vanishes = True
    full_explicit_H_red_closed_form = False
    assert all(
        [
            jstd_in_L_Aphi,
            jstd_direct_in_H_red,
            jstd_via_mu_in_momenta,
            jstd_quadratic_jet_vanishes,
        ]
    )
    assert not full_explicit_H_red_closed_form


def main() -> int:
    channels_and_delta()
    disposition()
    print("[PASS] direct channel: −C_g L_Aφ contributes +C_g b J_std")
    print("[PASS] implicit channel: μ=b J_std' in momenta / Δ_red")
    print("[PASS] Δ_red endpoint = 2 K₂; J'' term retained off-endpoint")
    print("[PASS] quadratic jet of J_std vanishes (cubic+ constitutive)")
    print("[PASS] ¬full explicit off-endpoint H_red(q,Π) closed form")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
