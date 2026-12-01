# Pre-registration addendum: the geometric μ-symmetry screen at orders 3, 8, 12 and 24, and non-R symmetries (2026-12-01)

Written and committed **before** the run. This extends `PREREG_Z4R.md` (commit d83bcbf3), whose screen found 0 of 84 (`RESULTS_Z4R.md`). Inputs are unchanged: `sms202.m`, and the 84 in-class survivors in `AGLP_SELECTION.json`.

## Question
Does any survivor admit a diagonal geometric symmetry g of order dividing 24 with all four of these properties?
- It forbids every H_u bilinear (P-b).
- It keeps the top Yukawa (P-d).
- It is anomaly-universal (P-c).
- It acts on a smooth special member, on which Γ acts freely and the spectrum is exactly the MSSM (P-e, jump-free).

**Why these orders.** Lee et al.'s remaining anomaly-free groups need λ_W of the following orders:

| Group | Order of λ_W |
|---|---|
| Z6^R | 3 |
| Z8^R | 4 |
| Z12^R | 6 |
| Z24^R | 12 |

The Z4^R screen covered order 2 with phases in μ4.

**Why non-R symmetries (λ_Ω = 1) are now included.** The Lean no-go `ordinary_never_anomaly_free` assumes SU(5)-universal charges. The Wilson line splits Q from u^c inside each 10, so that assumption fails here. A non-R pass is reported separately.

## Candidate class (fixed now)
As in `PREREG_Z4R.md`, with these changes:
- coordinate phases lie in μ24;
- any λ_Ω is allowed;
- the identity is excluded.

**Out of class, and the next step:**
- swap-type and other non-diagonal elements, including the composites on 6770;
- factor permutations, which are already closed for all 88;
- the 4 models on 7487. Their Γ is the full Pauli pair on all five P¹s, and a factor-preserving symmetry of X/Γ lies in the normalizer of Γ.

## Reduction (stated before the run)
1. **Decomposition.** Write g = g₂g₃, where g₂ is the 2-part and g₃ the 3-part. Both are powers of g.
2. **Families intersect.** The g-covariant family is F_g = F_{g₂} ∩ F_{g₃}.
3. **Certification passes to the parts.** Smooth with Γ free is an open condition on a family. So if F_g has a good member, the generic members of F_{g₂} and F_{g₃} are good too: g certifiable ⇒ g₂ and g₃ certifiable.

**Selection rules are not factored.** Physics is always evaluated on g itself, never factor-wise. A product can forbid μ where neither factor does: for example g₂ forbids H_d while g₃ forbids an L.

**Stages**
- **Stage 1.** Exhaustively certify:
  - every valid non-identity μ3 element;
  - every valid μ4 element, R and non-R.

  This includes the μ4 R set on 6732. The Z4^R run certified only that quotient's physics-passing subset, and Z8^R needs the full set.
- **Stage 2** (only if a non-identity μ3 element certifies on a pair). Form the products g₂g₃ with g₂ in μ4. The phase exponent is 3a + 4b mod 12. Certify F_g directly, and evaluate the physics on g.
- **Stage 3** (only if a certified μ4 element of order 4 exists). Take its square roots, the μ8 lifts. An element of order 8 needs g² of order 4 to certify. Certify the lifts directly.

**What each group requires**
- **Z6^R, Z12^R and Z24^R** each need λ_Ω(g₃) of order 3. If no non-identity μ3 R-element certifies on a pair, all three are closed there.
- **Z8^R** needs λ_Ω = ±i. It is closed on a pair if Stage 1 certifies no μ4 element with λ_Ω = ±i and Stage 3 is empty.

## Pass conditions (all required)
P-b, P-c, P-d and P-e, plus jump-free, exactly as in `PREREG_Z4R.md`, evaluated in μ_N for the element's own N. In place of P-a, the orders of g and of λ_Ω are reported. "R" means λ_Ω ≠ 1.

## Validation gates (must pass before any result counts)
- **G1. N = 4 regression.** The generalized engine must reproduce the committed `Z4R_SCREEN.json` exactly:
  - on all 10 pairs, n_valid and n_R;
  - on 6770, 6777 and 6890, the certified-R lists;
  - on 6732, where the committed run certified only its need set, n_need, with 0 of that need set certified.
- **G2. V3 at N = 3.** χ_g(O_X) = 1 − λ_Ω⁻¹ symbolically on all 10 pairs.
- **G3. Internal anomaly check.** P-c holds on 100% of certified jump-free candidate–model pairs. A geometric symmetry must be anomaly-universal, so any failure means an engine bug: stop and report no result.
- **G4. Rejection witnesses.** Numerical witnesses (a Γ-fixed point or a singular point of X) for sampled μ3 rejections on 6777/1 and 6890/1.

## Outcome semantics
- **Selects.** A strict, nonempty subset of the 84 passes. The selected models are named [D], and Postulate A gains a criterion.
- **All 84 pass.** The symmetry does not select.
- **None pass.** [X] within the diagonal class of order dividing 24. This closes Lee's list in this class. It is not a no-go for non-diagonal symmetries or for 7487.
