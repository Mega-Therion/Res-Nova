# Bundle I quartic Q — computational status (2026-12-04, devin-cli)

Goal (from RESULTS_BUNDLE1_VACUUM.md §"How to compute Q"): ranks of the top
(2) and mu (3) blocks of Q(s,s′) = ⟨S45^∨, m₃(s, S45, s′)⟩ on the five S54
states, via Koszul/Čech representatives + homotopy transfer.

## Verified results [D]

`bundle1_quartic_Q.py` + `BUNDLE1_QUARTIC_Q.json` (commit 0ad7f95a):

- Koszul-dga on the ambient P¹×P¹×P¹×P¹×P⁴ over F₆₅₅₂₁; sector-filtered
  subcomplexes reproduce the vacuum block structure **exactly**, independently
  of the charge-combinatorics argument:
  - g1: S45 phase 0 → dim 1; S54 phase 2 (mu) → 3; phase 0 (top) → 2
  - g2: S45 phase 2 → dim 1; S54 phase 0 (mu) → 3; phase 2 (top) → 2
  (Full unfiltered H¹ dims are 3 and 11 — extra classes are non-singlet
  Gamma sectors, consistent with the singlet spectrum.)

`cech_factor.py`: per-factor Čech complexes for H*(Pⁿ,O(m)) on the standard
affine cover — **validated**: H*(P¹,O(m)) reproduces Bottstein for all
tested m (cohomology concentrated correctly, dims exact). This is the
correct non-minimal building block; the Cech differential preserves the
exponent vector u so each complex splits into tiny u-graded pieces.

## Why the naive Q came out identically zero — and why that is NOT the answer [O]

The E1-page complex (ambient cohomology per Koszul column) is too small to
support the Massey product:

- The O_X complex has terms only at n=0 and n=3; there are **no degree-1 or
  degree-2 cochains at all**.
- Every s⌣S45 and S45⌣s′ product therefore has empty target: it is zero as
  a *cochain*, so the null-homotopies u,v are forced to 0 and
  m₃ = s⌣v − u⌣s′ = 0 identically. All 25 entries of Q vanish for both
  lifts and both random members — a structural artifact, not a geometric
  statement.
- The E1 page computes H*(X,F) correctly (E1=E∞ degeneration) and gives the
  correct cup-product *algebra*, but it is a minimal model: the contractible
  directions carrying the cochain-level homotopies are exactly what
  collapsing each column to its cohomology destroys. Cup products (m₂)
  survive; m₃ does not. Adding contractible pairs to the E1 dga cannot help
  — quasi-isomorphic dgas share Massey products, and the E1 dga is not
  quasi-isomorphic to the true RHom dga (its products that should be
  nonzero coboundaries are literally zero cochains).

## The real obstruction: size of the non-minimal model [O]

The correct model is the uncollapsed bicomplex Tot(Koszul ⊗ Čech): terms
(S, I⃗, u) with I⃗ a tuple of per-factor chart subsets and u ∈ Z¹³ exponent
vector. `bundle1_cech.py` implements the term generator + degree counter.
**Measured** term counts for the O_X complex at total degrees 1–3 (no
symmetry reduction):

- box B=2: degree1 = 23,164,390; degree2 = 47,410,170; degree3 = 63,319,530
- box B=3: degree1 = 589,924,570; degree2 = 1,027,197,870; degree3 = 1,219,873,400

The symmetry group is small here (1 Gamma Z2 generator × 4 g-phases ≈ 8
sectors), so sector filtering alone leaves ~3–8 M terms/degree at B=2 —
still too large for dense linear algebra. The tensor-product-of-factors
structure means it cannot be reduced by Künneth (products need the full
cochain complex, not just cohomology).

Useful measured facts for the next attempt:

- Each equation p_j has only **5–15 monomials** (not hundreds), so the
  Koszul differential branches by ~5–15 per removed index — a *local*
  (reachable-subcomplex) solver is plausible where the global one is not.
- The Čech differential preserves u and never violates chart constraints
  (inserting a chart only relaxes the u_j≥0 condition); the Koszul
  differential shifts u by p_j-monomial exponents. Both preserve the
  (Gamma char, g-phase) sector because the member is chosen covariant.
- Correctness requires a box B large enough that H*(O_X) = {0:1, 3:1}
  stabilizes; B=2 is likely too small, B=3 already ~10⁹ terms — so a global
  solve is out; a **lazy solver building only the past/future cone of each
  product's support** is the viable route.

What a working implementation needs (any one suffices):

1. **Sector + degree restriction up front.** The complex splits by
   (Gamma char, g-phase); restricting to the needed sectors cuts by ~|G|
   (~10–30×). Combined with a tight exponent box (B≈2–3 around the class
   supports) this may bring the relevant degrees to ~10⁶–10⁷ — still needs
   sparse linear algebra over F_p (block Wiedemann), not dense solves.
2. **A CAS with dg-algebra support** — Macaulay2's DGAlgebras package
   computes Massey products of Ext algebras directly; not installed here.
3. **A bespoke lazy solver**: build only the "reachable" subcomplex from
   each product's support (the null-homotopies live near the coboundaries
   they kill), solve du=w locally, iterate. Branching factor ~18/step makes
   neighborhoods large but possibly tractable.

## Files

- `bundle1_quartic_Q.py`, `BUNDLE1_QUARTIC_Q.json` — E1-page dga + trivial-Q
  artifact (retained: sector-dim verification is a real independent check).
- `cech_factor.py` — validated per-factor Čech complexes (P¹ exact vs
  Bottstein; P⁴ sizes measured ~10³–10⁴/degree at B=3).
- This file — full obstruction analysis.

## Bottom line for the rung

rank Q_μ and rank Q_top remain **[O] open**. What is now settled: the
3+2 block decomposition is independently confirmed at the cohomology level,
and the precise mathematical+computational obstruction to Q is characterized.
The next rung is an implementation task (non-minimal dga model + sparse
linear algebra), not a conceptual one.
