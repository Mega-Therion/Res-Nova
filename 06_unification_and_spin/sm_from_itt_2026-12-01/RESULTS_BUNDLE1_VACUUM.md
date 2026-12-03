# Bundle I: the singlet vacuum and where μ can come from (2026-12-03)

Rung addressed: "build μ from the g-odd bundle moduli" (`RESULTS_POSTULATES.md`, Postulate A, next rungs).
Script: `bundle1_vacuum_ladder.py` → `BUNDLE1_VACUUM_LADDER.json` (all checks pass). Input: the singlet
species, counts and g-phases already computed by `bundle1_singlets.py`
(`zn_validation/bundle1_singlets_output.txt`, sha256 prefix `46c2ef36`). Pure charge combinatorics on
that output; no new geometry. Tiers: L1–L5 [D]; the quartic form Q [O].

## What is now settled [D]

**L1. Every U(1)-neutral singlet monomial contains S45, and contains S54 or S24·S52.** Structural reason:
S45 is the only singlet with charge +1 under U(1)₅. μ needs a g-odd neutral monomial, so:
- on any vacuum with S45 = 0 (the stable side of the wall, S54 on), μ = 0 to all orders in perturbation theory;
- μ ∝ ⟨S45⟩ wherever it arises in the superpotential.

**L2. On the family {S45, S54 on; every other singlet off}, F_X = 0 identically for every other field X,** to
all perturbative orders: no neutral monomial is linear in a single field outside the family.

**L3. On that family the superpotential depends only on uᵢ = S45·S54ⁱ** (i = 1..5, since S54 has 5 states).
The degree-2 term would be a mass term, which is absent because S45 and S54 are massless zero modes. So the
family is F-flat through cubic order, and the first possible obstruction is quartic:
W₄ = S45² Q(S54, S54), with Q a symmetric form on the 5 states of S54. (Consistent with the geometry: the
quadratic obstruction would land in Ext²(Lₐ, Lₐ) = H²(X, O_X) = 0 on a Calabi–Yau.)

**L4. g-invariance splits Q into two blocks: a top block of size 2** (the S54 states that dress Q₄u₄H_u)
**and a μ block of size 3** (the states that pair with S45 to give μ). This holds in both lifts, g1 and g2.

**L5. The D-terms allow S45 and S54 together everywhere on the wall-crossing curve,** not only at the
zero-FI point: |S54|² = |S45|² − |S24|² + k·slope(L4), with |S24| = |S52| and S51 = S43 = S53 = 0.
At t₀ this reduces to the zero-FI branch already recorded.

## The criterion this leaves [O]

At quartic order the both-on family is F-flat exactly when S54 ∈ ker Q (with S45 ≠ 0). So:
- **ker Q_μ ≠ 0:** a flat vacuum carries μ ∝ ⟨S45⟩⟨S54_μ⟩/M, a Kim–Nilles-type μ whose size is set by the
  flat-direction VEVs.
- **Q_μ nondegenerate:** flatness forces S54_μ = 0, and μ vanishes in the superpotential on every flat vacuum
  near the origin. It must then come from supersymmetry breaking (a Kähler-potential, Giudice–Masiero-type
  term) or from worldsheet instantons, which can relax the U(1) selection rules through axion shifts.
- **Q nondegenerate on both blocks:** near the origin the both-on family is lifted entirely; the vacuum is
  on one side of the wall, with μ = 0 in W to all perturbative orders (L1).

μ = 0 exactly is not an acceptable endpoint. With μ = 0 the chargino mass matrix has
m₁m₂ = m_W² sin 2β ≤ m_W², so the lighter chargino would be ≤ 80.4 GeV, below the LEP limit. The Z2's role
is therefore to keep μ far below the string scale, not to set it to zero. Which of the three cases holds
is decided by the rank of Q.

## How to compute Q

Q is a Massey (A∞) triple product on Ext*(L₄ ⊕ L₅, L₄ ⊕ L₅):
Q(s, s′) = ⟨S45^∨, m₃(s, S45, s′)⟩ (symmetrized), landing in Ext²(L₄, L₅) ≅ Ext¹(L₅, L₄)^* by Serre duality
(K_X trivial). m₂ vanishes on these classes (L3), so m₃ is well defined. The route: Koszul/Čech
representatives on the CICY, as used for holomorphic Yukawa couplings in arXiv:1607.03461, carried one
order further by homotopy transfer. The output needed is two ranks: rank Q_top (of 2) and rank Q_μ (of 3).

Not computed here: the spectrum on the both-on family (S45 on may lift or mix states), the top-Yukawa value,
and matter parity.
