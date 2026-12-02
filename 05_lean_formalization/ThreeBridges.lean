import Mathlib

/-!
# Three bridges: carrying `i` across a dimensional projection

Companion to `bridges_verify.py`. What each theorem binds:

* `no_complex_structure_odd`: on an odd-dimensional real space, no matrix squares to `-1`.
  This is a statement about operators (determinants), not about numbers.
* `intertwining_forces_square`: if a surjective linear map `P` carries `J` (with `J ∘ J = -id`) to
  some linear `g` on the target (`P ∘ J = g ∘ P`), then `g ∘ g = -id`. The visible side inherits `i`.
* `no_intertwining_onto_odd`: so a surjection onto `Fin n → ℝ` with `n` odd can carry no such `J`.
  This is the general form of the 4 → 3 obstruction.
* `quaternion_left_mul_i`: left multiplication by `i` on `Quaternion ℝ` acts on the components
  `(re, i, j, k)` as `(x, y, u, v) ↦ (-y, x, -v, u)`, i.e. it is the operator `J₄`.
-/

open Matrix

theorem no_complex_structure_odd {n : ℕ} (hn : Odd n) (J : Matrix (Fin n) (Fin n) ℝ) :
    J * J ≠ -1 := by
  intro h
  have h1 : (J * J).det = J.det ^ 2 := by rw [det_mul]; ring
  have h2 : (-1 : Matrix (Fin n) (Fin n) ℝ).det = -1 := by
    rw [det_neg, det_one, Fintype.card_fin, hn.neg_one_pow]; ring
  have h3 : J.det ^ 2 = -1 := by rw [← h1, h, h2]
  nlinarith [sq_nonneg J.det]

theorem intertwining_forces_square {V W : Type*} [AddCommGroup V] [Module ℝ V]
    [AddCommGroup W] [Module ℝ W] (P : V →ₗ[ℝ] W) (hP : Function.Surjective P)
    (J : V →ₗ[ℝ] V) (g : W →ₗ[ℝ] W) (hJ : J ∘ₗ J = -LinearMap.id)
    (h : P ∘ₗ J = g ∘ₗ P) : g ∘ₗ g = -LinearMap.id := by
  ext w
  obtain ⟨v, rfl⟩ := hP w
  have hv : ∀ x, P (J x) = g (P x) := fun x => by
    simpa using congrArg (fun f => f x) h
  have hJv : J (J v) = -v := by simpa using congrArg (fun f => f v) hJ
  simp only [LinearMap.comp_apply, LinearMap.neg_apply, LinearMap.id_apply]
  rw [← hv, ← hv, hJv, map_neg]

theorem no_intertwining_onto_odd {V : Type*} [AddCommGroup V] [Module ℝ V] {n : ℕ} (hn : Odd n)
    (P : V →ₗ[ℝ] (Fin n → ℝ)) (hP : Function.Surjective P)
    (J : V →ₗ[ℝ] V) (hJ : J ∘ₗ J = -LinearMap.id) :
    ¬ ∃ g : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ), P ∘ₗ J = g ∘ₗ P := by
  rintro ⟨g, h⟩
  have hg := intertwining_forces_square P hP J g hJ h
  apply no_complex_structure_odd hn (LinearMap.toMatrix' g)
  rw [← LinearMap.toMatrix'_comp, hg, map_neg, LinearMap.toMatrix'_id]

/-- `Quaternion ℝ` is by definition `QuaternionAlgebra ℝ (-1) 0 (-1)`; stated on the structure so the
components can be written directly. -/
theorem quaternion_left_mul_i (q : QuaternionAlgebra ℝ (-1) 0 (-1)) :
    (⟨0, 1, 0, 0⟩ : QuaternionAlgebra ℝ (-1) 0 (-1)) * q = ⟨-q.imI, q.re, -q.imK, q.imJ⟩ := by
  ext <;> simp

/-- Descent criterion (Perplexity, BLK-166): for a surjective linear `P`, an operator `g` on the visible
side with `P ∘ J = g ∘ P` exists exactly when `ker P` is invariant under `J`. What this binds: the hidden
directions must be carried into hidden directions; otherwise the visible side cannot reproduce `J`. -/
theorem descent_iff_kernel_invariant {V W : Type*} [AddCommGroup V] [Module ℝ V]
    [AddCommGroup W] [Module ℝ W] (P : V →ₗ[ℝ] W) (hP : Function.Surjective P) (J : V →ₗ[ℝ] V) :
    (∃ g : W →ₗ[ℝ] W, P ∘ₗ J = g ∘ₗ P) ↔ ∀ v ∈ LinearMap.ker P, J v ∈ LinearMap.ker P := by
  constructor
  · rintro ⟨g, h⟩ v hv
    rw [LinearMap.mem_ker] at hv ⊢
    have := congrArg (fun f => f v) h
    simp only [LinearMap.comp_apply] at this
    rw [this, hv, map_zero]
  · intro hinv
    have hle : LinearMap.ker P ≤ LinearMap.ker (P ∘ₗ J) := fun v hv => by
      simpa [LinearMap.mem_ker] using hinv v hv
    let e := P.quotKerEquivOfSurjective hP
    refine ⟨((LinearMap.ker P).liftQ (P ∘ₗ J) hle) ∘ₗ e.symm.toLinearMap, ?_⟩
    ext v
    have he : e.symm (P v) = Submodule.Quotient.mk v := by
      apply e.injective
      simp [e]
    simp [he]
