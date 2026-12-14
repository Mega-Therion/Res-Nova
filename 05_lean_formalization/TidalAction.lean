import HostParent

/-!
# Tidal action

The host push is a constant acceleration. The separation of two nearby
worldlines feels only the change of that acceleration. A finite difference
of `−g + t x` cancels `g` and leaves the tide `t`.

The action for a separation `ξ` is the kinetic term minus `(1/2) ξ t ξ`.
The constant `g` does not appear.
-/

namespace ResNova.TidalAction

/-- Acceleration of a linear tide superimposed on a constant host push. -/
def accel (g t x : ℝ) : ℝ :=
  -g + t * x

/-- The finite difference cancels the constant push and returns the tide. -/
theorem tide_cancels_constant (g t x h : ℝ) (hh : h ≠ 0) :
    (accel g t (x + h) - accel g t x) / h = t := by
  unfold accel
  field_simp [hh]
  ring

/-- Potential of a separation in a tide. The host push is not an argument. -/
noncomputable def separationEnergy (t ξ : ℝ) : ℝ :=
  t * ξ ^ 2 / 2

theorem separation_energy_is_tidal (t ξ : ℝ) :
    separationEnergy t ξ = t * ξ ^ 2 / 2 := by
  rfl

end ResNova.TidalAction
