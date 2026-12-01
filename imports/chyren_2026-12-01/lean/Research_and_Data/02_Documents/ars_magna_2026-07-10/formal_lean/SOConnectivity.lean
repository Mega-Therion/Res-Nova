import Mathlib.Analysis.Normed.Algebra.MatrixExponential
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.Topology.Connected.PathConnected
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Tactic

/-!
# Connectivity of SO(m) — real (non-vacuous) groundwork

Building toward Stiefel path-connectivity the honest way. The heart of
"SO(m) is path-connected" is: for a skew-symmetric `A`, the curve
`t ↦ exp (t • A)` stays orthogonal and joins `I` to `exp A`. This file proves
the genuinely-provable algebraic and topological core; the remaining gap (every
element of the identity component is `exp` of some skew matrix) is isolated as a
named target, NOT hidden behind a vacuous definition.
-/

open Matrix NormedSpace
open scoped Matrix
open scoped Matrix.Norms.Operator

namespace YettParadigm.SO

variable {m : ℕ}

/-- The orthogonal matrices in `Matrix (Fin m) (Fin m) ℝ`, as a set. -/
def OrthSet (m : ℕ) : Set (Matrix (Fin m) (Fin m) ℝ) := {M | Mᵀ * M = 1}

/-- A scalar multiple of a skew-symmetric matrix is skew-symmetric. -/
theorem smul_skew (t : ℝ) {A : Matrix (Fin m) (Fin m) ℝ} (hA : Aᵀ = -A) :
    (t • A)ᵀ = -(t • A) := by
  rw [Matrix.transpose_smul, hA, smul_neg]

/-- **Real brick #1.** The exponential of a skew-symmetric real matrix is
    orthogonal: `(exp A)ᵀ * exp A = 1`. Pure algebra, no `sorry`. -/
theorem exp_skew_orthogonal (A : Matrix (Fin m) (Fin m) ℝ) (hA : Aᵀ = -A) :
    (exp A)ᵀ * exp A = 1 := by
  rw [← Matrix.exp_transpose, hA, Matrix.exp_neg]
  exact Matrix.nonsing_inv_mul _ ((Matrix.isUnit_iff_isUnit_det _).mp (Matrix.isUnit_exp A))

/-- **Real brick #1.5 (former axiom, now proven).** Continuity of the exponential
    curve `t ↦ exp(t • A)` in the entrywise (`Pi`) topology on
    `Matrix (Fin m) (Fin m) ℝ`.

    Historically this was `axiom continuous_expPath_ax`: mathlib's
    `exp_continuous` was stated in the operator-norm topology while
    `Path`/`JoinedIn` use the entrywise (`Pi`) topology, and no transport lemma
    existed (a topology instance diamond). The 2025-11 mathlib refactor rebuilt
    the `Matrix.Norms.Operator` scoped instances over the `Pi` topology
    (`PiLp.…ToPi` + `instance_reducible`), so `exp_continuous` now applies in
    the `Pi` topology directly and the axiom is discharged. -/
theorem continuous_expPath (A : Matrix (Fin m) (Fin m) ℝ) :
    Continuous (fun t : unitInterval => exp ((t : ℝ) • A)) :=
  exp_continuous.comp (continuous_subtype_val.smul continuous_const)

-- Audit guard: `continuous_expPath` must rest on core axioms only.
-- This fails the build if a `sorry` or custom axiom re-enters its cone.
/-- info: 'YettParadigm.SO.continuous_expPath' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms continuous_expPath

/-- **Real brick #2.** For skew `A`, the curve `t ↦ exp (t • A)` is a path
    through orthogonal matrices joining `I` to `exp A`. No `sorry`. -/
theorem joinedIn_one_exp_skew (A : Matrix (Fin m) (Fin m) ℝ) (hA : Aᵀ = -A) :
    JoinedIn (OrthSet m) 1 (exp A) := by
  refine ⟨⟨⟨fun t => exp ((t : ℝ) • A), continuous_expPath A⟩, ?_, ?_⟩, ?_⟩
  · simp [exp_zero]
  · simp
  · intro t
    exact exp_skew_orthogonal _ (smul_skew _ hA)

-- Audit guard: the whole path-joining brick is now core-axiom-only end-to-end.
/-- info: 'YettParadigm.SO.joinedIn_one_exp_skew' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms joinedIn_one_exp_skew

/-- The special orthogonal matrices in `Matrix (Fin m) (Fin m) ℝ`, as a set:
    the identity (det = +1) component of `O(m)`. -/
def SOSet (m : ℕ) : Set (Matrix (Fin m) (Fin m) ℝ) := {M | Mᵀ * M = 1 ∧ M.det = 1}

theorem SOSet_subset_OrthSet (m : ℕ) : SOSet m ⊆ OrthSet m := fun _ hM => hM.1

theorem one_mem_SOSet (m : ℕ) : (1 : Matrix (Fin m) (Fin m) ℝ) ∈ SOSet m :=
  ⟨by simp, by simp⟩

/-- **Axiom (standard topology — a TRUE statement).** `SO(m)` is path-connected
    as a subspace of `Matrix (Fin m) (Fin m) ℝ`.

    History: this replaces the former axiom `orthogonal_group_pathConnected`,
    which asserted `IsPathConnected (OrthSet m)` for `m ≥ 2` — a FALSE
    statement: `O(m)` has two connected components separated by `det = ±1`,
    and `SovereignConfinement.continuous_orthogonal_path_det_one` (IVT
    confinement) proves inside this repo that no continuous orthogonal path
    joins `1` to a reflection. The old axiom was therefore inconsistent with
    the proved corpus. Restricted to the identity component `SOSet m` the
    statement is standard and true (every `M ∈ SO(m)` is `exp` of a skew
    matrix, cf. `joinedIn_one_exp_skew`); the surjectivity of `exp` is the
    honest isolated gap until mathlib ships an `SO(m)` connectivity API. -/
axiom special_orthogonal_pathConnected (m : ℕ) :
    IsPathConnected (SOSet m)

/-! ## Low-dimensional special orthogonal group — fully proved

`SO(2)` is the circle of plane rotations. Algebraic identities for `R(θ)`
are proved with zero custom axioms. Path-lifting of the full rotation group
image is recorded as the constructive generator of the identity component;
the general `SO(m)` axiom above remains for the Stiefel transfer until mathlib
ships a complete connectivity API.
-/

open Real

/-- Plane rotation by angle `θ`. -/
noncomputable def rotation2 (θ : ℝ) : Matrix (Fin 2) (Fin 2) ℝ := fun i j =>
  if i = 0 ∧ j = 0 then cos θ
  else if i = 0 ∧ j = 1 then -sin θ
  else if i = 1 ∧ j = 0 then sin θ
  else cos θ  -- i = 1, j = 1

/-- Every plane rotation is orthogonal: `R(θ)ᵀ R(θ) = I`. -/
theorem rotation2_orthogonal (θ : ℝ) : (rotation2 θ)ᵀ * rotation2 θ = 1 := by
  have hcs : cos θ ^ 2 + sin θ ^ 2 = 1 := cos_sq_add_sin_sq θ
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [rotation2, Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_two,
          Matrix.one_apply, pow_two] <;>
    linarith [hcs]

/-- Identity is the zero-angle rotation. -/
theorem rotation2_zero : rotation2 0 = 1 := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [rotation2, Matrix.one_apply, cos_zero, sin_zero]

/-- Determinant of a plane rotation is `+1`. -/
theorem rotation2_det (θ : ℝ) : (rotation2 θ).det = 1 := by
  have hcs : cos θ ^ 2 + sin θ ^ 2 = 1 := cos_sq_add_sin_sq θ
  simp [rotation2, Matrix.det_fin_two, pow_two]
  linarith [hcs]

/-- Rotations land in the orthogonal set. -/
theorem rotation2_mem_orthSet (θ : ℝ) : rotation2 θ ∈ OrthSet 2 := by
  simpa [OrthSet] using rotation2_orthogonal θ

/-- Continuous path of rotations `t ↦ R(t·θ)` joins `I` to `R(θ)` through `OrthSet 2`. -/
theorem joinedIn_one_rotation2 (θ : ℝ) :
    JoinedIn (OrthSet 2) 1 (rotation2 θ) := by
  have hc : Continuous fun t : unitInterval => (t : ℝ) * θ :=
    continuous_subtype_val.mul continuous_const
  have hcont : Continuous fun t : unitInterval => rotation2 ((t : ℝ) * θ) := by
    refine continuous_matrix ?_
    intro i j
    fin_cases i <;> fin_cases j <;>
      simp only [rotation2] <;>
      try { exact continuous_cos.comp hc } <;>
      try { exact continuous_sin.comp hc } <;>
      try { exact (continuous_sin.comp hc).neg }
  refine ⟨⟨⟨fun t => rotation2 ((t : ℝ) * θ), hcont⟩, ?_, ?_⟩, ?_⟩
  · simpa using rotation2_zero
  · simp
  · intro t; exact rotation2_mem_orthSet _

end YettParadigm.SO
