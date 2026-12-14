import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.NormNum

/-!
# T18.4 — Linearized Hamiltonian constraint identity `[D]`

Source: radial-constraint integrability script.
With `Π = P_χ/(16πG)`, `div Π⃗ = -P_α/(16πG) - Q₀ Π`,
`Φ = P_α/(4k²)`, `grav = 4k² Φ/(16πG)`,

`H_lin := Q₀ Π + div Π⃗ + grav = 0`.

**Physical ontology (R14):** `H_lin` is the linearized ADM Hamiltonian
(scalar) constraint on the AeST+GR sector in Fourier space. `P_α, P_χ`
are live canonical momenta; `Π` is the densitized ADM scalar momentum
crosswalk; `Φ` is the Newtonian gauge scalar. Regime: linear order,
longitudinal vector momentum chosen so the momentum constraint holds
with `Π^{ij}=0`. Observable: on-shell vanishing of the scalar constraint
for the reconstructed chart.

`0 sorry`. ¬full nonlinear constraint algebra. ¬FLRW quadratic H.
-/

noncomputable section

namespace ResNova.AeSTLinearizedHamiltonianConstraint

def Pi_adm (Pchi sixteenPiG : ℝ) : ℝ := Pchi / sixteenPiG
def divPi (Palpha sixteenPiG Q0 Pi : ℝ) : ℝ :=
  -Palpha / sixteenPiG - Q0 * Pi
def Phi (Palpha k : ℝ) : ℝ := Palpha / (4 * k ^ 2)
def grav (k PhiVal sixteenPiG : ℝ) : ℝ :=
  4 * k ^ 2 * PhiVal / sixteenPiG
def Hlin (Q0 Pi divPiVal gravVal : ℝ) : ℝ :=
  Q0 * Pi + divPiVal + gravVal

theorem Hlin_vanishes
    (Pchi Palpha Q0 k sixteenPiG : ℝ)
    (hG : sixteenPiG ≠ 0) (hk : k ≠ 0) :
    Hlin Q0 (Pi_adm Pchi sixteenPiG)
      (divPi Palpha sixteenPiG Q0 (Pi_adm Pchi sixteenPiG))
      (grav k (Phi Palpha k) sixteenPiG) = 0 := by
  unfold Hlin Pi_adm divPi Phi grav
  field_simp [hG, hk]
  ring

theorem witness_Hlin :
    Hlin 1 (Pi_adm 3 16) (divPi 4 16 1 (Pi_adm 3 16))
      (grav 1 (Phi 4 1) 16) = 0 := by
  have hG : (16 : ℝ) ≠ 0 := by norm_num
  have hk : (1 : ℝ) ≠ 0 := by norm_num
  simpa using Hlin_vanishes 3 4 1 1 16 hG hk

def full_FLRW_H_derived : Prop := False
theorem no_flrw : ¬ full_FLRW_H_derived := fun h => nomatch h

theorem t184_ledger :
    Hlin 1 (Pi_adm 3 16) (divPi 4 16 1 (Pi_adm 3 16))
      (grav 1 (Phi 4 1) 16) = 0 ∧
    ¬ full_FLRW_H_derived :=
  ⟨witness_Hlin, no_flrw⟩

end ResNova.AeSTLinearizedHamiltonianConstraint
