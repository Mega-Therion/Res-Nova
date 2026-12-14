import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import PoincareStep

/-!
# The one-third that books the electromagnetic momentum

Abraham's electromagnetic momentum for a slowly moving charge distribution
carries the factor `4/3`. Poincaré's binding stress carries `-1/3`. Their
sum is the energy itself. At `c = 1` that energy is the inertial density
named in `PoincareStep`.

The two factors are inputs copied from that classical split. This file does
not integrate Maxwell's equations, does not derive `tanh ψ = 1/(2π)`, and
does not identify a measured galactic scale.
-/

namespace ResNova.PoincareStress

open PoincareStep

/-- Electromagnetic momentum factor in the Abraham split. -/
def emFactor : ℚ := 4 / 3

/-- Poincaré binding-stress factor. -/
def stressFactor : ℚ := -1 / 3

/-- Momentum factor after the stress is booked. -/
def bookedFactor : ℚ := emFactor + stressFactor

theorem booked_factor_eq_one : bookedFactor = 1 := by
  unfold bookedFactor emFactor stressFactor
  norm_num

theorem em_factor_ne_one : emFactor ≠ 1 := by
  unfold emFactor
  norm_num

theorem stress_closes_the_gap : emFactor - 1 = -stressFactor := by
  unfold emFactor stressFactor
  norm_num

/-- Electromagnetic momentum at `c = 1`, with the Abraham factor left explicit. -/
noncomputable def emMomentum (energy velocity : ℝ) : ℝ :=
  (4 / 3) * energy * velocity

/-- Momentum carried by the binding stress at `c = 1`. -/
noncomputable def stressMomentum (energy velocity : ℝ) : ℝ :=
  (-1 / 3) * energy * velocity

theorem booked_momentum (energy velocity : ℝ) :
    emMomentum energy velocity + stressMomentum energy velocity
      = inertialDensity energy * velocity := by
  unfold emMomentum stressMomentum inertialDensity
  ring

theorem em_momentum_exceeds_booked {energy velocity : ℝ}
    (hE : 0 < energy) (hv : 0 < velocity) :
    inertialDensity energy * velocity < emMomentum energy velocity := by
  unfold emMomentum inertialDensity
  have hthird : (0 : ℝ) < (1 / 3) * energy * velocity := by positivity
  linarith

end ResNova.PoincareStress
