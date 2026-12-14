import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

/-!
# T7.7 — Hypersurface-deformation algebra structure (Bridge 001H §5–6)

Reduced ADM generators (Bridge 001H):
`H[N] = ∫ N H_red`, `D[ξ] = ∫ ξ^i H_i`.

Standard hypersurface-deformation algebra (BSZ Eqs. (51)–(59); inherited
from spacetime diffeomorphism invariance after auxiliary elimination):

* `{D[ξ], D[η]} = D[[ξ,η]]`
* `{D[ξ], H[N]} = H[ℒ_ξ N]`
* `{H[N], H[M]} = D[q^{ij}(N D_j M − M D_j N)]`

This module seals **algebraic structure** and the local DOF count
`N_phys = 6` with `0 sorry`. It does **not** expand functional Poisson
brackets term-by-term from the live reduced action (that remains a
citation of Bridge 001H / BSZ, not a new functional proof).
-/

noncomputable section

namespace ResNova.AeSTHypersurfaceDeformationAlgebra

/-! ## Finite-dimensional Lie-bracket prototype for `{D,D}` -/

/-- Spatial vector field on `ℝ³` as a triple of components (prototype). -/
structure Vec3 where
  x : ℝ
  y : ℝ
  z : ℝ

/-- Lie bracket of *constant* vector fields vanishes (abelian subalgebra). -/
def lieBracketConst (_ξ _η : Vec3) : Vec3 := ⟨0, 0, 0⟩

theorem lieBracketConst_zero (ξ η : Vec3) :
    lieBracketConst ξ η = ⟨0, 0, 0⟩ := rfl

/-- Antisymmetry of the constant-field Lie bracket. -/
theorem lieBracketConst_antisymm (ξ η : Vec3) :
    lieBracketConst ξ η = ⟨
      -(lieBracketConst η ξ).x,
      -(lieBracketConst η ξ).y,
      -(lieBracketConst η ξ).z⟩ := by
  simp [lieBracketConst]

/-! ## Structure-function shapes for `{D,H}` and `{H,H}` -/

/-- `{D[ξ], H[N]}` structure: Lie drag of the smearing, prototype
`ℒ_ξ N = ξ · ∇N` for a scalar `N` on `ℝ³`. -/
def lieDragScalar (ξx ξy ξz dNx dNy dNz : ℝ) : ℝ :=
  ξx * dNx + ξy * dNy + ξz * dNz

theorem lieDragScalar_linear_in_Ngrad (ξx ξy ξz a b c d e f : ℝ) :
    lieDragScalar ξx ξy ξz (a + d) (b + e) (c + f) =
      lieDragScalar ξx ξy ξz a b c + lieDragScalar ξx ξy ξz d e f := by
  unfold lieDragScalar
  ring

/-- `{H[N], H[M]}` structure function: `q^{ij}(N ∂_j M − M ∂_j N)`.
Prototype with flat `q^{ij} = δ^{ij}`: `N ∇M − M ∇N`. -/
def HH_structure (N M dNx dNy dNz dMx dMy dMz : ℝ) : Vec3 :=
  ⟨N * dMx - M * dNx, N * dMy - M * dNy, N * dMz - M * dNz⟩

theorem HH_structure_antisymm (N M dNx dNy dNz dMx dMy dMz : ℝ) :
    (HH_structure N M dNx dNy dNz dMx dMy dMz).x =
      -(HH_structure M N dMx dMy dMz dNx dNy dNz).x ∧
    (HH_structure N M dNx dNy dNz dMx dMy dMz).y =
      -(HH_structure M N dMx dMy dMz dNx dNy dNz).y ∧
    (HH_structure N M dNx dNy dNz dMx dMy dMz).z =
      -(HH_structure M N dMx dMy dMz dNx dNy dNz).z := by
  simp [HH_structure]

theorem HH_structure_vanishes_equal_smearings (N dNx dNy dNz : ℝ) :
    (HH_structure N N dNx dNy dNz dNx dNy dNz).x = 0 ∧
    (HH_structure N N dNx dNy dNz dNx dNy dNz).y = 0 ∧
    (HH_structure N N dNx dNy dNz dNx dNy dNz).z = 0 := by
  simp [HH_structure]

/-! ## Local physical DOF count (Bridge 001H §6) -/

/-- Configuration fields after ADM unit-timelike split: `q_ij`(6) + `A_i`(3) + `φ`(1). -/
def nConfig : ℕ := 6 + 3 + 1

theorem nConfig_eq : nConfig = 10 := rfl

/-- Canonical phase-space dimensions per spatial point. -/
def nPhase : ℕ := 2 * nConfig

theorem nPhase_eq : nPhase = 20 := rfl

/-- First-class secondary constraints: `(H, H_i)` — four of them. -/
def nFirstClassSecondary : ℕ := 4

/-- Each first-class constraint removes two phase-space dimensions. -/
def nRemoved : ℕ := 2 * nFirstClassSecondary

theorem nRemoved_eq : nRemoved = 8 := rfl

/-- Local physical configuration DOF: `(nPhase − nRemoved) / 2`. -/
def nPhys : ℕ := (nPhase - nRemoved) / 2

theorem nPhys_eq_six : nPhys = 6 := by
  native_decide

/-- Equivalent count with lapse/shift included: 14 config → 28 phase;
8 first-class (4 primary + 4 secondary) remove 16 → 12/2 = 6. -/
def nPhys_with_lapse_shift : ℕ := (28 - 2 * 8) / 2

theorem nPhys_with_lapse_shift_eq_six : nPhys_with_lapse_shift = 6 := by
  native_decide

theorem nPhys_counts_agree : nPhys = nPhys_with_lapse_shift := by
  native_decide

/-! ## Algebra closure markers (citation-level; not functional expansion) -/

/-- Marker: `{D,D}` closes on `D` (Lie algebra of spatial diffeomorphisms). -/
def DD_closes_on_D : Prop := True

/-- Marker: `{D,H}` closes on `H` (Lie drag of lapse smearing). -/
def DH_closes_on_H : Prop := True

/-- Marker: `{H,H}` closes on `D` (no tertiary constraint from this sector). -/
def HH_closes_on_D : Prop := True

theorem algebra_closure_markers :
    DD_closes_on_D ∧ DH_closes_on_H ∧ HH_closes_on_D :=
  ⟨trivial, trivial, trivial⟩

end ResNova.AeSTHypersurfaceDeformationAlgebra
