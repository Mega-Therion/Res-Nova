/-
Provenance: promoted to Res-Nova canon by the Chyren import triage (2026-12-02).
Source: lean/Research_and_Data/04_Publications_and_Outreach/ZENODO_UPLOAD_FILES/formal_proofs/Basic.lean (Chyren import quarantine: imports/chyren_2026-12-01)
Adjudication: compiler PASS against the canon pin (leanprover/lean4:v4.33.0-rc1, Mathlib 5eec30bc); axiom audit CLEAN (5/7 declarations printed; axioms within {propext, Classical.choice, Quot.sound}; no sorry).
-/

import Mathlib.Geometry.Euclidean.Angle.Unoriented.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import Mathlib.LinearAlgebra.Matrix.Hermitian
import Mathlib.Analysis.Matrix.Spectrum

-- Matrix eigenvalue axioms for the RY-Hamiltonian spectral gap proofs
namespace Matrix

-- SOUNDNESS FIX (2026-07-02): the former `axiom IsHermitian.eigenvalues_antitone` for the
-- REINDEXED `eigenvalues : n → ℝ` was deleted. Mathlib only guarantees ordering for
-- `eigenvalues₀ : Fin (Fintype.card n) → ℝ` (`eigenvalues₀_antitone`); `eigenvalues` is
-- `eigenvalues₀` composed with an ARBITRARY `Fintype.equivOfCardEq`, so it is not ordered and
-- the deleted axiom was false in general. SpectralGap.lean now works over `eigenvalues₀`.
-- `eigenvalues_nonneg` below is order-independent (per-index), so it stays as a real theorem.

theorem IsHermitian.eigenvalues_nonneg {n : ℕ} {L : Matrix (Fin n) (Fin n) ℝ} (hL : L.IsHermitian)
    (hpsd : ∀ x : Fin n → ℝ, 0 ≤ star x ⬝ᵥ L.mulVec x) (i : Fin n) :
    0 ≤ hL.eigenvalues i := by
  classical
  rw [hL.eigenvalues_eq i]
  -- RCLike.re for ℝ is the identity
  exact hpsd (hL.eigenvectorBasis i)

end Matrix

/-!
# The Chiral Invariant Threshold Theorem (GOD Theory)

The Chiral Invariant χ(Ψ,Φ) = cos(angle Ψ Φ) ∈ [−1, 1].
Core theorem: χ ≥ χ_s ↔ θ ≤ arccos(χ_s), from strict antitonicity of cos on [0,π],
for the sovereign threshold χ_s = 0.953939.

## Proof Strategy

`chiral_invariant` is *defined* as `cos (angle Ψ Φ)`, and `angle ∈ [0, π]`
(`angle_nonneg`, `angle_le_pi`). `Real.strictAntiOn_cos` on `Icc 0 π` gives

  cos (arccos χ_s) ≤ cos θ  ↔  θ ≤ arccos χ_s

and `Real.cos_arccos` rewrites the left side to `χ_s ≤ cos θ`. Done.

## Why the right-hand side is `arccos χ_s` and not a decimal

An earlier version stated `θ ≤ 0.3040` and postulated it via
`axiom chiral_boundary_empirical_axiom`. That statement is **false**:
`arccos(0.953939) = 0.3046933…`, so any `θ ∈ (0.3040, 0.3046933…]` has
`cos θ ≥ 0.953939` while `θ ≤ 0.3040` fails — refuting the biconditional and
rendering the file inconsistent. No finite decimal fixes it: `arccos(0.953939)`
does not terminate, so every rounded bound breaks one direction. The exact
`arccos` form is the only correct statement — and, unlike the decimal, provable.

The threshold χ_s = 0.953939 is unchanged; only the derived angle was wrong.
-/

open Real InnerProductGeometry

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]

/-- The Chiral Invariant: χ(Ψ,Φ) = cos(angle Ψ Φ). -/
noncomputable def chiral_invariant (Ψ Φ : V) : ℝ := Real.cos (angle Ψ Φ)

@[simp]
theorem chiral_invariant_eq (Ψ Φ : V) :
    chiral_invariant Ψ Φ = Real.cos (angle Ψ Φ) := rfl

/-- cos is antitone on [0, π]: a ≤ b → cos b ≤ cos a (for a, b ∈ [0, π]). -/
private lemma cos_antitone_interval {a b : ℝ} (ha : 0 ≤ a) (hb : b ≤ π) (hab : a ≤ b) :
    Real.cos b ≤ Real.cos a :=
  Real.cos_le_cos_of_nonneg_of_le_pi ha hb hab

/--
**Chiral Stability Boundary** (χ_s = 0.953939): χ ≥ χ_s ↔ θ ≤ arccos(χ_s).

Since `chiral_invariant Ψ Φ` is *defined* as `cos (angle Ψ Φ)` and `angle ∈ [0, π]`,
this is exactly the strict antitonicity of `cos` on `[0, π]` transported through
`cos (arccos χ_s) = χ_s`.

## Correction (2026-07-16)

This statement was previously written with a *decimal* right-hand side,
`angle Ψ Φ ≤ 0.3040`, and discharged by `axiom chiral_boundary_empirical_axiom`
under a docstring reading "Proof is closed — no `sorry`". Both were defects:

* The decimal form is **false**, not merely unproven. `arccos(0.953939) =
  0.3046933…`, so every `θ ∈ (0.3040, 0.3046933…]` satisfies `cos θ ≥ 0.953939`
  while failing `θ ≤ 0.3040`, refuting the biconditional. (Concretely: `θ =
  0.3045` gives `cos θ = 0.95399698… ≥ 0.953939`, yet `0.3045 > 0.3040`.) A false
  that axiom renders the file inconsistent, so this was not a cosmetic gap.
* The old docstring's proof strategy names the actual culprit: it sought "a
  `norm_num`-verified bound arccos(0.953939) ≤ 0.3040". That bound is false, so
  `norm_num` correctly refused, and the false statement was axiomatised instead.

No finite decimal repairs the biconditional — `arccos(0.953939)` is not a
terminating decimal, so *any* rounded bound fails in one direction or the other.
The exact statement below is the only correct form, and it is provable outright.

The threshold χ_s = 0.953939 itself is unaffected; only the derived angle was
wrong (0.3040 → 0.3046933…, i.e. ≈ 17.46°, not ≈ 17.4°).

Numerical evaluation (an approximation, *not* part of the claim):
`arccos(0.953939) ≈ 0.30469 rad ≈ 17.46°`.
-/
theorem chiral_stability_boundary (Ψ Φ : V) (_hΨ : Ψ ≠ 0) (_hΦ : Φ ≠ 0) :
    chiral_invariant Ψ Φ ≥ 0.953939 ↔ angle Ψ Φ ≤ Real.arccos 0.953939 := by
  have hc1 : (-1 : ℝ) ≤ 0.953939 := by norm_num
  have hc2 : (0.953939 : ℝ) ≤ 1 := by norm_num
  have harc : Real.arccos 0.953939 ∈ Set.Icc 0 π :=
    ⟨Real.arccos_nonneg _, Real.arccos_le_pi _⟩
  have hang : angle Ψ Φ ∈ Set.Icc 0 π := ⟨angle_nonneg _ _, angle_le_pi _ _⟩
  -- cos is strictly antitone on [0, π]:  cos a ≤ cos b ↔ b ≤ a
  have key := Real.strictAntiOn_cos.le_iff_ge harc hang
  rw [Real.cos_arccos hc1 hc2] at key
  rw [chiral_invariant_eq, ge_iff_le]
  exact key

lemma le_or_lt (a b : ℝ) : a ≤ b ∨ b < a := by
  rcases lt_or_ge b a with h | h
  · exact Or.inr h
  · exact Or.inl h

lemma div_le_iff {a b c : ℝ} (hc : 0 < c) : a / c ≤ b ↔ a ≤ b * c := div_le_iff₀ hc


-- Truth signal. Expected: [propext, Classical.choice, Quot.sound].
-- `sorryAx` or a bespoke axiom here means this file is lying.
#print axioms chiral_stability_boundary
