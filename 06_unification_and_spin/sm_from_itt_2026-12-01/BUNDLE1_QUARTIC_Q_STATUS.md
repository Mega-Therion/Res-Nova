# Bundle I quartic Q — computational status (2026-12-04, devin-cli)

Goal (from RESULTS_BUNDLE1_VACUUM.md §"How to compute Q"): ranks of the top
(2) and mu (3) blocks of Q(s,s′) = ⟨S45^∨, m₃(s, S45, s′)⟩ on the five S54
states, via Koszul/Čech representatives + homotopy transfer.

## What was built and verified [D]

`bundle1_quartic_Q.py` + `BUNDLE1_QUARTIC_Q.json`:

- Koszul complex per bundle kvec on the ambient P¹×P¹×P¹×P¹×P⁴, terms
  (S, monomial) with n = t−s, differential = multiplication by the
  g-symmetric random member equations (F₆₅₅₂₁ linear algebra).
- Sector-filtered subcomplexes reproduce the vacuum block structure
  **exactly**, independently of the charge-combinatorics argument:
  - g1: S45 phase 0 → dim 1; S54 phase 2 (mu) → 3; phase 0 (top) → 2
  - g2: S45 phase 2 → dim 1; S54 phase 0 (mu) → 3; phase 2 (top) → 2
  (Full unfiltered H¹ dims are 3 and 11 — the extra classes are non-singlet
  Gamma sectors, consistent with the singlet spectrum.)

## Why Q came out identically zero — and why that is NOT the answer [O]

The E1-page complex (ambient cohomology per Koszul column) is too small to
support the Massey product:

- The O_X complex has terms only at n=0 and n=3 (sizes {0:1, 3:1}); there
  are **no degree-1 or degree-2 cochains at all**.
- Every s⌣S45 and S45⌣s′ product therefore has empty target: it is zero as
  a *cochain*, so the null-homotopies u,v are forced to 0 and
  m₃ = s⌣v − u⌣s′ = 0 identically. All 25 entries of Q vanish for both
  lifts and both random members — a structural artifact, not a geometric
  statement.
- s-grading check: C54 degree-1 terms all sit at Koszul s=1, C45 degree-1
  terms at s∈{4,5}; products land at s=5–6 with degree n=2, but the O_X
  complex has no n=2 terms.

The E1 page computes H*(X, F) correctly (it is the E1=E∞ degeneration), but
it is a *minimal* model: the contractible directions that carry the
cochain-level homotopies are exactly what homotopy transfer needs and what
collapsing each column to its cohomology destroys. Cup products (m₂) survive
this collapse; m₃ does not.

## What the next rung actually requires

A non-minimal model of the same Ext algebra — per the vacuum doc's
prescription, Čech (or full Koszul bicomplex) representatives on the
ambient, kept *before* taking fiberwise cohomology:

1. Per-factor affine/Čech cochain complexes for O(mᵢ) on each P^{nᵢ}
   (finite after exponent truncation; Künneth gives the ambient complex).
2. Tensor with the Koszul resolution of O_X (dga: eⱼ ↦ pⱼ).
3. Take cohomology only at the end; compute m₂ and the m₃ Massey product
   with genuine null-homotopies, then restrict to g-eigenstates and read
   off rank Q_μ (expect block 3) and rank Q_top (expect block 2).

Estimated size: the per-factor Čech pieces are small (P¹: 2 charts;
P⁴: 5 charts) but the total complex is orders of magnitude larger than the
E1 page; needs careful truncation bounds and probably sparse linear algebra.

## Files

- `bundle1_quartic_Q.py` — E1-page dga + Massey attempt (kept: sector-dim
  verification is a real independent check of L4).
- `BUNDLE1_QUARTIC_Q.json` — the (trivial) Q matrices, retained as evidence
  of the artifact.
