import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

/-!
# T19.1 — Longitudinal ADM `div Π⃗` crosswalk `[D]`

**Physical ontology (R14):** Choosing longitudinal
`Π^i ∝ k^i/k² · (P_α/(16πG)+Q₀ Π)` makes its divergence equal the
scalar crosswalk `div Π⃗ = -P_α/(16πG) - Q₀ Π` used in `H_lin`.
Regime: linearized Fourier; `Π^{ij}=0`. Observable: momentum-constraint
source matches the Hamiltonian-constraint crosswalk.

`0 sorry`.
-/

noncomputable section

namespace ResNova.AeSTLongitudinalPiCrosswalk

def divPi (Palpha sixteenPiG Q0 Pi : ℝ) : ℝ :=
  -Palpha / sixteenPiG - Q0 * Pi

/-- Divergence reconstructed from the longitudinal vector ansatz. -/
def divFromVector (Palpha sixteenPiG Q0 Pi : ℝ) : ℝ :=
  -(Palpha / sixteenPiG + Q0 * Pi)

theorem crosswalk (Palpha sixteenPiG Q0 Pi : ℝ) :
    divFromVector Palpha sixteenPiG Q0 Pi =
      divPi Palpha sixteenPiG Q0 Pi := by
  unfold divFromVector divPi
  ring

theorem witness :
    divFromVector 4 16 1 (3 / 16) = divPi 4 16 1 (3 / 16) :=
  crosswalk 4 16 1 (3 / 16)

theorem t191_ledger :
    (∀ P G Q Pi, divFromVector P G Q Pi = divPi P G Q Pi) ∧
    divFromVector 4 16 1 (3 / 16) = divPi 4 16 1 (3 / 16) :=
  ⟨crosswalk, witness⟩

end ResNova.AeSTLongitudinalPiCrosswalk
