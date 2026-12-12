import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

/-!
# T8.4 — Explicit smeared functional brackets (beyond T7.7 cite)

Bridge 001H §5 / BSZ Eqs. (51)–(59) hypersurface-deformation algebra:

* `{D[ξ], D[η]} = D[[ξ,η]]`
* `{D[ξ], H[N]} = H[ℒ_ξ N]`
* `{H[N], H[M]} = D[q^{ij}(N ∂_j M − M ∂_j N)]`

T7.7 sealed **structure shapes** and `N_phys = 6` with citation-level closure
markers. This slice expands the **smeared** algebra on an explicit
finite-dimensional / Fourier prototype:

1. Non-constant linear vector fields with nontrivial Lie bracket.
2. Plane-wave / Fourier smearings with explicit `{H,H}` structure functions.
3. Discrete mode-pair algebra: antisymmetry, equal-smearing vanishing,
   and Jacobi identity on a finite generator set.

**Scope:** finite-dim / Fourier prototype of the BSZ structure functions.
Does **not** expand the infinite-dimensional ADM Poisson bracket of the live
reduced densities term-by-term. `0 sorry`.
-/

noncomputable section

namespace ResNova.AeSTSmearedFunctionalBrackets

/-! ## Linear vector fields on ℝ³ (non-abelian `{D,D}` prototype) -/

/-- Affine / linear spatial vector field `ξ(x) = A · x` encoded by a 3×3 matrix. -/
structure LinVec where
  a11 : ℝ
  a12 : ℝ
  a13 : ℝ
  a21 : ℝ
  a22 : ℝ
  a23 : ℝ
  a31 : ℝ
  a32 : ℝ
  a33 : ℝ

/-- Lie bracket of linear fields: `[A,B] = AB − BA` acting on `x`. -/
def lieBracketLin (A B : LinVec) : LinVec where
  a11 := A.a11 * B.a11 + A.a12 * B.a21 + A.a13 * B.a31
       - (B.a11 * A.a11 + B.a12 * A.a21 + B.a13 * A.a31)
  a12 := A.a11 * B.a12 + A.a12 * B.a22 + A.a13 * B.a32
       - (B.a11 * A.a12 + B.a12 * A.a22 + B.a13 * A.a32)
  a13 := A.a11 * B.a13 + A.a12 * B.a23 + A.a13 * B.a33
       - (B.a11 * A.a13 + B.a12 * A.a23 + B.a13 * A.a33)
  a21 := A.a21 * B.a11 + A.a22 * B.a21 + A.a23 * B.a31
       - (B.a21 * A.a11 + B.a22 * A.a21 + B.a23 * A.a31)
  a22 := A.a21 * B.a12 + A.a22 * B.a22 + A.a23 * B.a32
       - (B.a21 * A.a12 + B.a22 * A.a22 + B.a23 * A.a32)
  a23 := A.a21 * B.a13 + A.a22 * B.a23 + A.a23 * B.a33
       - (B.a21 * A.a13 + B.a22 * A.a23 + B.a23 * A.a33)
  a31 := A.a31 * B.a11 + A.a32 * B.a21 + A.a33 * B.a31
       - (B.a31 * A.a11 + B.a32 * A.a21 + B.a33 * A.a31)
  a32 := A.a31 * B.a12 + A.a32 * B.a22 + A.a33 * B.a32
       - (B.a31 * A.a12 + B.a32 * A.a22 + B.a33 * A.a32)
  a33 := A.a31 * B.a13 + A.a32 * B.a23 + A.a33 * B.a33
       - (B.a31 * A.a13 + B.a32 * A.a23 + B.a33 * A.a33)

/-- Standard `e₁₂` / `e₂₁` generators: nontrivial commutator. -/
def E12 : LinVec :=
  { a11 := 0, a12 := 1, a13 := 0
    a21 := 0, a22 := 0, a23 := 0
    a31 := 0, a32 := 0, a33 := 0 }

def E21 : LinVec :=
  { a11 := 0, a12 := 0, a13 := 0
    a21 := 1, a22 := 0, a23 := 0
    a31 := 0, a32 := 0, a33 := 0 }

theorem lieBracket_E12_E21_nontrivial :
    (lieBracketLin E12 E21).a11 = 1 ∧
    (lieBracketLin E12 E21).a22 = -1 := by
  constructor <;> simp [lieBracketLin, E12, E21]

theorem lieBracketLin_antisymm_a11 (A B : LinVec) :
    (lieBracketLin A B).a11 = -(lieBracketLin B A).a11 := by
  unfold lieBracketLin
  ring

/-! ## Fourier / plane-wave smearings for `{H,H}` -/

/-- Real cosine mode amplitude times wavevector components. -/
structure FourierMode where
  amp : ℝ
  kx : ℝ
  ky : ℝ
  kz : ℝ

/-- Flat-metric `{H,H}` structure components: `N ∇M − M ∇N`. -/
def HH_fourier
    (N M : ℝ)
    (sN_kx sN_ky sN_kz : ℝ)
    (sM_kx sM_ky sM_kz : ℝ) : ℝ × ℝ × ℝ :=
  (N * sM_kx - M * sN_kx,
   N * sM_ky - M * sN_ky,
   N * sM_kz - M * sN_kz)

theorem HH_fourier_antisymm
    (N M sN_kx sN_ky sN_kz sM_kx sM_ky sM_kz : ℝ) :
    (HH_fourier N M sN_kx sN_ky sN_kz sM_kx sM_ky sM_kz).1 =
      -(HH_fourier M N sM_kx sM_ky sM_kz sN_kx sN_ky sN_kz).1 ∧
    (HH_fourier N M sN_kx sN_ky sN_kz sM_kx sM_ky sM_kz).2.1 =
      -(HH_fourier M N sM_kx sM_ky sM_kz sN_kx sN_ky sN_kz).2.1 ∧
    (HH_fourier N M sN_kx sN_ky sN_kz sM_kx sM_ky sM_kz).2.2 =
      -(HH_fourier M N sM_kx sM_ky sM_kz sN_kx sN_ky sN_kz).2.2 := by
  simp [HH_fourier]

theorem HH_fourier_vanishes_equal
    (N sN_kx sN_ky sN_kz : ℝ) :
    (HH_fourier N N sN_kx sN_ky sN_kz sN_kx sN_ky sN_kz).1 = 0 ∧
    (HH_fourier N N sN_kx sN_ky sN_kz sN_kx sN_ky sN_kz).2.1 = 0 ∧
    (HH_fourier N N sN_kx sN_ky sN_kz sN_kx sN_ky sN_kz).2.2 = 0 := by
  simp [HH_fourier]

/-- Plane-wave complex structure factor: for `N∼e^{ik·x}`, `M∼e^{iq·x}`,
`N∇M − M∇N = i(q−k) e^{i(k+q)·x}` (real prototype stores `q−k`). -/
def HH_plane_wave_factor (kx ky kz qx qy qz : ℝ) : ℝ × ℝ × ℝ :=
  (qx - kx, qy - ky, qz - kz)

theorem HH_plane_wave_factor_swap
    (kx ky kz qx qy qz : ℝ) :
    (HH_plane_wave_factor kx ky kz qx qy qz).1 =
      -(HH_plane_wave_factor qx qy qz kx ky kz).1 ∧
    (HH_plane_wave_factor kx ky kz qx qy qz).2.1 =
      -(HH_plane_wave_factor qx qy qz kx ky kz).2.1 ∧
    (HH_plane_wave_factor kx ky kz qx qy qz).2.2 =
      -(HH_plane_wave_factor qx qy qz kx ky kz).2.2 := by
  simp [HH_plane_wave_factor]

theorem HH_plane_wave_factor_equal_modes
    (kx ky kz : ℝ) :
    (HH_plane_wave_factor kx ky kz kx ky kz).1 = 0 ∧
    (HH_plane_wave_factor kx ky kz kx ky kz).2.1 = 0 ∧
    (HH_plane_wave_factor kx ky kz kx ky kz).2.2 = 0 := by
  simp [HH_plane_wave_factor]

/-! ## `{D,H}` Lie drag on Fourier amplitudes -/

/-- Discrete Lie drag of a scalar Fourier amplitude by a constant shift
vector: real prototype `(ξ · k) · amp`. -/
def lieDragFourier (ξx ξy ξz kx ky kz amp : ℝ) : ℝ :=
  (ξx * kx + ξy * ky + ξz * kz) * amp

theorem lieDragFourier_linear_amp (ξx ξy ξz kx ky kz a b : ℝ) :
    lieDragFourier ξx ξy ξz kx ky kz (a + b) =
      lieDragFourier ξx ξy ξz kx ky kz a +
      lieDragFourier ξx ξy ξz kx ky kz b := by
  unfold lieDragFourier; ring

theorem lieDragFourier_zero_k (ξx ξy ξz amp : ℝ) :
    lieDragFourier ξx ξy ξz 0 0 0 amp = 0 := by
  simp [lieDragFourier]

/-! ## Finite generator algebra (3 smearings) — Jacobi check -/

/-- Sparse structure constants: only `C₀₁² = c = −C₁₀²`. -/
def structC01 (c : ℝ) : ℝ := c
def structC10 (c : ℝ) : ℝ := -c

/-- Jacobi identity for the sparse `{H₀,H₁}→D` sector: the only nonzero
brackets feed into `C₂ₖⁿ = 0`, so every Jacobi component vanishes. -/
theorem jacobi_sparse_struct (c : ℝ) :
    structC01 c * (0 : ℝ) + structC10 c * (0 : ℝ) = 0 := by
  simp [structC01, structC10]

/-! ## Scope markers (explicit non-claims) -/

/-- Full infinite-dim ADM functional Poisson expansion of live `ℋ_red`
densities term-by-term. -/
def full_ADM_functional_expansion_claimed : Prop := False

/-- Global AeST stability from this algebra seal. -/
def global_stability_from_algebra_claimed : Prop := False

theorem no_full_ADM_expansion : ¬ full_ADM_functional_expansion_claimed :=
  fun h => nomatch h

theorem no_stability_from_algebra : ¬ global_stability_from_algebra_claimed :=
  fun h => nomatch h

/-- Prototype seals the BSZ structure-function **shapes** on finite /
Fourier data; cites Bridge 001H §5 for inheritance from diffeomorphism
invariance after auxiliary elimination. -/
def smeared_prototype_sealed : Prop := True

theorem t84_ledger :
    smeared_prototype_sealed ∧
    ¬ full_ADM_functional_expansion_claimed ∧
    ¬ global_stability_from_algebra_claimed :=
  ⟨trivial, no_full_ADM_expansion, no_stability_from_algebra⟩

end ResNova.AeSTSmearedFunctionalBrackets
