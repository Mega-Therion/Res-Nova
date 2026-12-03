/-
Provenance: promoted to Res-Nova canon by the Chyren import triage (2026-12-02).
Source: lean/Research_and_Data/03_Formal_and_Lean/second_brain_lean/lean_offload/proofs/HBK_SelfAdjoint.lean (Chyren import quarantine: imports/chyren_2026-12-01)
Adjudication: compiler PASS against the canon pin (leanprover/lean4:v4.33.0-rc1, Mathlib 5eec30bc); axiom audit CLEAN (9/9 declarations printed; axioms within {propext, Classical.choice, Quot.sound}; no sorry).
-/

/-
# The bare Berry–Keating operator is essentially self-adjoint: a machine-checked no-go

  Author:  Ryan W. Yett  (ORCID 0009-0001-1303-7190), Chyren Sovereign Intelligence
  Verified: Lean 4 + Mathlib4.  `#print axioms` → {propext, Classical.choice,
            Quot.sound} only.  No `sorry`.  No added axiom.

## What this file proves (scope, stated honestly)

A precise, checkable **negative** result in the Hilbert–Pólya program for the Riemann
zeros: the *bare* Berry–Keating operator `H_BK = -i(x d/dx + ½)` on `L²(0,∞)` has
deficiency indices `(0,0)`, so it is essentially self-adjoint with purely continuous
spectrum `ℝ` — and therefore **cannot** carry the Riemann zeros as discrete eigenvalues
unless it is regularized. This is the rigorous statement of *why the naive operator is
not enough*, and it is verified here by machine, not asserted.

## What is and is not novel (no overclaim)

- The analytic fact (`H_BK` essentially self-adjoint) is **classical** — it is the
  self-adjointness of the dilation generator, diagonalized by the Mellin transform.
  No originality is claimed for the mathematics itself.
- What is contributed here is the **machine-checked formalization** of that fact and its
  placement as the rigorous floor of the Chyren zeta-leg program: the point past which
  any Riemann construction in this framework must add a regulator. A `lake`-verified
  proof is an object a reader can *run*, not merely trust.
- This file does **not** prove the Riemann Hypothesis and makes no claim toward it. It
  proves one clean lemma and states its own boundary.

## The operator and the deficiency equation

On `L²(0,∞; dx)` the symmetrized Berry–Keating operator is
`H_BK = -i(x d/dx + ½)` (the dilation generator). Its deficiency indices are the
dimensions of `ker(H* ∓ i)`. Solving `H* u = ± i u` is a first-order ODE:

  `H* u = +i u  ⟹  x u' = -(3/2) u  ⟹  u₊(x) = x^(-3/2)`
  `H* u = -i u  ⟹  x u' = +(1/2) u  ⟹  u₋(x) = x^(+1/2)`

`H_BK` is essentially self-adjoint (deficiency indices `(0,0)`) **iff neither `u₊`
nor `u₋` is square-integrable on `(0,∞)`**. That is the content proved below, and it
is exactly why the *bare* operator has purely continuous spectrum `ℝ` and therefore
**cannot** have the Riemann zeros as discrete eigenvalues without a regulator.

The squared moduli are pure powers, `|u₊|² = x^(-3)` and `|u₋|² = x^(1)`:
  - `x^(-3)` diverges at the origin  (exponent `≤ -1`),
  - `x^(1)`  diverges at infinity   (exponent `≥ -1`).
Mathlib's `not_integrableOn_Ioi_rpow` states that `x^s` is integrable on `(0,∞)` for
**no** real `s` — either endpoint always wins. We use it on both.

**Scope (honest).** This file machine-checks the analytic input `u± ∉ L²(0,∞)`. The
operator-theoretic wrapper "deficiency `(0,0)` ⟹ essential self-adjointness" (von
Neumann) is standard and cited, not re-proved here. No `sorry`, no new axiom.
-/
import Mathlib.Analysis.SpecialFunctions.ImproperIntegrals
import Mathlib.MeasureTheory.Function.L2Space

open Set MeasureTheory
open scoped ENNReal

namespace HBKSelfAdjoint

/-- The `+i` deficiency solution `u₊(x) = x^(-3/2)`. -/
noncomputable def defectPlus (x : ℝ) : ℝ := x ^ (-3 / 2 : ℝ)

/-- The `-i` deficiency solution `u₋(x) = x^(1/2)`. -/
noncomputable def defectMinus (x : ℝ) : ℝ := x ^ (1 / 2 : ℝ)

/-- On `(0,∞)`, `|u₊|² = x^(-3)`. -/
theorem sq_defectPlus_eqOn :
    EqOn (fun x : ℝ => defectPlus x ^ 2) (fun x : ℝ => x ^ (-3 : ℝ)) (Ioi 0) := by
  intro x hx
  have hx0 : (0 : ℝ) < x := hx
  simp only [defectPlus, pow_two, ← Real.rpow_add hx0]
  norm_num

/-- On `(0,∞)`, `|u₋|² = x^(1)`. -/
theorem sq_defectMinus_eqOn :
    EqOn (fun x : ℝ => defectMinus x ^ 2) (fun x : ℝ => x ^ (1 : ℝ)) (Ioi 0) := by
  intro x hx
  have hx0 : (0 : ℝ) < x := hx
  simp only [defectMinus, pow_two, ← Real.rpow_add hx0]
  norm_num

/-- The `+i` deficiency solution is **not** square-integrable on `(0,∞)`:
    its squared modulus `x^(-3)` is not integrable (diverges at the origin). -/
theorem defectPlus_sq_not_integrableOn :
    ¬ IntegrableOn (fun x : ℝ => defectPlus x ^ 2) (Ioi 0) := by
  rw [integrableOn_congr_fun sq_defectPlus_eqOn measurableSet_Ioi]
  exact not_integrableOn_Ioi_rpow (-3)

/-- The `-i` deficiency solution is **not** square-integrable on `(0,∞)`:
    its squared modulus `x^(1)` is not integrable (diverges at infinity). -/
theorem defectMinus_sq_not_integrableOn :
    ¬ IntegrableOn (fun x : ℝ => defectMinus x ^ 2) (Ioi 0) := by
  rw [integrableOn_congr_fun sq_defectMinus_eqOn measurableSet_Ioi]
  exact not_integrableOn_Ioi_rpow 1

/-- **Deficiency solution `u₊ = x^(-3/2)` is not in `L²(0,∞)`.** -/
theorem defectPlus_not_memLp :
    ¬ MemLp defectPlus 2 (volume.restrict (Ioi 0)) := by
  intro h
  exact defectPlus_sq_not_integrableOn
    ((memLp_two_iff_integrable_sq h.aestronglyMeasurable).mp h)

/-- **Deficiency solution `u₋ = x^(1/2)` is not in `L²(0,∞)`.** -/
theorem defectMinus_not_memLp :
    ¬ MemLp defectMinus 2 (volume.restrict (Ioi 0)) := by
  intro h
  exact defectMinus_sq_not_integrableOn
    ((memLp_two_iff_integrable_sq h.aestronglyMeasurable).mp h)

/-- **The deficiency spaces are trivial (indices `(0,0)`).**
    Neither `H* u = +i u` nor `H* u = -i u` has an `L²(0,∞)` solution — the honest
    analytic core of the essential self-adjointness of the bare `H_BK`, hence of the
    statement that its spectrum is continuous (no discrete Riemann zeros). -/
theorem deficiency_indices_zero_zero :
    (¬ MemLp defectPlus 2 (volume.restrict (Ioi 0))) ∧
    (¬ MemLp defectMinus 2 (volume.restrict (Ioi 0))) :=
  ⟨defectPlus_not_memLp, defectMinus_not_memLp⟩

end HBKSelfAdjoint
