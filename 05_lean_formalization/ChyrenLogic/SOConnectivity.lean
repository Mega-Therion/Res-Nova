/-
Provenance: promoted to Res-Nova canon by the Chyren import triage (2026-12-02).
Source: lean/Research_and_Data/03_Formal_and_Lean/formal/ChyrenLogic/SOConnectivity.lean (Chyren import quarantine: imports/chyren_2026-12-01)
Adjudication: compiler PASS against the canon pin (leanprover/lean4:v4.33.0-rc1, Mathlib 5eec30bc); axiom audit CLEAN (53/53 declarations printed; axioms within {propext, Classical.choice, Quot.sound}; no sorry).
-/

import Mathlib.Analysis.Normed.Algebra.MatrixExponential
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.Topology.Connected.PathConnected
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Inverse
import Mathlib.Topology.Instances.Matrix
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Data.Matrix.Block
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.Logic.Equiv.Fin.Basic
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

/-! **History note (axiom discharged 2026-07-18).** This position once carried
`axiom orthogonal_group_pathConnected` (a FALSE `O(m)` statement, corrected
2026-06 to the true `SO(m)` version `special_orthogonal_pathConnected`, still
as an axiom). The axiom is now a THEOREM, proved at the bottom of this file
by Rodrigues plane rotations + induction on dimension, with the determinant
tracked by the intermediate value theorem. Zero custom axioms remain here. -/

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

/-! ## Discharge of the SO(m) connectivity axiom (2026-07-18)

Proof architecture:

1. **Rodrigues rotations.** For an orthonormal pair `a, b` the generator
   `K = a bᵀ − b aᵀ` satisfies `Kᵀ = −K` and `K³ = −K`; the explicit curve
   `R(θ) = 1 + sin θ • K + (1 − cos θ) • K²` is orthogonal for every `θ`,
   equals `1` at `θ = 0`, and maps `cos θ • a + sin θ • b` to `a`.
2. **Column reduction.** For `M ∈ O(k+1)` the last column is a unit vector,
   decomposed as `cos θ • e_last + sin θ • b`; the rotation path carries `M`
   inside `O(k+1)` to a matrix whose last column and row are `e_last`, i.e.
   a block embedding of some `N' ∈ O(k)`.
3. **Determinant bookkeeping by IVT.** Along any path in `O(m)` the
   determinant (continuous, `{±1}`-valued) is constant, so the reduction
   preserves `det = 1` and the final path from `1` stays in `SO(m)`.
4. **Induction on dimension** glues the pieces.
-/

section RankOne

variable {n : ℕ}

/-- Product of two rank-one matrices: `(x yᵀ)(z wᵀ) = ⟨y, z⟩ · x wᵀ`. -/
theorem vecMulVec_mul_vecMulVec (x y z w : Fin n → ℝ) :
    vecMulVec x y * vecMulVec z w = (y ⬝ᵥ z) • vecMulVec x w := by
  ext i j
  simp only [Matrix.mul_apply, Matrix.vecMulVec_apply, Matrix.smul_apply, smul_eq_mul,
    dotProduct]
  rw [Finset.sum_mul]
  exact Finset.sum_congr rfl fun l _ => by ring

/-- Rank-one matrix acting on a vector: `(x yᵀ) v = ⟨y, v⟩ • x`. -/
theorem vecMulVec_mulVec (x y v : Fin n → ℝ) :
    vecMulVec x y *ᵥ v = (y ⬝ᵥ v) • x := by
  ext i
  simp only [Matrix.mulVec, Matrix.vecMulVec_apply, dotProduct, Pi.smul_apply, smul_eq_mul]
  rw [Finset.sum_mul]
  exact Finset.sum_congr rfl fun j _ => by ring

end RankOne

section Rodrigues

variable {n : ℕ}

/-- Infinitesimal generator of the rotation in the plane spanned by `a, b`. -/
noncomputable def rotGen (a b : Fin n → ℝ) : Matrix (Fin n) (Fin n) ℝ :=
  vecMulVec a b - vecMulVec b a

/-- Rodrigues rotation by angle `θ` in the plane spanned by `a, b`. -/
noncomputable def rotMat (a b : Fin n → ℝ) (θ : ℝ) : Matrix (Fin n) (Fin n) ℝ :=
  1 + Real.sin θ • rotGen a b + (1 - Real.cos θ) • (rotGen a b * rotGen a b)

theorem rotGen_transpose (a b : Fin n → ℝ) : (rotGen a b)ᵀ = -rotGen a b := by
  simp only [rotGen, Matrix.transpose_sub, Matrix.transpose_vecMulVec, neg_sub]

theorem rotGen_sq (a b : Fin n → ℝ)
    (haa : a ⬝ᵥ a = 1) (hbb : b ⬝ᵥ b = 1) (hab : a ⬝ᵥ b = 0) :
    rotGen a b * rotGen a b = -(vecMulVec a a + vecMulVec b b) := by
  have hba : b ⬝ᵥ a = 0 := by rw [dotProduct_comm]; exact hab
  simp only [rotGen]
  rw [sub_mul, mul_sub, mul_sub, vecMulVec_mul_vecMulVec, vecMulVec_mul_vecMulVec,
    vecMulVec_mul_vecMulVec, vecMulVec_mul_vecMulVec, hba, hbb, haa, hab, zero_smul, one_smul,
    one_smul, zero_smul]
  abel

theorem rotGen_mul_proj (a b : Fin n → ℝ)
    (haa : a ⬝ᵥ a = 1) (hbb : b ⬝ᵥ b = 1) (hab : a ⬝ᵥ b = 0) :
    rotGen a b * (vecMulVec a a + vecMulVec b b) = rotGen a b := by
  have hba : b ⬝ᵥ a = 0 := by rw [dotProduct_comm]; exact hab
  simp only [rotGen]
  rw [sub_mul, mul_add, mul_add, vecMulVec_mul_vecMulVec, vecMulVec_mul_vecMulVec,
    vecMulVec_mul_vecMulVec, vecMulVec_mul_vecMulVec, hba, hbb, haa, hab, zero_smul, one_smul,
    one_smul, zero_smul]
  abel

theorem proj_mul_rotGen (a b : Fin n → ℝ)
    (haa : a ⬝ᵥ a = 1) (hbb : b ⬝ᵥ b = 1) (hab : a ⬝ᵥ b = 0) :
    (vecMulVec a a + vecMulVec b b) * rotGen a b = rotGen a b := by
  have hba : b ⬝ᵥ a = 0 := by rw [dotProduct_comm]; exact hab
  simp only [rotGen]
  rw [add_mul, mul_sub, mul_sub, vecMulVec_mul_vecMulVec, vecMulVec_mul_vecMulVec,
    vecMulVec_mul_vecMulVec, vecMulVec_mul_vecMulVec, hba, hbb, haa, hab, zero_smul, one_smul,
    one_smul, zero_smul]
  abel

theorem rotGen_cube_left (a b : Fin n → ℝ)
    (haa : a ⬝ᵥ a = 1) (hbb : b ⬝ᵥ b = 1) (hab : a ⬝ᵥ b = 0) :
    rotGen a b * (rotGen a b * rotGen a b) = -rotGen a b := by
  rw [rotGen_sq a b haa hbb hab, mul_neg, rotGen_mul_proj a b haa hbb hab]

theorem rotGen_cube_right (a b : Fin n → ℝ)
    (haa : a ⬝ᵥ a = 1) (hbb : b ⬝ᵥ b = 1) (hab : a ⬝ᵥ b = 0) :
    rotGen a b * rotGen a b * rotGen a b = -rotGen a b := by
  rw [rotGen_sq a b haa hbb hab, neg_mul, proj_mul_rotGen a b haa hbb hab]

theorem rotGen_quart (a b : Fin n → ℝ)
    (haa : a ⬝ᵥ a = 1) (hbb : b ⬝ᵥ b = 1) (hab : a ⬝ᵥ b = 0) :
    rotGen a b * rotGen a b * (rotGen a b * rotGen a b) = -(rotGen a b * rotGen a b) := by
  rw [← mul_assoc, rotGen_cube_right a b haa hbb hab, neg_mul]

/-- **Rodrigues rotations are orthogonal.** Pure algebra from `Kᵀ = −K`,
`K³ = −K` and `sin² + cos² = 1`. -/
theorem rotMat_orth (a b : Fin n → ℝ) (θ : ℝ)
    (haa : a ⬝ᵥ a = 1) (hbb : b ⬝ᵥ b = 1) (hab : a ⬝ᵥ b = 0) :
    (rotMat a b θ)ᵀ * rotMat a b θ = 1 := by
  have h3l := rotGen_cube_left a b haa hbb hab
  have h3r := rotGen_cube_right a b haa hbb hab
  have h4 := rotGen_quart a b haa hbb hab
  have hT : (rotMat a b θ)ᵀ
      = 1 + (-Real.sin θ) • rotGen a b + (1 - Real.cos θ) • (rotGen a b * rotGen a b) := by
    simp only [rotMat, Matrix.transpose_add, Matrix.transpose_smul, Matrix.transpose_one,
      Matrix.transpose_mul, rotGen_transpose, neg_mul_neg, smul_neg, neg_smul]
  have hcoef : (1 - Real.cos θ) + (1 - Real.cos θ) - Real.sin θ * Real.sin θ
      - (1 - Real.cos θ) * (1 - Real.cos θ) = 0 := by
    nlinarith [Real.sin_sq_add_cos_sq θ]
  rw [hT]
  simp only [rotMat]
  calc (1 + (-Real.sin θ) • rotGen a b + (1 - Real.cos θ) • (rotGen a b * rotGen a b)) *
        (1 + Real.sin θ • rotGen a b + (1 - Real.cos θ) • (rotGen a b * rotGen a b))
      = 1 + ((1 - Real.cos θ) + (1 - Real.cos θ) - Real.sin θ * Real.sin θ
          - (1 - Real.cos θ) * (1 - Real.cos θ)) • (rotGen a b * rotGen a b) := by
        simp only [add_mul, mul_add, Matrix.smul_mul, Matrix.mul_smul, one_mul, mul_one,
          smul_smul, neg_mul, h3l, h3r, h4, smul_neg, neg_smul, mul_neg, neg_neg]
        module
    _ = 1 := by rw [hcoef, zero_smul, add_zero]

theorem rotMat_zero (a b : Fin n → ℝ) : rotMat a b 0 = 1 := by
  simp [rotMat]

theorem rotGen_mulVec_left (a b : Fin n → ℝ)
    (haa : a ⬝ᵥ a = 1) (hab : a ⬝ᵥ b = 0) :
    rotGen a b *ᵥ a = -b := by
  have hba : b ⬝ᵥ a = 0 := by rw [dotProduct_comm]; exact hab
  simp only [rotGen, Matrix.sub_mulVec, vecMulVec_mulVec, hba, haa, zero_smul, one_smul,
    zero_sub]

theorem rotGen_mulVec_right (a b : Fin n → ℝ)
    (hbb : b ⬝ᵥ b = 1) (hab : a ⬝ᵥ b = 0) :
    rotGen a b *ᵥ b = a := by
  simp only [rotGen, Matrix.sub_mulVec, vecMulVec_mulVec, hbb, hab, zero_smul, one_smul,
    sub_zero]

/-- **The Rodrigues rotation carries `cos θ • a + sin θ • b` to `a`.** -/
theorem rotMat_mulVec (a b : Fin n → ℝ) (θ : ℝ)
    (haa : a ⬝ᵥ a = 1) (hbb : b ⬝ᵥ b = 1) (hab : a ⬝ᵥ b = 0) :
    rotMat a b θ *ᵥ (Real.cos θ • a + Real.sin θ • b) = a := by
  have hKa := rotGen_mulVec_left a b haa hab
  have hKb := rotGen_mulVec_right a b hbb hab
  have hKv : rotGen a b *ᵥ (Real.cos θ • a + Real.sin θ • b)
      = Real.cos θ • (-b) + Real.sin θ • a := by
    rw [Matrix.mulVec_add, Matrix.mulVec_smul, Matrix.mulVec_smul, hKa, hKb]
  have hK2v : (rotGen a b * rotGen a b) *ᵥ (Real.cos θ • a + Real.sin θ • b)
      = Real.cos θ • (-a) + Real.sin θ • (-b) := by
    rw [← Matrix.mulVec_mulVec, hKv, Matrix.mulVec_add, Matrix.mulVec_smul, Matrix.mulVec_smul,
      Matrix.mulVec_neg, hKa, hKb]
  calc rotMat a b θ *ᵥ (Real.cos θ • a + Real.sin θ • b)
      = (Real.cos θ • a + Real.sin θ • b) + Real.sin θ • (Real.cos θ • (-b) + Real.sin θ • a)
        + (1 - Real.cos θ) • (Real.cos θ • (-a) + Real.sin θ • (-b)) := by
        simp only [rotMat, Matrix.add_mulVec, Matrix.smul_mulVec, Matrix.one_mulVec, hKv, hK2v]
    _ = (Real.sin θ ^ 2 + Real.cos θ ^ 2) • a := by module
    _ = a := by rw [Real.sin_sq_add_cos_sq, one_smul]

/-- **Rotation path.** `t ↦ R(tθ) · M` joins `M` to `R(θ) · M` inside `O(n)`. -/
theorem joinedIn_rotMat_mul (a b : Fin n → ℝ) (θ : ℝ)
    (haa : a ⬝ᵥ a = 1) (hbb : b ⬝ᵥ b = 1) (hab : a ⬝ᵥ b = 0)
    {M : Matrix (Fin n) (Fin n) ℝ} (hM : M ∈ OrthSet n) :
    JoinedIn (OrthSet n) M (rotMat a b θ * M) := by
  have hMeq : Mᵀ * M = 1 := hM
  have hc : Continuous fun t : unitInterval => (t : ℝ) * θ :=
    continuous_subtype_val.mul continuous_const
  have hcont : Continuous fun t : unitInterval => rotMat a b ((t : ℝ) * θ) * M := by
    have h1 : Continuous fun t : unitInterval => rotMat a b ((t : ℝ) * θ) := by
      simp only [rotMat]
      exact (continuous_const.add ((Real.continuous_sin.comp hc).smul continuous_const)).add
        ((continuous_const.sub (Real.continuous_cos.comp hc)).smul continuous_const)
    exact h1.matrix_mul continuous_const
  refine ⟨⟨⟨fun t => rotMat a b ((t : ℝ) * θ) * M, hcont⟩, ?_, ?_⟩, ?_⟩
  · show rotMat a b (((0 : unitInterval) : ℝ) * θ) * M = M
    norm_num [rotMat_zero]
  · show rotMat a b (((1 : unitInterval) : ℝ) * θ) * M = rotMat a b θ * M
    norm_num
  · intro t
    have hR := rotMat_orth a b ((t : ℝ) * θ) haa hbb hab
    show (rotMat a b ((t : ℝ) * θ) * M)ᵀ * (rotMat a b ((t : ℝ) * θ) * M) = 1
    rw [Matrix.transpose_mul, Matrix.mul_assoc, ← Matrix.mul_assoc (rotMat a b ((t : ℝ) * θ))ᵀ,
      hR, Matrix.one_mul, hMeq]

end Rodrigues

/-! ### Determinant constancy along orthogonal paths (IVT) -/

/-- An orthogonal matrix has determinant `1` or `−1`.
    (Moved here from `SovereignConfinement.lean` when the connectivity axiom
    was discharged; that file re-exports it through this namespace.) -/
theorem det_eq_one_or_neg_one_of_orth {M : Matrix (Fin m) (Fin m) ℝ}
    (hM : M ∈ OrthSet m) : M.det = 1 ∨ M.det = -1 := by
  have h1 : Mᵀ * M = 1 := hM
  have h : M.det * M.det = 1 := by
    have := congrArg Matrix.det h1
    rwa [Matrix.det_mul, Matrix.det_transpose, Matrix.det_one] at this
  exact mul_self_eq_one_iff.mp h

/-- The determinant is constant along a continuous curve of orthogonal
    matrices: reaching the other sign would force `det = 0` (IVT), which
    orthogonality forbids. -/
theorem orth_path_det_const (g : ℝ → Matrix (Fin m) (Fin m) ℝ)
    (hg : Continuous g) (ho : ∀ s, g s ∈ OrthSet m) (t : ℝ) :
    (g t).det = (g 0).det := by
  by_contra hne
  have hd : ∀ s, (g s).det = 1 ∨ (g s).det = -1 :=
    fun s => det_eq_one_or_neg_one_of_orth (ho s)
  have h0mem : (0 : ℝ) ∈ Set.uIcc ((g 0).det) ((g t).det) := by
    rcases hd 0 with h0 | h0 <;> rcases hd t with h1 | h1 <;> rw [h0, h1] at hne ⊢ <;>
      first
        | exact absurd rfl hne
        | (rw [Set.mem_uIcc]; norm_num)
  obtain ⟨s, -, hs⟩ :=
    intermediate_value_uIcc ((hg.matrix_det).continuousOn
      (s := Set.uIcc (0 : ℝ) t)) h0mem
  simp only [] at hs
  rcases hd s with h | h <;> rw [hs] at h <;> norm_num at h

/-- Path-joined orthogonal matrices have equal determinant. -/
theorem joinedIn_orthSet_det_eq {P Q : Matrix (Fin m) (Fin m) ℝ}
    (h : JoinedIn (OrthSet m) P Q) : P.det = Q.det := by
  obtain ⟨γ, hγ⟩ := h
  set g : ℝ → Matrix (Fin m) (Fin m) ℝ :=
    fun s => γ (Set.projIcc 0 1 zero_le_one s) with hg
  have hgc : Continuous g := γ.continuous.comp continuous_projIcc
  have hgo : ∀ s, g s ∈ OrthSet m := fun s => hγ _
  have e0 : Set.projIcc (0 : ℝ) 1 zero_le_one 0 = (0 : unitInterval) := by
    ext; simp [Set.projIcc]
  have e1 : Set.projIcc (0 : ℝ) 1 zero_le_one 1 = (1 : unitInterval) := by
    ext; simp [Set.projIcc]
  have := orth_path_det_const g hgc hgo 1
  simp only [hg, e0, e1] at this
  rw [γ.source, γ.target] at this
  exact this.symm

/-- A path in `O(m)` starting at `1` stays in `SO(m)`. -/
theorem joinedIn_SOSet_of_orthSet {M : Matrix (Fin m) (Fin m) ℝ}
    (h : JoinedIn (OrthSet m) 1 M) : JoinedIn (SOSet m) 1 M := by
  obtain ⟨γ, hγ⟩ := h
  set g : ℝ → Matrix (Fin m) (Fin m) ℝ :=
    fun s => γ (Set.projIcc 0 1 zero_le_one s) with hg
  have hgc : Continuous g := γ.continuous.comp continuous_projIcc
  have hgo : ∀ s, g s ∈ OrthSet m := fun s => hγ _
  have e0 : Set.projIcc (0 : ℝ) 1 zero_le_one 0 = (0 : unitInterval) := by
    ext; simp [Set.projIcc]
  have hdet1 : ∀ t : unitInterval, (γ t).det = 1 := by
    intro t
    have et : Set.projIcc (0 : ℝ) 1 zero_le_one (t : ℝ) = t := by
      ext; simp [Set.projIcc, t.2.1, t.2.2]
    have hconst := orth_path_det_const g hgc hgo (t : ℝ)
    simp only [hg, e0, et] at hconst
    rw [γ.source, Matrix.det_one] at hconst
    exact hconst
  exact ⟨γ, fun t => ⟨hγ t, hdet1 t⟩⟩

/-! ### Block embedding `O(k) ↪ O(k+1)` fixing the last coordinate -/

section Embed

variable {k : ℕ}

/-- Embed `Q ∈ Matrix (Fin k) (Fin k)` as the block matrix `Q ⊕ (1)` in
    `Matrix (Fin (k+1)) (Fin (k+1))`. -/
def embed (Q : Matrix (Fin k) (Fin k) ℝ) : Matrix (Fin (k + 1)) (Fin (k + 1)) ℝ :=
  (Matrix.fromBlocks Q 0 0 (1 : Matrix (Fin 1) (Fin 1) ℝ)).submatrix
    finSumFinEquiv.symm finSumFinEquiv.symm

theorem embed_mul (Q₁ Q₂ : Matrix (Fin k) (Fin k) ℝ) :
    embed Q₁ * embed Q₂ = embed (Q₁ * Q₂) := by
  simp [embed, Matrix.submatrix_mul_equiv, Matrix.fromBlocks_multiply]

theorem embed_one : embed (1 : Matrix (Fin k) (Fin k) ℝ) = 1 := by
  rw [embed, Matrix.fromBlocks_one, Matrix.submatrix_one_equiv]

theorem embed_transpose (Q : Matrix (Fin k) (Fin k) ℝ) : (embed Q)ᵀ = embed Qᵀ := by
  simp [embed, Matrix.transpose_submatrix, Matrix.fromBlocks_transpose]

theorem embed_mem_orthSet {Q : Matrix (Fin k) (Fin k) ℝ} (hQ : Q ∈ OrthSet k) :
    embed Q ∈ OrthSet (k + 1) := by
  have h : Qᵀ * Q = 1 := hQ
  show (embed Q)ᵀ * embed Q = 1
  rw [embed_transpose, embed_mul, h, embed_one]

theorem embed_det (Q : Matrix (Fin k) (Fin k) ℝ) : (embed Q).det = Q.det := by
  rw [embed, Matrix.det_submatrix_equiv_self, Matrix.det_fromBlocks_zero₂₁]
  simp

theorem finSumFinEquiv_symm_castSucc (i : Fin k) :
    finSumFinEquiv.symm (Fin.castSucc i) = Sum.inl i :=
  finSumFinEquiv_symm_apply_castAdd i

theorem finSumFinEquiv_symm_last :
    finSumFinEquiv.symm (Fin.last k) = Sum.inr (0 : Fin 1) := by
  have : Fin.last k = Fin.natAdd k (0 : Fin 1) := by
    ext; simp [Fin.natAdd, Fin.last]
  rw [this, finSumFinEquiv_symm_apply_natAdd]

theorem embed_apply_castSucc (Q : Matrix (Fin k) (Fin k) ℝ) (i j : Fin k) :
    embed Q i.castSucc j.castSucc = Q i j := by
  simp [embed, Matrix.submatrix_apply, finSumFinEquiv_symm_castSucc]

theorem embed_apply_last_last (Q : Matrix (Fin k) (Fin k) ℝ) :
    embed Q (Fin.last k) (Fin.last k) = 1 := by
  simp [embed, Matrix.submatrix_apply, finSumFinEquiv_symm_last]

theorem embed_apply_last_castSucc (Q : Matrix (Fin k) (Fin k) ℝ) (j : Fin k) :
    embed Q (Fin.last k) j.castSucc = 0 := by
  simp [embed, Matrix.submatrix_apply, finSumFinEquiv_symm_last, finSumFinEquiv_symm_castSucc]

theorem embed_apply_castSucc_last (Q : Matrix (Fin k) (Fin k) ℝ) (i : Fin k) :
    embed Q i.castSucc (Fin.last k) = 0 := by
  simp [embed, Matrix.submatrix_apply, finSumFinEquiv_symm_last, finSumFinEquiv_symm_castSucc]

/-- An orthogonal matrix whose last column is `e_last` is the block embedding
    of its principal `k × k` submatrix. -/
theorem eq_embed_of_last_col {N : Matrix (Fin (k + 1)) (Fin (k + 1)) ℝ}
    (hN : N ∈ OrthSet (k + 1))
    (hcol : ∀ i, N i (Fin.last k) = (Pi.single (Fin.last k) 1 : Fin (k + 1) → ℝ) i) :
    N = embed (N.submatrix Fin.castSucc Fin.castSucc) := by
  have hNeq : Nᵀ * N = 1 := hN
  have hrow : ∀ j, N (Fin.last k) j = (Pi.single (Fin.last k) 1 : Fin (k + 1) → ℝ) j := by
    intro j
    have h1 : (Nᵀ * N) j (Fin.last k) = (1 : Matrix (Fin (k + 1)) (Fin (k + 1)) ℝ) j
        (Fin.last k) := by rw [hNeq]
    rw [Matrix.mul_apply] at h1
    simp only [Matrix.transpose_apply] at h1
    rw [Finset.sum_congr rfl (fun i _ => by rw [hcol i])] at h1
    rw [show (∑ i, N i j * (Pi.single (Fin.last k) 1 : Fin (k + 1) → ℝ) i)
        = (fun i => N i j) ⬝ᵥ (Pi.single (Fin.last k) 1 : Fin (k + 1) → ℝ) from rfl,
      dotProduct_single] at h1
    simpa [Matrix.one_apply, Pi.single_apply] using h1
  ext i j
  refine Fin.lastCases ?_ (fun i' => ?_) i
  · refine Fin.lastCases ?_ (fun j' => ?_) j
    · rw [embed_apply_last_last, hrow]
      simp [Pi.single_apply]
    · rw [embed_apply_last_castSucc, hrow]
      simp [Pi.single_apply, (Fin.castSucc_lt_last j').ne]
  · refine Fin.lastCases ?_ (fun j' => ?_) j
    · rw [embed_apply_castSucc_last, hcol]
      simp [Pi.single_apply, (Fin.castSucc_lt_last i').ne]
    · rw [embed_apply_castSucc]
      rfl

theorem submatrix_mem_orthSet {N : Matrix (Fin (k + 1)) (Fin (k + 1)) ℝ}
    (hN : N ∈ OrthSet (k + 1))
    (hcol : ∀ i, N i (Fin.last k) = (Pi.single (Fin.last k) 1 : Fin (k + 1) → ℝ) i) :
    N.submatrix Fin.castSucc Fin.castSucc ∈ OrthSet k := by
  have hembed := eq_embed_of_last_col hN hcol
  set Q := N.submatrix Fin.castSucc Fin.castSucc with hQ
  have h1 : (embed Q)ᵀ * embed Q = 1 := by rw [← hembed]; exact hN
  rw [embed_transpose, embed_mul] at h1
  show Qᵀ * Q = 1
  ext i j
  have h2 := congrFun (congrFun h1 i.castSucc) j.castSucc
  rw [embed_apply_castSucc] at h2
  rw [h2]
  simp [Matrix.one_apply, Fin.castSucc_inj]

/-- Lift a path in `O(k)` block-diagonally to a path in `O(k+1)`. -/
theorem joinedIn_embed {P Q : Matrix (Fin k) (Fin k) ℝ}
    (h : JoinedIn (OrthSet k) P Q) :
    JoinedIn (OrthSet (k + 1)) (embed P) (embed Q) := by
  obtain ⟨γ, hγ⟩ := h
  have hcont : Continuous fun t : unitInterval => embed (γ t) := by
    simp only [embed]
    exact (Continuous.matrix_fromBlocks γ.continuous continuous_const continuous_const
      continuous_const).matrix_submatrix _ _
  refine ⟨⟨⟨fun t => embed (γ t), hcont⟩, ?_, ?_⟩, fun t => embed_mem_orthSet (hγ t)⟩
  · show embed (γ 0) = embed P
    rw [γ.source]
  · show embed (γ 1) = embed Q
    rw [γ.target]

end Embed

/-! ### Decomposition of a unit vector against the last basis direction -/

/-- Any unit vector `v ∈ ℝ^{k+1}` (`k ≥ 1`) decomposes as
    `cos θ • e_last + sin θ • b` with `b` a unit vector orthogonal to
    `e_last`. -/
theorem exists_rot_decomp {k : ℕ} (hk : 1 ≤ k) (v : Fin (k + 1) → ℝ)
    (hv : v ⬝ᵥ v = 1) :
    ∃ (b : Fin (k + 1) → ℝ) (θ : ℝ),
      (Pi.single (Fin.last k) 1 : Fin (k + 1) → ℝ) ⬝ᵥ b = 0 ∧ b ⬝ᵥ b = 1 ∧
      v = Real.cos θ • (Pi.single (Fin.last k) 1 : Fin (k + 1) → ℝ) + Real.sin θ • b := by
  classical
  set a : Fin (k + 1) → ℝ := Pi.single (Fin.last k) 1 with ha
  have haa : a ⬝ᵥ a = 1 := by
    rw [ha, single_dotProduct, one_mul, Pi.single_eq_same]
  have hav : a ⬝ᵥ v = v (Fin.last k) := by
    rw [ha, single_dotProduct, one_mul]
  set c : ℝ := v (Fin.last k) with hc
  have hc2 : c ^ 2 ≤ 1 := by
    have hle : c ^ 2 ≤ ∑ i, v i ^ 2 :=
      Finset.single_le_sum (f := fun i => v i ^ 2) (fun i _ => sq_nonneg _)
        (Finset.mem_univ (Fin.last k))
    calc c ^ 2 ≤ ∑ i, v i ^ 2 := hle
      _ = v ⬝ᵥ v := by simp [dotProduct, sq]
      _ = 1 := hv
  have hc1 : -1 ≤ c := by nlinarith
  have hc1' : c ≤ 1 := by nlinarith
  have hcos : Real.cos (Real.arccos c) = c := Real.cos_arccos hc1 hc1'
  have hsin : Real.sin (Real.arccos c) = Real.sqrt (1 - c ^ 2) := Real.sin_arccos c
  by_cases hs : 1 - c ^ 2 = 0
  · -- degenerate: v = ±e_last; any unit vector ⟂ e_last works (take e₀)
    have hzero : ∀ i : Fin k, v i.castSucc = 0 := by
      have hvv : ∑ i : Fin (k + 1), v i ^ 2 = 1 := by
        rw [← hv]; simp [dotProduct, sq]
      have hsplit : (∑ i : Fin k, v i.castSucc ^ 2) + v (Fin.last k) ^ 2
          = ∑ i : Fin (k + 1), v i ^ 2 := (Fin.sum_univ_castSucc (f := fun i => v i ^ 2)).symm
      have hsum : ∑ i : Fin k, v i.castSucc ^ 2 = 0 := by
        rw [hvv] at hsplit
        rw [← hc] at hsplit
        linarith
      intro i
      have hterm := (Finset.sum_eq_zero_iff_of_nonneg
        (fun j _ => sq_nonneg (v (Fin.castSucc j)))).mp hsum i (Finset.mem_univ i)
      exact pow_eq_zero_iff (n := 2) (by norm_num) |>.mp hterm
    refine ⟨Pi.single (⟨0, by omega⟩ : Fin (k + 1)) 1, Real.arccos c, ?_, ?_, ?_⟩
    · rw [ha, single_dotProduct, one_mul, Pi.single_apply,
        if_neg (by simp only [Fin.ext_iff, Fin.val_last]; omega)]
    · rw [single_dotProduct, one_mul, Pi.single_eq_same]
    · rw [hcos, hsin, hs, Real.sqrt_zero, zero_smul, add_zero]
      funext i
      refine Fin.lastCases ?_ (fun j => ?_) i
      · simp only [ha, Pi.smul_apply, Pi.single_eq_same, smul_eq_mul, mul_one]
        exact hc.symm
      · simp only [ha, Pi.smul_apply, Pi.single_apply, smul_eq_mul]
        rw [if_neg (Fin.castSucc_lt_last j).ne, mul_zero]
        exact hzero j
  · -- generic: Gram–Schmidt the residual v − c • e_last
    have hspos : 0 < 1 - c ^ 2 := lt_of_le_of_ne (by nlinarith) (Ne.symm hs)
    set s : ℝ := Real.sqrt (1 - c ^ 2) with hsdef
    have hs0 : 0 < s := Real.sqrt_pos.mpr hspos
    have hs2 : s ^ 2 = 1 - c ^ 2 := Real.sq_sqrt hspos.le
    refine ⟨s⁻¹ • (v - c • a), Real.arccos c, ?_, ?_, ?_⟩
    · rw [dotProduct_smul, dotProduct_sub, dotProduct_smul, haa, hav]
      simp
    · have hva : v ⬝ᵥ a = c := by rw [dotProduct_comm]; exact hav
      have hself : (v - c • a) ⬝ᵥ (v - c • a) = s ^ 2 := by
        simp only [dotProduct_sub, sub_dotProduct, dotProduct_smul, smul_dotProduct,
          smul_eq_mul, hv, hva, hav, haa]
        rw [hs2]; ring
      rw [smul_dotProduct, dotProduct_smul, hself, smul_eq_mul, smul_eq_mul, sq]
      field_simp
    · rw [hcos, hsin, smul_smul, mul_inv_cancel₀ hs0.ne', one_smul]
      abel

/-! ### The connectivity theorem -/

/-- **Every special orthogonal matrix is path-connected to `1` inside
    `O(n)`.** Induction on the dimension via Rodrigues column reduction. -/
theorem joinedIn_one_of_mem_SOSet :
    ∀ (n : ℕ) (M : Matrix (Fin n) (Fin n) ℝ),
      M ∈ OrthSet n → M.det = 1 → JoinedIn (OrthSet n) 1 M := by
  intro n
  induction n with
  | zero =>
    intro M _ _
    have hM1 : M = 1 := by ext i j; exact i.elim0
    rw [hM1]
    exact JoinedIn.refl (by show _ = _; simp)
  | succ k ih =>
    intro M hM hdet
    by_cases hk : k = 0
    · subst hk
      have h00 : M 0 0 = 1 := by rwa [Matrix.det_fin_one] at hdet
      have hM1 : M = 1 := by
        ext i j
        fin_cases i <;> fin_cases j <;> simpa [Matrix.one_apply] using h00
      rw [hM1]
      exact JoinedIn.refl (by show _ = _; simp)
    · have hk1 : 1 ≤ k := Nat.one_le_iff_ne_zero.mpr hk
      have hMeq : Mᵀ * M = 1 := hM
      set v : Fin (k + 1) → ℝ := fun i => M i (Fin.last k) with hvdef
      have hvv : v ⬝ᵥ v = 1 := by
        have h := congrFun (congrFun hMeq (Fin.last k)) (Fin.last k)
        rw [Matrix.mul_apply] at h
        simp only [Matrix.transpose_apply, Matrix.one_apply_eq] at h
        simpa [dotProduct, hvdef] using h
      obtain ⟨b, θ, hab, hbb, hvdecomp⟩ := exists_rot_decomp hk1 v hvv
      set a : Fin (k + 1) → ℝ := Pi.single (Fin.last k) 1 with hadef
      have haa : a ⬝ᵥ a = 1 := by
        rw [hadef, single_dotProduct, one_mul, Pi.single_eq_same]
      have hpath1 : JoinedIn (OrthSet (k + 1)) M (rotMat a b θ * M) :=
        joinedIn_rotMat_mul a b θ haa hbb hab hM
      set N := rotMat a b θ * M with hNdef
      have hNorth : N ∈ OrthSet (k + 1) := hpath1.target_mem
      have hNcol : ∀ i, N i (Fin.last k) = a i := by
        intro i
        have hcolv : N i (Fin.last k) = (rotMat a b θ *ᵥ v) i := by
          simp [hNdef, Matrix.mul_apply, Matrix.mulVec, dotProduct, hvdef]
        rw [hcolv, hvdecomp, rotMat_mulVec a b θ haa hbb hab]
      have hNcol' : ∀ i, N i (Fin.last k)
          = (Pi.single (Fin.last k) 1 : Fin (k + 1) → ℝ) i := by
        intro i
        rw [hNcol i, hadef]
      have hdetN : N.det = 1 := by
        rw [← joinedIn_orthSet_det_eq hpath1]
        exact hdet
      have hNe := eq_embed_of_last_col hNorth hNcol'
      set N' := N.submatrix Fin.castSucc Fin.castSucc with hN'def
      have hN'orth : N' ∈ OrthSet k := submatrix_mem_orthSet hNorth hNcol'
      have hN'det : N'.det = 1 := by
        have hd : (embed N').det = N.det := by rw [← hNe]
        rw [embed_det] at hd
        rw [hd, hdetN]
      have hIH := ih N' hN'orth hN'det
      have hEmb : JoinedIn (OrthSet (k + 1)) 1 N := by
        have hlift := joinedIn_embed hIH
        rwa [embed_one, ← hNe] at hlift
      exact hEmb.trans hpath1.symm

/-- **Theorem (former axiom, discharged 2026-07-18).** `SO(m)` is
    path-connected as a subspace of `Matrix (Fin m) (Fin m) ℝ`. -/
theorem special_orthogonal_pathConnected (m : ℕ) :
    IsPathConnected (SOSet m) := by
  refine ⟨1, one_mem_SOSet m, ?_⟩
  intro M hM
  exact joinedIn_SOSet_of_orthSet (joinedIn_one_of_mem_SOSet m M hM.1 hM.2)

-- Audit guard: the discharged axiom now rests on core axioms only.
/-- info: 'YettParadigm.SO.special_orthogonal_pathConnected' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms special_orthogonal_pathConnected

end YettParadigm.SO
