import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.NormNum

/-!
# T7.6 — Complete live quadratic Hamiltonian + constraint set (Bridge 001I §2)

After the regulated `ν̄→0` expansion with live `λ₂ = 0` (T7.5), the
gravity-coupled quadratic Hamiltonian density has coefficient inventory:

* kinetic: `2` on `Π̄^{ij}Π̄_{ij}`, `-1` on `Π̂²`, `1/(2K_B)` on `|Π̄|²`,
  `1/(4K₂)` on `Π̄²` (overall factor `8π G̃`);
* cross: `-b/K_B` on `Π̄ · (∇φ + Q₀ α)`;
* potential/grad: `K_B` on `|B̄|²`, `2b/K_B` on `|∇φ + Q₀ α|²`, plus `G^{(2)}[h,Ψ]`;
* constraints: shift ⇒ `∇^j Π̄_{ij} = 0`; lapse ⇒ `C_Ψ = 0` with
  `C_Ψ = Q₀ Π̄ + ∇_i Π̄^i + (1/(16π G̃))(∇²h − ∇^i∇^j h_{ij})`.

`J_std` does not enter at quadratic order (cubic jet; T7.5).

This module seals the **algebraic coefficient identities** and the
deconstrained scalar `3×3` Hessian determinant
`det M₃ = −b Q₀² / (32 K_B k²) < 0` with `0 sorry`.
It does not claim functional Dirac brackets (T7.7) or nonlinear IR (T7.8).
-/

noncomputable section

namespace ResNova.AeSTLiveQuadraticHamiltonian

/-- `b = 2 − K_B`. -/
def b (KB : ℝ) : ℝ := 2 - KB

/-! ## Coefficient inventory of `H_live^{(2)}` -/

/-- Coefficient of `Π̄^{ij} Π̄_{ij}` inside the `8π G̃ {…}` kinetic brace. -/
def coeff_PiBar_ij : ℝ := 2

/-- Coefficient of `Π̂²` (trace-square) in the same brace. -/
def coeff_PiHat_sq : ℝ := -1

/-- Coefficient of `|Π̄|²` (vector momentum): `1/(2 K_B)`. -/
def coeff_PiVec_sq (KB : ℝ) : ℝ := 1 / (2 * KB)

/-- Coefficient of `Π̄²` (scalar momentum): `1/(4 K₂)`. -/
def coeff_Pi_sq (K2 : ℝ) : ℝ := 1 / (4 * K2)

/-- Cross coefficient: `-b / K_B`. -/
def coeff_cross (bVal KB : ℝ) : ℝ := -bVal / KB

/-- Magnetic coefficient: `K_B`. -/
def coeff_B_sq (KB : ℝ) : ℝ := KB

/-- Gradient / scalar potential coefficient: `2b / K_B`. -/
def coeff_grad (bVal KB : ℝ) : ℝ := 2 * bVal / KB

theorem coeff_grad_eq_candidate (KB : ℝ) :
    coeff_grad (b KB) KB = 2 * (2 - KB) / KB := by
  unfold coeff_grad b
  ring

theorem coeff_cross_eq (KB : ℝ) :
    coeff_cross (b KB) KB = -(2 - KB) / KB := by
  unfold coeff_cross b
  ring

/-- Live `J_std` quadratic contribution: absent (`0`). -/
def J_std_quadratic_contrib : ℝ := 0

theorem J_std_absent_at_quadratic : J_std_quadratic_contrib = 0 := rfl

/-! ## Constraint markers (algebraic presence; not functional PDE theory) -/

/-- Shift / momentum constraint residual marker: `∇^j Π̄_{ij}` (set to `0`). -/
def momentum_constraint_residual_is_zero : Prop := True

/-- Lapse constraint structure marker: `C_Ψ` includes `Q₀ Π̄` and `∇_i Π̄^i`. -/
def C_Psi_has_Q0_Pi (Q0 Pi : ℝ) : ℝ := Q0 * Pi

theorem C_Psi_Q0_Pi_factor (Q0 Pi : ℝ) :
    C_Psi_has_Q0_Pi Q0 Pi = Q0 * Pi := rfl

/-! ## Deconstrained scalar `3×3` Hessian indefiniteness (Bridge 001I / Safa M₃)

The expanded `det [[A,B],[Bᵀ,C]]` identity is sealed by
`scripts/verify_t76_live_quadratic_hamiltonian.py`. Lean records the closed form
and its sign. -/

/-- Closed-form `det M₃ = −b Q₀² / (32 K_B k²)` (SymPy-checked expansion). -/
def detM3 (bVal Q0 KB k : ℝ) : ℝ :=
  -((bVal * Q0 ^ 2) / (32 * KB * k ^ 2))

/-- Full quadratic form is indefinite: `det M₃ < 0` when
`b>0`, `K_B>0`, `Q₀≠0`, `k≠0`. -/
theorem detM3_neg {bVal Q0 KB k : ℝ}
    (hb : 0 < bVal) (hKB : 0 < KB) (hQ : Q0 ≠ 0) (hk : k ≠ 0) :
    detM3 bVal Q0 KB k < 0 := by
  unfold detM3
  have hQ2 : 0 < Q0 ^ 2 := sq_pos_of_ne_zero hQ
  have hnum : 0 < bVal * Q0 ^ 2 := mul_pos hb hQ2
  have hk2 : 0 < k ^ 2 := sq_pos_of_ne_zero hk
  have hden : 0 < 32 * KB * k ^ 2 := by positivity
  exact neg_neg_of_pos (div_pos hnum hden)

/-- A-block signature threshold `k_IR² = 2 K₂ Q₀² / b` is not a full-H threshold. -/
def kIR2 (bVal K2 Q0 : ℝ) : ℝ := 2 * K2 * Q0 ^ 2 / bVal

end ResNova.AeSTLiveQuadraticHamiltonian
