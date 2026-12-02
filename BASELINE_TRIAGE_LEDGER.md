# Baseline triage ledger

**Baseline:** `manuscripts/2026-12-02-itt-evidence/itt_evidence_manuscript.{tex,pdf}`, built forward from the work of 2026-11-30 to 2026-12-02.

**Method (R.W. Yett, 2026-12-02):**
- Walk backwards through the corpus, newest version of each thread first.
- Decide for every earlier piece whether it joins the baseline or stays out.

**The test.** An item is absorbed only if it passes all of these:
1. **Same definitions.** It uses the baseline's definitions: μ_std, the measured a₀, the galaxy/high-acceleration split, and the two inputs.
2. **Same evidence bar.** It meets the bar used for the new work: a Lean theorem with no `sorry` on standard axioms, or a reproducible computation or data test that passes. Old material gets no grandfather clause.
3. **Something new.** It adds something the paper does not already have.
4. **His original wins.** When the item is a correction, find what R.W. Yett originally said.
   - If an agent's correction overrode him, the correction needs his ratification.
   - Until then his original stands (RULINGS.md R8, proposed; E-16 is the template).
   - The "fixed" version is not assumed right because it came later.

**Bins:**
- **Absorb:** goes into the paper.
- **Park:** compatible, but not yet at the evidence bar, or waiting on its thread. It goes on the paper's "what comes next" list or stays here.
- **Archive:** incompatible with the baseline. Archived, never deleted. Its record stays in git and in its own file, so it cannot creep back in unnoticed.

| Item (first dated) | Verdict | Reason | Where it went |
|---|---|---|---|
| `05_lean_formalization/AeSTTotalScalarCorrespondence.lean` (2026-10-14) | **Absorb** | Same μ_std and AeST seat; Lean-clean (0 `sorry`, in the gate). Adds that a finite λ_s < (27+12√6)/5 ≈ 11.28 leaves the galaxy law exact. That squares with the 12-01 SPARC result: the data fix the total law, not λ_s. | Paper §II A, overview table |
| `05_lean_formalization/PostulateRAnalyticNoGo.lean` (2026-11-19) | **Absorb** | Lean-clean. The auxiliary field s with V(s) = ½(artanh s − s) is the baseline's chirality m = tanh ψ, and its stationarity condition is exactly the celerity x = sinh ψ. The one-postulate result thus becomes the equilibrium of one field with V = ½(ψ − tanh ψ). The analytic one-field no-go shows the extra field is needed. | Paper §II B, Eq. (3), abstract, overview table, "what comes next" item 4 |
| `05_lean_formalization/MuTermDiscreteSymmetry.lean` (2026-12-01) | Already in | Part of the baseline window. | Paper §VII E |
| `05_lean_formalization/Hamilgrangian.lean` (2026-08-28) | **Archive** | Built on the retired dual-channel potential. The μ_std rapidity form of the same idea is already in the baseline (`MuStdUniqueness.lean` and the 2026-12-01 Hamilgrangian scope note). | stays in the repository, not in the paper |
| `05_lean_formalization/SingleMetricSlipCancellation.lean` (2026-11-20) | **Park** | Lean-clean. Its linear-order Ψ = Φ for live AeST is compatible and bears on lensing, which the baseline does not yet cover. Decide with the lensing thread. It also carries a closed standalone-scalar part and a tidal-QUMOND part from the exploratory screen. | here, until the lensing thread |

*Source of the first five rows:* a ranking of the corpus's strongest proofs by agy (Antigravity), 2026-12-02, checked against the files before any verdict.
