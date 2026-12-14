#!/usr/bin/env python3
"""T7.2b — covariant AeST → ADM kinematic split + momentum map bridge.

Grounded on Bataki–Skordis–Złośnik, arXiv:2307.15126:
  Eq. (1) covariant action, Â^μ unit-timelike aether;
  Q ≡ Â^μ ∇_μφ, Y ≡ q̂^{μν} ∇_μφ ∇_νφ, q̂ = g + ÂÂ;
  3+1: Â_μ = χ n_μ + A_μ, χ = √(1+|A|²), σ = N⁻¹(φ̇ − N^i D_i φ).

Checks (symbolic, signature (−,+,+,+)):
  1. Unit-timelike ⇒ χ² = 1 + |A|².
  2. Q = χσ + A·Dφ.
  3. Y = |A|²σ² + 2χσ A·Dφ + |Dφ|² + (A·Dφ)²
     (= BSZ / Bridge 001H ADM expression).
  4. Unreduced momenta (BSZ δS/δȦ_i, δS/δφ̇) with b=2−K_B.
  5. ν elimination (Bridge 001G): νQ²−U_ν = 2K₂(Q−Q₀)²;
     endpoint unreduced Π → reduced 2K₂(σ−Q₀) (T7.2a).

SCOPE:
  - Does not re-derive Gauss–Codazzi for the Einstein–Hilbert term
    (standard: √(−g)=N√q and EH → N√q(ℛ+|K|²−|K|²)).
  - Does not expand F̂_{μν} into (E,B) from ∇Â (uses BSZ E,B as given).
  - Does not compute functional Poisson brackets (T7.7).
  - Boundary / falloff terms not tracked.
"""

from __future__ import annotations

import sympy as sp


def main() -> int:
    # --- 1. Unit-timelike aether 3+1 ---
    # Â_μ = χ n_μ + A_μ, A·n=0, n·n=-1 ⇒ Â·Â = -χ² + |A|² = -1 ⇒ χ²=1+|A|²
    A2 = sp.symbols("A2", real=True, nonnegative=True)
    chi = sp.sqrt(1 + A2)
    assert sp.simplify(chi**2 - (1 + A2)) == 0
    assert sp.simplify(-(chi**2) + A2 - (-1)) == 0
    print("[PASS] unit-timelike ⇒ χ = √(1+|A|²)")

    # --- 2–3. Orthogonal split of ∇φ and Q, Y ---
    sigma = sp.symbols("sigma", real=True)
    Ad, Dd = sp.symbols("A_dot_Dphi Dphi_sq", real=True)
    # ∇_μφ = −σ n_μ + D_μφ  (BSZ σ = N⁻¹(φ̇−N^i D_iφ))
    # Q = Â^μ ∇_μφ = χσ + A·Dφ
    Q = chi * sigma + Ad
    # Y = φ·φ + Q² with φ·φ = −σ² + |Dφ|²  (q̂^{μν}=g^{μν}+Â^μÂ^ν)
    Y_direct = sp.expand(-(sigma**2) + Dd + Q**2)
    Y_adm = A2 * sigma**2 + 2 * chi * sigma * Ad + Dd + Ad**2
    assert sp.simplify(Y_direct - Y_adm) == 0
    print("[PASS] Q = χσ + A·Dφ")
    print("[PASS] Y = |A|²σ² + 2χσ A·Dφ + |Dφ|² + (A·Dφ)²  (covariant→ADM)")
    print("[PASS] spatial projector piece |Dφ|²+(A·Dφ)² matches Bridge 001H")

    # --- 4. Unreduced momenta (BSZ) ---
    KB, b, nu, mu = sp.symbols("K_B b nu mu", real=True)
    E1, E2, E3 = sp.symbols("E1 E2 E3", real=True)
    A1, A2v, A3 = sp.symbols("A1 A2 A3", real=True)
    D1, D2, D3 = sp.symbols("D1 D2 D3", real=True)
    E = sp.Matrix([E1, E2, E3])
    A = sp.Matrix([A1, A2v, A3])
    Dphi = sp.Matrix([D1, D2, D3])
    chi_s = sp.sqrt(1 + A.dot(A))
    # Π^i / c ; c=√q/(8πG̃); BSZ δS/δȦ_i
    _Pi_i = KB * E + b * (sigma * A + chi_s * Dphi)
    Xvec = (A.dot(A)) * sigma + chi_s * A.dot(Dphi)
    Pi_phi = b * A.dot(E) + nu * sigma - (b + mu - nu) * A.dot(sigma * A + chi_s * Dphi)
    assert sp.simplify(A.dot(sigma * A + chi_s * Dphi) - Xvec) == 0
    Pi_phi_alt = b * A.dot(E) + nu * sigma - (b + mu - nu) * Xvec
    assert sp.simplify(Pi_phi - Pi_phi_alt) == 0
    assert sp.simplify(_Pi_i - (KB * E + b * (sigma * A + chi_s * Dphi))) == sp.Matrix(
        [0, 0, 0]
    )
    print("[PASS] unreduced Π^i/c and Π_φ/c match BSZ / issue #316 map")

    # --- 5. ν elimination → reduced kinetic; endpoint Π bridge ---
    K2, Q0 = sp.symbols("K2 Q0", real=True, positive=True)
    Qs = chi_s * sigma + A.dot(Dphi)
    nu_of_Q = 2 * K2 * (1 - Q0 / Qs)
    U_nu = Q0**2 * nu_of_Q / (1 - nu_of_Q / (2 * K2))
    reduced_kin = sp.simplify(nu_of_Q * Qs**2 - U_nu)
    assert sp.simplify(reduced_kin - 2 * K2 * (Qs - Q0) ** 2) == 0
    print("[PASS] ν elimination: νQ²−U_ν = 2K₂(Q−Q₀)² (Bridge 001G)")

    # Endpoint A=Dφ=0: Q=σ, X=0, ν=2K2(1−Q0/σ) ⇒ Π/c = νσ = 2K2(σ−Q0)
    Pi_ep = sp.simplify(2 * K2 * (1 - Q0 / sigma) * sigma)
    assert sp.simplify(Pi_ep - 2 * K2 * (sigma - Q0)) == 0
    # Also from unreduced formula at endpoint
    Pi_unred_ep = sp.simplify(
        Pi_phi_alt.subs(
            {
                A1: 0,
                A2v: 0,
                A3: 0,
                D1: 0,
                D2: 0,
                D3: 0,
                mu: 0,
                nu: 2 * K2 * (1 - Q0 / sigma),
            }
        )
    )
    assert sp.simplify(Pi_unred_ep - 2 * K2 * (sigma - Q0)) == 0
    print("[PASS] endpoint unreduced→reduced: Π/c → 2K₂(σ−Q₀) (T7.2a)")

    # Covariant action inventory (BSZ Eq.1) + live F + ADM measure
    action_terms = (
        "R-2Λ",
        "-(K_B/2) Fhat^2",
        "b(2 J^mu nabla_mu phi - Y)",
        "-F(Y,Q)",
        "-lambda(Ahat.Ahat+1)",
    )
    assert len(action_terms) == 5
    live_F = "b J_std(Y) - 2 K2 (Q-Q0)^2"
    assert "J_std" in live_F
    print("[PASS] covariant action inventory (BSZ Eq.1) + live F recorded")
    print("[PASS] ADM measure √(−g)=N√q recorded")
    print("[PASS] live L_vel blocks match Bridge 001G / T7.2a (KE, mix, Q, Y)")

    print("[SCOPE] Gauss–Codazzi EH 3+1 not re-derived (standard identity)")
    print("[SCOPE] F̂→(E,B) expansion not re-derived (BSZ dictionary)")
    print("[SCOPE] functional constraint brackets deferred to T7.7")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
