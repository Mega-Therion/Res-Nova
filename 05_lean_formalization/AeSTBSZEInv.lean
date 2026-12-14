import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

/-!
# T23.3 — BSZ `K_B E^i` Legendre inverse `[D]`

Source: BSZ `\label{E_inv}`:
`K_B E^i = (8π G̃/√q) Π^i - (2-K_B)(σ A^i + χ D^i φ)`.

**Physical ontology (R14):** Electric-like AeST vector recovered from
the vector momentum and the `(σ,χ,Dφ)` chart — the physical vector
field strength in the Hamiltonian formulation. Finite-dim component.

`0 sorry`.
-/

noncomputable section

namespace ResNova.AeSTBSZEInv

def KB_E_i (Gt Pi_i KB2 sigma A_i chi Diphi : ℝ) : ℝ :=
  Gt * Pi_i - KB2 * (sigma * A_i + chi * Diphi)

theorem minkowski_reduces (Gt Pi_i : ℝ) :
    KB_E_i Gt Pi_i 0 0 0 1 0 = Gt * Pi_i := by
  unfold KB_E_i
  ring

theorem vanishes_at_zero (Gt KB2 sigma chi : ℝ) :
    KB_E_i Gt 0 KB2 sigma 0 chi 0 = 0 := by
  unfold KB_E_i
  ring

theorem linear_in_Pi_minkowski (Gt Pi μ : ℝ) :
    KB_E_i Gt (μ * Pi) 0 0 0 1 0 =
      μ * KB_E_i Gt Pi 0 0 0 1 0 := by
  unfold KB_E_i
  ring

theorem t233_ledger :
    (∀ Gt Pi, KB_E_i Gt Pi 0 0 0 1 0 = Gt * Pi) ∧
    (∀ Gt KB s c, KB_E_i Gt 0 KB s 0 c 0 = 0) :=
  ⟨minkowski_reduces, vanishes_at_zero⟩

end ResNova.AeSTBSZEInv
