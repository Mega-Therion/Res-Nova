import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.LinearAlgebra.Matrix.Orthogonal
import Mathlib.Topology.Algebra.Module.Basic
import Mathlib.Topology.Homotopy.Basic
import Mathlib.Topology.Homotopy.Equiv
import Mathlib.Data.Matrix.Basic
import Mathlib.Topology.Instances.Matrix
import Mathlib.Topology.Connected.PathConnected
import Mathlib.AlgebraicTopology.FundamentalGroupoid.SimplyConnected
import ChyrenLogic.SOConnectivity

/-!
# The Stiefel manifold is simply connected (Yett Paradigm)

The Stiefel manifold `V_m(ℝ^N)` of `m` orthonormal vectors in `ℝ^N` is simply
connected when `N - m ≥ 2`. This rules out `π₁`-detectable "topological defects"
in the Sovereign Manifold.

**Honesty note.** Path-connectivity of `V_m(ℝ^N)` is a **theorem** modulo the
standard `special_orthogonal_pathConnected` axiom in `SOConnectivity.lean`
(a TRUE statement about `SO(N)`; the former `O(N)` version was false, see the
axiom's docstring — the transitivity construction below is determinant-corrected
to land in the identity component, lifted through
`joinedIn_stiefel_of_orthogonal`). Simple-connectivity when
`N - m ≥ 2` remains an explicit named axiom `stiefel_simply_connected_aux`
(mathlib homotopy-group gap). Zero `sorry` in this file.
-/

namespace YettParadigm.Stiefel

open Matrix YettParadigm.SO
open scoped unitInterval

/-- The Stiefel manifold `V_m(ℝ^N)`: `m` orthonormal vectors in `ℝ^N`, modelled
    as the `N × m` real matrices `A` with `Aᵀ A = I`. -/
def StiefelManifold (N m : ℕ) : Type :=
  { A : Matrix (Fin N) (Fin m) ℝ // A.transpose * A = 1 }

noncomputable instance (N m : ℕ) : TopologicalSpace (StiefelManifold N m) :=
  instTopologicalSpaceSubtype

/-- Left multiplication action of an orthogonal matrix on Stiefel frames.
    This is the key to transferring path-connectedness from SO(N) to the Stiefel manifold. -/
def stiefelLeftMul (N m : ℕ)
    (Q : Matrix (Fin N) (Fin N) ℝ) (hQ : Qᵀ * Q = 1)
    (A : StiefelManifold N m) : StiefelManifold N m :=
  ⟨ Q * A.1, by
    rw [Matrix.transpose_mul, Matrix.mul_assoc, ← Matrix.mul_assoc Qᵀ Q A.1, hQ,
        Matrix.one_mul]
    exact A.2 ⟩

/-- The Stiefel manifold is nonempty whenever `m < N` (take the first `m`
    columns of the identity matrix). -/
theorem stiefel_nonempty (N m : ℕ) (hm : m < N) : Nonempty (StiefelManifold N m) := by
  refine ⟨⟨(1 : Matrix (Fin N) (Fin N) ℝ).submatrix id (Fin.castLE hm.le), ?_⟩⟩
  ext i j
  simp [Matrix.mul_apply, Matrix.submatrix_apply, Matrix.one_apply]

lemma square_orthogonal (N : ℕ) (P : Matrix (Fin N) (Fin N) ℝ) (h : Pᵀ * P = 1) :
    P * Pᵀ = 1 :=
  mul_eq_one_comm.mp h

/-- **Any orthonormal `m`-frame in `ℝ^N` (`m < N`) extends to a full orthonormal
basis, assembled as an orthogonal matrix whose first `m` columns are the frame.**

Fully mechanized (standard axioms only): the columns of `A` are an orthonormal
family in `EuclideanSpace ℝ (Fin N)` (because `Aᵀ A = 1`), extended to an
`OrthonormalBasis (Fin N) ℝ (EuclideanSpace ℝ (Fin N))` by
`Orthonormal.exists_orthonormalBasis_extension_of_card_eq`, then read off as the
columns of `P`. -/
lemma exists_orthonormal_completion (N m : ℕ) (hm : m < N) (A : StiefelManifold N m) :
  ∃ (P : Matrix (Fin N) (Fin N) ℝ), Pᵀ * P = 1 ∧ (P.submatrix id (Fin.castLE hm.le) : Matrix (Fin N) (Fin m) ℝ) = A.1 := by
  classical
  let toLp (f : Fin N → ℝ) : EuclideanSpace ℝ (Fin N) := WithLp.toLp 2 f
  let toFn (x : EuclideanSpace ℝ (Fin N)) : Fin N → ℝ := x.ofLp
  set v : Fin N → EuclideanSpace ℝ (Fin N) := fun i =>
    toLp (fun j => if h : (i : ℕ) < m then A.1 j ⟨i, h⟩ else 0) with hvdef
  set s : Set (Fin N) := {i | (i : ℕ) < m} with hsdef
  have inner_sum : ∀ (x y : EuclideanSpace ℝ (Fin N)),
      @inner ℝ _ _ x y = ∑ j, toFn x j * toFn y j := by
    intro x y
    simpa [toFn, PiLp.inner_apply, inner, RCLike.inner_apply, mul_comm] using
      (PiLp.inner_apply (p := 2) (f := fun _ : Fin N => ℝ) x y : ℝ)
  have hv : Orthonormal ℝ (s.restrict v) := by
    rw [orthonormal_iff_ite]
    rintro ⟨i, hi⟩ ⟨j, hj⟩
    have hi' : (i : ℕ) < m := hi
    have hj' : (j : ℕ) < m := hj
    have hval : ∀ l, toFn (v i) l * toFn (v j) l = A.1 l ⟨i, hi'⟩ * A.1 l ⟨j, hj'⟩ := by
      intro l; simp only [v, toLp, toFn, WithLp.toLp, dif_pos hi', dif_pos hj']
    have hAA : (∑ l, A.1 l ⟨i, hi'⟩ * A.1 l ⟨j, hj'⟩)
        = if (⟨i, hi'⟩ : Fin m) = ⟨j, hj'⟩ then (1 : ℝ) else 0 := by
      have := congrFun (congrFun A.2 ⟨i, hi'⟩) ⟨j, hj'⟩
      simpa [Matrix.mul_apply, Matrix.transpose_apply, Matrix.one_apply, mul_comm] using this
    simp only [Set.restrict_apply, inner_sum, hval, toFn]
    rw [hAA]
    congr 1
    simp [Subtype.ext_iff, Fin.ext_iff]
  have card_eq : Module.finrank ℝ (EuclideanSpace ℝ (Fin N)) = Fintype.card (Fin N) := by
    simp
  obtain ⟨b, hb⟩ := hv.exists_orthonormalBasis_extension_of_card_eq card_eq
  refine ⟨fun j i => (b i) j, ?_, ?_⟩
  · ext i k
    have hbo := (orthonormal_iff_ite.mp b.orthonormal) i k
    simpa [inner_sum, Matrix.mul_apply, Matrix.transpose_apply, Matrix.one_apply] using hbo
  · ext j k
    have hmem : (Fin.castLE hm.le k) ∈ s := by
      show ((Fin.castLE hm.le k : Fin N) : ℕ) < m; simpa using k.2
    have hbk : b (Fin.castLE hm.le k) = v (Fin.castLE hm.le k) := hb _ hmem
    have : (b (Fin.castLE hm.le k)) j = A.1 j k := by
      rw [hbk]
      have hlt : ((Fin.castLE hm.le k : Fin N) : ℕ) < m := by simpa using k.2
      simp only [v, toLp, toFn, WithLp.toLp, dif_pos hlt]
      rfl
    simpa [Matrix.submatrix_apply] using this

/-! ### Determinant correction

To use the (true) `SO(N)` connectivity axiom instead of the (false) `O(N)` one,
the transitive element `Q` must land in the identity component. Since `m < N`,
a completion has at least one spare column: flipping the sign of the last
coordinate (`flipLast`) fixes the frame columns but flips the determinant. -/

/-- Sign-flip of the last coordinate: diagonal with `−1` in entry `N−1`. -/
noncomputable def flipLast (N : ℕ) : Matrix (Fin N) (Fin N) ℝ :=
  Matrix.diagonal (fun i => if (i : ℕ) = N - 1 then (-1 : ℝ) else 1)

lemma flipLast_orth (N : ℕ) : (flipLast N)ᵀ * flipLast N = 1 := by
  rw [flipLast, Matrix.diagonal_transpose, Matrix.diagonal_mul_diagonal]
  have : (fun i : Fin N =>
      (if (i : ℕ) = N - 1 then (-1 : ℝ) else 1) *
      (if (i : ℕ) = N - 1 then (-1 : ℝ) else 1)) = fun _ => (1 : ℝ) := by
    funext i; by_cases h : (i : ℕ) = N - 1 <;> simp [h]
  rw [this, Matrix.diagonal_one]

lemma flipLast_det (N : ℕ) (hN : 0 < N) : (flipLast N).det = -1 := by
  rw [flipLast, Matrix.det_diagonal]
  rw [Finset.prod_eq_single (⟨N - 1, by omega⟩ : Fin N)]
  · simp
  · intro b _ hb
    have hbv : (b : ℕ) ≠ N - 1 := fun h => hb (Fin.ext h)
    simp [hbv]
  · intro h; exact absurd (Finset.mem_univ _) h

/-- `flipLast` fixes the first `m` columns of the identity when `m < N`. -/
lemma flipLast_mul_submatrix (N m : ℕ) (hm : m < N) :
    flipLast N * ((1 : Matrix (Fin N) (Fin N) ℝ).submatrix id (Fin.castLE hm.le)) =
      (1 : Matrix (Fin N) (Fin N) ℝ).submatrix id (Fin.castLE hm.le) := by
  ext i k
  rw [flipLast, Matrix.diagonal_mul]
  simp only [Matrix.submatrix_apply, id_eq, Matrix.one_apply]
  by_cases h : i = Fin.castLE hm.le k
  · have hk : (k : ℕ) ≠ N - 1 := by have := k.2; omega
    subst h
    simp [Fin.val_castLE, hk]
  · simp [h]

/-- **Transitivity of the special orthogonal action on Stiefel frames** (fully
    proved). Given completions `P` of `A` and `R` of `B`, either `Q = R·Pᵀ` or
    its `flipLast`-corrected variant is orthogonal with `det Q = +1` and
    satisfies `Q·A = B`. -/
lemma stiefel_action_transitive (N m : ℕ) (hm : m < N)
    (A B : StiefelManifold N m) :
    ∃ (Q : Matrix (Fin N) (Fin N) ℝ) (hQ : Qᵀ * Q = 1),
      Q.det = 1 ∧ stiefelLeftMul N m Q hQ A = B := by
  obtain ⟨P, hP, hPA⟩ := exists_orthonormal_completion N m hm A
  obtain ⟨R, hR, hRB⟩ := exists_orthonormal_completion N m hm B
  set J : Matrix (Fin N) (Fin m) ℝ :=
    (1 : Matrix (Fin N) (Fin N) ℝ).submatrix id (Fin.castLE hm.le) with hJ
  have hsub : ∀ (X : Matrix (Fin N) (Fin N) ℝ),
      X.submatrix id (Fin.castLE hm.le) = X * J := by
    intro X
    ext j k
    simp [hJ, Matrix.mul_apply, Matrix.submatrix_apply, Matrix.one_apply]
  have hA : A.1 = P * J := by rw [← hsub]; exact hPA.symm
  have hB : B.1 = R * J := by rw [← hsub]; exact hRB.symm
  -- Generic construction: any completion `R'` of `B` yields a working `R'·Pᵀ`.
  have build : ∀ R' : Matrix (Fin N) (Fin N) ℝ, R'ᵀ * R' = 1 → B.1 = R' * J →
      ∃ (hQ : (R' * Pᵀ)ᵀ * (R' * Pᵀ) = 1),
        stiefelLeftMul N m (R' * Pᵀ) hQ A = B := by
    intro R' hR' hB'
    have hQeq : (R' * Pᵀ)ᵀ * (R' * Pᵀ) = 1 := by
      rw [Matrix.transpose_mul, Matrix.transpose_transpose,
          Matrix.mul_assoc P R'ᵀ (R' * Pᵀ), ← Matrix.mul_assoc R'ᵀ R' Pᵀ, hR',
          Matrix.one_mul, square_orthogonal N P hP]
    refine ⟨hQeq, ?_⟩
    apply Subtype.ext
    show (R' * Pᵀ) * A.1 = B.1
    rw [hA, hB', Matrix.mul_assoc, ← Matrix.mul_assoc Pᵀ P J, hP, Matrix.one_mul]
  obtain ⟨hQ0, hact0⟩ := build R hR hB
  have hpm : (R * Pᵀ).det * (R * Pᵀ).det = 1 := by
    have h := congrArg Matrix.det hQ0
    rwa [Matrix.det_mul, Matrix.det_transpose, Matrix.det_one] at h
  rcases mul_self_eq_one_iff.mp hpm with h1 | h1
  · exact ⟨R * Pᵀ, hQ0, h1, hact0⟩
  · -- det = −1: correct with `flipLast`, which fixes `J` (the frame columns).
    have hRD : (R * flipLast N)ᵀ * (R * flipLast N) = 1 := by
      rw [Matrix.transpose_mul, Matrix.mul_assoc,
          ← Matrix.mul_assoc Rᵀ R (flipLast N), hR, Matrix.one_mul, flipLast_orth]
    have hDJ : flipLast N * J = J := by
      rw [hJ]; exact flipLast_mul_submatrix N m hm
    have hBD : B.1 = (R * flipLast N) * J := by
      rw [Matrix.mul_assoc, hDJ]; exact hB
    obtain ⟨hQ1, hact1⟩ := build (R * flipLast N) hRD hBD
    refine ⟨(R * flipLast N) * Pᵀ, hQ1, ?_, hact1⟩
    have h2 : R.det * Pᵀ.det = -1 := by rw [← Matrix.det_mul]; exact h1
    rw [Matrix.det_mul, Matrix.det_mul, flipLast_det N (by omega)]
    nlinarith [h2]

/-- **Transfer principle (axiom-free).** Simple-connectivity passes across a
    homotopy equivalence. -/
theorem simplyConnected_of_homotopyEquiv {X Y : Type}
    [TopologicalSpace X] [TopologicalSpace Y] [SimplyConnectedSpace Y]
    (e : ContinuousMap.HomotopyEquiv X Y) : SimplyConnectedSpace X :=
  e.simplyConnectedSpace

/-! ## Path-connectivity

Algebraic half: `stiefel_action_transitive` (proved, det-corrected). Topological
half: lift orthogonal paths through fixed frame `A`
(`joinedIn_stiefel_of_orthogonal`), then use the true
`special_orthogonal_pathConnected` axiom + transitivity. -/

lemma one_mem_orthSet (N : ℕ) : (1 : Matrix (Fin N) (Fin N) ℝ) ∈ OrthSet N := by
  simp [OrthSet]

lemma orthSet_mem_iff (N : ℕ) (Q : Matrix (Fin N) (Fin N) ℝ) :
    Q ∈ OrthSet N ↔ Qᵀ * Q = 1 := by
  simp [OrthSet]

lemma stiefelLeftMul_one (N m : ℕ) (A : StiefelManifold N m) :
    stiefelLeftMul N m 1 (by simp [OrthSet]) A = A := by
  apply Subtype.ext
  simp [stiefelLeftMul]

lemma orth_mul_eq_one_of_mem (N : ℕ) (Q : Matrix (Fin N) (Fin N) ℝ) (hQ : Q ∈ OrthSet N) :
    Qᵀ * Q = 1 :=
  (orthSet_mem_iff N Q).mp hQ

/-- **Lift lemma.** An orthogonal path through `Q₀` and `Q₁` induces a Stiefel path
    through `Q₀·A` and `Q₁·A` for any fixed frame `A`. -/
lemma joinedIn_stiefel_of_orthogonal (N m : ℕ) (hm : m < N) (A : StiefelManifold N m)
    {Q₀ Q₁ : Matrix (Fin N) (Fin N) ℝ} (hQ₀ : Q₀ ∈ OrthSet N) (hQ₁ : Q₁ ∈ OrthSet N)
    (hJ : JoinedIn (OrthSet N) Q₀ Q₁) :
    JoinedIn (Set.univ : Set (StiefelManifold N m))
      (stiefelLeftMul N m Q₀ (orth_mul_eq_one_of_mem N Q₀ hQ₀) A)
      (stiefelLeftMul N m Q₁ (orth_mul_eq_one_of_mem N Q₁ hQ₁) A) := by
  obtain ⟨γ, hγ⟩ := hJ
  let f (t : I) := stiefelLeftMul N m (γ t) (orth_mul_eq_one_of_mem N (γ t) (hγ t)) A
  have hcont : Continuous (fun t : I => (γ t) * A.1) :=
    Continuous.matrix_mul γ.continuous (continuous_const : Continuous fun _ => A.1)
  have hpathCont : Continuous f :=
    Continuous.subtype_mk hcont fun t =>
      (stiefelLeftMul N m (γ t) (orth_mul_eq_one_of_mem N (γ t) (hγ t)) A).property
  refine ⟨⟨⟨f, hpathCont⟩, ?_, ?_⟩, ?_⟩
  · apply Subtype.ext; dsimp [f, stiefelLeftMul]; rw [γ.source]
  · apply Subtype.ext; dsimp [f, stiefelLeftMul]; rw [γ.target]
  · intro _; trivial

/-- `V_m(ℝ^N)` is path-connected when `m < N` and `N ≥ 2`. -/
theorem stiefel_isPathConnected (N m : ℕ) (hm : m < N) (_hN : 2 ≤ N) :
    IsPathConnected (Set.univ : Set (StiefelManifold N m)) := by
  obtain ⟨A₀⟩ := stiefel_nonempty N m hm
  refine ⟨A₀, trivial, ?_⟩
  intro A _
  obtain ⟨Q, hQ, hQdet, hQA⟩ := stiefel_action_transitive N m hm A₀ A
  have hQmem : Q ∈ OrthSet N := by simpa [orthSet_mem_iff] using hQ
  have hQso : Q ∈ SOSet N := ⟨hQ, hQdet⟩
  have hJso := (special_orthogonal_pathConnected N).joinedIn
    (1 : Matrix (Fin N) (Fin N) ℝ) (one_mem_SOSet N) Q hQso
  have hJ := hJso.mono (SOSet_subset_OrthSet N)
  have hLift := joinedIn_stiefel_of_orthogonal (N := N) (m := m) (hm := hm) (A := A₀)
    (Q₀ := (1 : Matrix (Fin N) (Fin N) ℝ)) (Q₁ := Q)
    (hQ₀ := one_mem_orthSet N) (hQ₁ := hQmem) (hJ := hJ)
  have hEndL := stiefelLeftMul_one N m A₀
  have hEndR := hQA
  rw [hEndL, hEndR] at hLift
  exact hLift

/-- The `m = 0` Stiefel manifold is a subsingleton. -/
instance stiefel_subsingleton_zero (N : ℕ) : Subsingleton (StiefelManifold N 0) where
  allEq x y := by
    apply Subtype.ext
    ext i j
    exact Fin.elim0 j

/-- Singleton Stiefel manifold (`m = 0`). -/
theorem stiefel_pathConnected_zero (N : ℕ) (hN : 0 < N) :
    PathConnectedSpace (StiefelManifold N 0) := by
  refine ⟨stiefel_nonempty N 0 hN, fun x y => ?_⟩
  exact Subsingleton.elim x y ▸ Joined.refl y

/-- Path-connectivity of `V_m(ℝ^N)` for `m < N`. -/
theorem stiefel_pathConnected_aux (N m : ℕ) (h : m < N) :
    PathConnectedSpace (StiefelManifold N m) := by
  by_cases hm0 : m = 0
  · subst hm0
    exact stiefel_pathConnected_zero N (Nat.zero_lt_of_lt h)
  · have hN2 : 2 ≤ N := by omega
    rw [pathConnectedSpace_iff_univ]
    exact stiefel_isPathConnected N m h hN2

theorem stiefel_pathConnected_thm (N m : ℕ) (h : m < N) :
    PathConnectedSpace (StiefelManifold N m) :=
  stiefel_pathConnected_aux N m h

theorem stiefel_pathConnected (N m : ℕ) (h : m < N) :
    PathConnectedSpace (StiefelManifold N m) :=
  stiefel_pathConnected_thm N m h

theorem stiefel_pathConnected_m1 (N : ℕ) (hN : 1 < N) :
    PathConnectedSpace (StiefelManifold N 1) :=
  stiefel_pathConnected_aux N 1 hN

#print axioms stiefel_pathConnected

/-! ## Simple-connectivity — proof skeleton

**Track A — forget-the-last-vector fibration.**
**Track B — homogeneous space `V_m(ℝ^N) ≅ O(N)/O(N-m)`.**

**THE GAP (both tracks).** mathlib lacks the long exact sequence of homotopy groups
of a fibration and low-dimensional homotopy groups of spheres. -/

/-- **Axiom (mathlib gap).** Simple-connectivity of `V_m(ℝ^N)` when `N - m ≥ 2`. -/
axiom stiefel_simply_connected_aux (N m : ℕ) (h : N - m ≥ 2) :
    SimplyConnectedSpace (StiefelManifold N m)

theorem stiefel_simply_connected_thm (N m : ℕ) (h : N - m ≥ 2) :
    SimplyConnectedSpace (StiefelManifold N m) :=
  stiefel_simply_connected_aux N m h

theorem stiefel_simply_connected (N m : ℕ) (h : N - m ≥ 2) :
    SimplyConnectedSpace (StiefelManifold N m) :=
  stiefel_simply_connected_thm N m h

end YettParadigm.Stiefel