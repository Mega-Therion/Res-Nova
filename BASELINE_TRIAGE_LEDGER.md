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
   - Until then his original stands (RULINGS.md R8; E-16 is the template).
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

| Muse, First Rung finite core: `FirstRungFinite.lean`, `FirstRungTension.lean` (2026-12-02) | **Absorb** (Lean, adjacent) | Same definitions; compiled clean in Res-Nova's env (sha256 matched the Hood copy). Pigeonhole no-injective-resolution, min/max gate tables, capacity split, τ at 0, ½, 1. Adds the bottom rung of the ITT ladder. | `05_lean_formalization/` (132 targets), adjacent |
| Review companions `FirstRungTensionMax.lean`, `FirstRungGateChoice.lean` (2026-12-02) | **Absorb** (Lean, adjacent) | τ ≤ 1, τ = 1 iff p = ½, τ ≥ 0 (the stated maximum, now proved). A lawful weak (Bochvar) conjunction that is not min. | `05_lean_formalization/` |
| First Rung "first equation" E ≥ k_B T ln2 τ(p) (2026-12-02) | **Park** | Direction is wrong under the document's own definition of held (a definite value): resolution raises entropy, so it can release ≤ k_B T ln2 τ(p), and re-holding costs ≥ k_B T ln2 τ(p). With that fix it fits the paper's rest-energy-from-bits section. T is unspecified (Unruh is the natural choice) [O]. | here; review on The Block (Claude Code CLI, 2026-12-02) |
| First Rung claim "min/max are the right operations" (2026-12-02) | **Archive** the necessity claim; min/max kept as an adopted choice [A] | The Lean confirms the definition, not necessity; `FirstRungGateChoice.lean` gives a lawful non-min conjunction. | here |
| agy, Inward Bridge Angles 4–8 and follow-ups: `GKSLMinimaxBridge`, `LensingMetricGeometry`, `ExpanderQuantumChannel`, `OrbifoldUCPBridge`, `MestreNagaoConcentration`, `ExpanderTomographyBridge`, `SymplecticSpinGlassBridge`, `CategoryChaosCopulaBridge`, and the matrix extension of `FataMorganaKTRisk` (2026-12-02, PR #293) | **Park** (Lean, adjacent) | Built clean at `960d9437` (0 `sorry`, standard axioms) and in the merged gate. They formalize known theorems on each side of a pairing of fields; no new cross-domain theorem, and no rung of the ladder uses them. | `ADJACENT_MODULES.txt`; gate targets |
| `03_observer_jwst/pom1v2_radial_slope_diagnostic.py` (2026-12-02, PR #293) | **Park** (post-hoc) | Its numbers reproduce. The slope is fitted after the 2026-11-26 blind run failed as pre-registered on the early types. The early/late split is Brouwer et al. 2021's ≥6σ KiDS-1000 result, and hot early-type halos predict the same outward-growing excess. Decide with the lensing triage. | `CURRENT_STATE` 2026-12-03 |

*Source of the first five rows:* a ranking of the corpus's strongest proofs by agy (Antigravity), 2026-12-02, checked against the files before any verdict.
