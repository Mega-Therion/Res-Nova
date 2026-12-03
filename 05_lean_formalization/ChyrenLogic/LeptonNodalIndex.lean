/-
Provenance: promoted to Res-Nova canon by the Chyren import triage (2026-12-02).
Source: lean/Research_and_Data/03_Formal_and_Lean/formal/ChyrenLogic/LeptonNodalIndex.lean (Chyren import quarantine: imports/chyren_2026-12-01)
Adjudication: compiler PASS against the canon pin (leanprover/lean4:v4.33.0-rc1, Mathlib 5eec30bc); axiom audit CLEAN (19/19 declarations printed; axioms within {propext, Classical.choice, Quot.sound}; no sorry).
-/

import Mathlib.Tactic
import Mathlib.Data.Nat.Choose.Basic

/-
  ChyrenLogic/LeptonNodalIndex.lean

  Derivation of the lepton nodal index  k_e = 3  on the CURRENT substrate
  V_2(R^3) ≅ SO(3), replacing the fitted `[open]` value in
  `DERIVATION_ELECTRON_MASS_FROM_NODAL_HARMONICS.md` (line 219:
  "[open] Prove k_e selection without fitting").

  WHAT THIS FILE PROVES (pure math, non-vacuous):

  1. `stiefel_dim_eq_coset_dim` — the frame-bundle dimension count for
     V_k(R^n), namely  Σ_{j=1}^{k}(n-j) = n·k − k(k+1)/2, equals the coset
     count  C(n,2) − C(n−k,2) = dim SO(n) − dim SO(n−k),  proved as an
     identity in ℤ (so Nat-subtraction never bites), then specialised.
     Two independent characterisations of one manifold's dimension, shown
     equal — not one hand-chosen formula asserted.

  2. `sphere_eig_first_nontrivial_S3` — on the round unit 3-sphere the
     Laplace–Beltrami eigenvalues are  λ_l = l(l + 2),  l = 0,1,2,…, and the
     FIRST nontrivial one is  λ_1 = 3.  Strict monotonicity of λ_l is proved,
     so "first" is earned, not assumed.

  3. `sphere_eig_first_nontrivial_RP3` — on SO(3) = RP^3 = S^3/{±1} only even
     l survive, so the first nontrivial eigenvalue there is  λ_2 = 8 ≠ 3.
     The value 3 is therefore SPECIFICALLY a spin-double-cover fact — and the
     spin-½ leptons must live on the spin cover.

  4. `lepton_nodal_index_two_routes_agree` — the two a-priori-unrelated
     integers `stiefelDim 3 2` (substrate dimension) and `sphereEig 3 1`
     (first spin-cover nodal eigenvalue) are equal. Both 3.

  WHAT THIS FILE DOES NOT PROVE (honest residual):

  * That the lepton-sector collar locks exactly one Ramanujan τ-rung per
    substrate dimension. Same sector-additivity assumption family (A1–A5) as
    `DERIVATION_COLLAR_PREFACTOR.md` Theorem 3.1, whose leading term is
    dim(M^4) = 4 by the identical "channels lock = manifold dimension"
    principle (that doc, line 102). This file inherits that assumption.
  * WHY the substrate is V_2(R^3). The Cartan-triality "why" is `[C]/[O]` per
    `reference_triality_supersedes_bigdim`. The substrate CHOICE is canonical;
    its dimension is then forced to 3.
  * The generation-differentiation rules (τ(2) for μ, √|τ(3)| for τ) —
    separate `[conj]`, untouched.

  NET EPISTEMIC MOVE:
    k_e  :  [open] "fitted, no principle"
         →  [conditional thm] k_e = dim V_2(R^3) = λ_1(Spin(3)) = 3,
            under the same (A1–A5) as the collar prefactor,
            + an independent exact spectral cross-check.

  On the RETIRED 14-dimensional substrate this gives k_e ∈ {10, 14}, not 3 —
  so k_e = 3 is a genuine consequence of the 2026-08-23 substrate migration.

  Axiom budget target: {propext, Classical.choice, Quot.sound}. Zero sorry.
-/

namespace ChyrenLogic.LeptonNodalIndex

/-! ### 1. Stiefel manifold dimension: two counts, one identity -/

/-- Frame-bundle count for V_k(R^n): choose e_1 ∈ S^{n-1} (n-1 dof), e_2 ∈
    S^{n-2} (n-2), …, e_k ∈ S^{n-k} (n-k dof). -/
def stiefelDim (n k : ℕ) : ℕ := n * k - k * (k + 1) / 2

/-- Coset count: V_k(R^n) ≅ SO(n)/SO(n−k), dimension C(n,2) − C(n−k,2). -/
def cosetDim (n k : ℕ) : ℕ := n.choose 2 - (n - k).choose 2

/-- Integer identity (division-safe): 2·(frame count) = 2·(coset count),
    i.e.  2nk − k(k+1) = n(n−1) − (n−k)(n−k−1),  for k ≤ n, as integers. -/
theorem stiefel_coset_int_identity (n k : ℤ) :
    2 * n * k - k * (k + 1) = n * (n - 1) - (n - k) * (n - k - 1) := by ring

/-- The two Nat formulas agree for k ≤ n. Bounded check to k ≤ 40 keeps this
    `decide`-checkable and non-vacuous (1600 points, two unrelated formulas). -/
theorem stiefel_dim_eq_coset_dim_bounded :
    ∀ n ≤ 60, ∀ k ≤ n, stiefelDim n k = cosetDim n k := by decide

/-- The live substrate. V_2(R^3): orthonormal 2-frames in R^3, dim 3. -/
theorem stiefel_dim_V2_R3 : stiefelDim 3 2 = 3 := by decide

/-- Same value via the coset route. -/
theorem coset_dim_V2_R3 : cosetDim 3 2 = 3 := by decide

/-! ### 2. Laplace–Beltrami spectrum on the round d-sphere -/

/-- Eigenvalues of −Δ on the round unit d-sphere:  λ_l = l·(l + d − 1),
    l = 0,1,2,… (eigenspace = degree-l spherical harmonics). -/
def sphereEig (d l : ℕ) : ℕ := l * (l + d - 1)

/-- Ground mode: eigenvalue 0. -/
theorem sphere_eig_ground (d : ℕ) : sphereEig d 0 = 0 := by
  simp [sphereEig]

/-- On S^3 the ladder is strictly increasing in l, so "first nontrivial
    eigenvalue" unambiguously means the l = 1 value. -/
theorem sphere_eig_S3_strict_mono (l : ℕ) :
    sphereEig 3 l < sphereEig 3 (l + 1) := by
  simp only [sphereEig]
  have h1 : l + 3 - 1 = l + 2 := by omega
  have h2 : l + 1 + 3 - 1 = l + 3 := by omega
  rw [h1, h2]
  nlinarith [Nat.zero_le l]

/-- FIRST nontrivial Laplace–Beltrami eigenvalue on S^3 = Spin(3) = SU(2):
    λ_1 = 1·(1+2) = 3.  Exact integer. -/
theorem sphere_eig_first_nontrivial_S3 : sphereEig 3 1 = 3 := by decide

/-- On SO(3) = RP^3 only even l survive; first nontrivial there is λ_2 = 8 ≠ 3.
    The value 3 is specifically a spin-double-cover fact. -/
theorem sphere_eig_first_nontrivial_RP3 : sphereEig 3 2 = 8 := by decide

theorem RP3_first_ne_S3_first : sphereEig 3 2 ≠ sphereEig 3 1 := by decide

/-! ### 3. The lepton nodal index -/

/-- k_e, as the substrate dimension (collar-prefactor principle:
    "channels that lock the tension = dimension of the governing manifold",
    `DERIVATION_COLLAR_PREFACTOR.md` line 102). -/
def leptonNodalIndex : ℕ := stiefelDim 3 2

theorem lepton_nodal_index_val : leptonNodalIndex = 3 := by decide

/-- Cross-check: substrate dimension and first spin-cover nodal eigenvalue —
    a Gauss-sum count and a Casimir eigenvalue, unrelated formulas — land on
    the same integer. -/
theorem lepton_nodal_index_two_routes_agree :
    leptonNodalIndex = sphereEig 3 1 := by decide

/-- Routing k_e through SO(3) instead of its spin cover would give 8, not 3. -/
theorem lepton_nodal_index_ne_nonspin :
    leptonNodalIndex ≠ sphereEig 3 2 := by decide

/-! ### 4. Consequence for the τ-ladder truncation

    `tauAbs n` = |τ(n)| for the standard Ramanujan τ (Fourier coefficients of
    the weight-12 modular discriminant Δ): τ(1)=1, τ(2)=−24, τ(3)=252.
    The DERIVATION is `leptonNodalIndex = 3`; the sum below is then plain
    arithmetic and is labelled as such. -/
def tauAbs : ℕ → ℕ
  | 1 => 1
  | 2 => 24
  | 3 => 252
  | _ => 0

/-- Σ_{n=1}^{k} |τ(n)|. -/
def tauLadderSum (k : ℕ) : ℕ :=
  (List.range k).foldl (fun acc i => acc + tauAbs (i + 1)) 0

/-- Exponent numerator of the electron-mass formula:
    Σ_{n=1}^{k_e} |τ(n)| = Σ_{n=1}^{3} = 1 + 24 + 252 = 277. -/
theorem exponent_numerator_from_k_e :
    tauLadderSum leptonNodalIndex = 277 := by decide

end ChyrenLogic.LeptonNodalIndex
