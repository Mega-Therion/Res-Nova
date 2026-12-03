/-
Provenance: promoted to Res-Nova canon by the Chyren import triage (2026-12-02).
Source: lean/Research_and_Data/04_Publications_and_Outreach/ZENODO_UPLOAD_FILES/formal_proofs/StiefelProjector.lean (Chyren import quarantine: imports/chyren_2026-12-01)
Adjudication: compiler PASS against the canon pin (leanprover/lean4:v4.33.0-rc1, Mathlib 5eec30bc); axiom audit CLEAN (2/2 declarations printed; axioms within {propext, Classical.choice, Quot.sound}; no sorry).
-/

/-
# The Dirac Projection: Stiefel frame projector norm as a Dirac inner product

Machine-checked statement behind the folio claim

    χ(Φ) = √⟪P_m Φ, Φ⟫

where `P_m` is the orthogonal projector onto the m-frame subspace of a real
Hilbert space. The content is that the chiral invariant, defined as the *norm of
the projected state*, coincides with the square root of the *Dirac expectation
value* of the projector — i.e. ‖P Φ‖ = √⟪P Φ, Φ⟫.

The proof is exactly the argument stated in the folio: `P` is self-adjoint and
idempotent, hence ⟪P Φ, P Φ⟫ = ⟪P Φ, Φ⟫, and the result follows by taking
square roots of a nonnegative quantity.

Provenance: this replaces a `sorry`-stubbed statement that the published folio
(Zenodo 10.5281/zenodo.21384459) nevertheless described as "formalized ... with
zero sorry". The claim is now discharged rather than the claim weakened.
Verify with the `#print axioms` lines at the foot of this file: the expected
trust base is exactly [propext, Classical.choice, Quot.sound]. Any `sorryAx`
appearing there means this file is lying.
-/
import Mathlib.Analysis.InnerProductSpace.Projection.Basic

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- **Stiefel projector norm = square root of the Dirac expectation value.**

For an orthogonal projector `P` onto a subspace `K` of a real inner product
space, the norm of the projected state equals the square root of the inner
product of the projected state with the original state:
`‖P Φ‖ = √⟪P Φ, Φ⟫`.

This is the formal content of the identity `χ(Φ) = ⟪Φ|P_m|Φ⟫^{1/2}`. Note the
normalisation `‖Φ‖ = 1` is *not* required for this identity — it holds for every
`Φ`; normalisation only fixes the interpretation of χ as a fraction in `[0,1]`,
which is the separate lemma `stiefel_projector_norm_le_one` below. -/
theorem stiefel_projector_norm (K : Submodule ℝ E) [K.HasOrthogonalProjection] (Φ : E) :
    ‖K.orthogonalProjection Φ‖ = Real.sqrt (inner ℝ ((K.orthogonalProjection Φ : E)) Φ) := by
  have key : inner ℝ ((K.orthogonalProjection Φ : E)) Φ = ‖K.orthogonalProjection Φ‖ ^ 2 := by
    -- ⟪PΦ, Φ⟫ = ⟪Φ, PΦ⟫ (real inner product is symmetric)
    rw [real_inner_comm]
    -- self-adjointness + idempotence: ⟪Φ, PΦ⟫ = ⟪PΦ, PΦ⟫
    rw [← K.inner_orthogonalProjection_eq_of_mem_right (K.orthogonalProjection Φ) Φ]
    -- ⟪PΦ, PΦ⟫ = ‖PΦ‖²
    rw [← real_inner_self_eq_norm_sq]
  rw [key, Real.sqrt_sq (norm_nonneg _)]

/-- The chiral invariant is bounded above by 1 on normalised states:
`χ(Φ) = ‖P Φ‖ ≤ ‖Φ‖ = 1`. Ties the identity to the folio's use of χ as the
fraction of the state lying in the stable m-frame subspace. -/
theorem stiefel_projector_norm_le_one (K : Submodule ℝ E) [K.HasOrthogonalProjection]
    (Φ : E) (hΦ : ‖Φ‖ = 1) : ‖K.orthogonalProjection Φ‖ ≤ 1 := by
  have := K.norm_orthogonalProjection_apply_le (v := Φ)
  rwa [hΦ] at this

-- Truth signal. Expected: [propext, Classical.choice, Quot.sound] for both.
-- `sorryAx` here would mean the folio's "zero sorry" claim is false again.
#print axioms stiefel_projector_norm
#print axioms stiefel_projector_norm_le_one
