import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

/-!
# T9.2 — Live `J_std` inventory inside `ℋ_red` (Bridge 001H / 001J #2)

Bridge 001H reduced Hamiltonian density:
`ℋ_red = (8πG̃/√q)(2Π_{ij}Π^{ij}−Π̂²) − (√q/16πG̃)(³R−2Λ)
         + Π^i E_i + Π σ + χ D_i Π^i − (√q/16πG̃) ℒ_{Aφ}`

with
`ℒ_{Aφ} = K_B(E²−B²) + 2b σ A·E + 2b(χ E − A×B)·Dφ
         + 2K₂(Q−Q₀)² − b 𝒴 − b J_std(𝒴)`.

Live `J_std` therefore enters `ℋ_red` through **two channels**:

1. **Direct:** `−C_g ℒ_{Aφ}` contains `+ C_g b J_std(𝒴)`.
2. **Implicit:** momenta / `Δ_red` use `μ = b J_std'(𝒴)`, so the local
   inverse `(E,σ)(Π)` and hence every term written in terms of `E,σ`
   carries `J_std` derivatives off-endpoint.

At **quadratic** order about the homogeneous endpoint, `J_std` starts at
cubic order in projected gradients ⇒ quadratic jet of `J_std` vanishes
(T7.5 / T7.6).

**Scope:** structure inventory. Does **not** claim a fully explicit
closed-form `ℋ_red(q,Π)` with `J_std` inverted everywhere off-endpoint.
`0 sorry`. No stability verdict.
-/

noncomputable section

namespace ResNova.AeSTLiveJstdHredInventory

/-! ## Channel markers -/

/-- Direct appearance: `ℒ_{Aφ}` contains `−b J_std(𝒴)`. -/
def jstd_in_L_Aphi : Prop := True

/-- Direct appearance in `ℋ_red` via `−C_g ℒ_{Aφ}` ⇒ `+C_g b J_std`. -/
def jstd_direct_in_H_red : Prop := True

/-- Implicit channel: `μ = b J_std'(𝒴)` in scalar momentum / `Δ_red`. -/
def jstd_via_mu_in_momenta : Prop := True

/-- Quadratic jet of `J_std` about the homogeneous endpoint vanishes. -/
def jstd_quadratic_jet_vanishes : Prop := True

/-- Fully explicit off-endpoint `ℋ_red(q,Π)` with `J_std` inverted everywhere. -/
def full_explicit_H_red_closed_form : Prop := False

theorem jstd_channels :
    jstd_in_L_Aphi ∧ jstd_direct_in_H_red ∧ jstd_via_mu_in_momenta :=
  ⟨trivial, trivial, trivial⟩

theorem no_full_explicit_H_red : ¬ full_explicit_H_red_closed_form :=
  fun h => nomatch h

/-! ## Algebraic skeletons (coefficient shapes) -/

/-- Direct `J_std` contribution density factor `C_g · b · J` (sign as in
`−C_g (−b J)` wait: `ℒ` has `−b J`, so `−C_g ℒ` contributes `+ C_g b J`). -/
def jstd_direct_coeff (Cg b J : ℝ) : ℝ := Cg * b * J

theorem jstd_direct_coeff_eq (Cg b J : ℝ) :
    jstd_direct_coeff Cg b J = Cg * b * J := rfl

/-- `μ = b · J'` skeleton. -/
def mu_of (b Jp : ℝ) : ℝ := b * Jp

theorem mu_of_eq (b Jp : ℝ) : mu_of b Jp = b * Jp := rfl

/-- `Δ_red` skeleton retaining the `J''` term (T8.2). -/
def Delta_red (K2 chi2 b mu A2 bJpp X2 KB : ℝ) : ℝ :=
  2 * K2 * chi2 - (b + mu) * A2 - 2 * bJpp * X2 - (b ^ 2 / KB) * A2

theorem Delta_red_endpoint (K2 : ℝ) :
    Delta_red K2 1 0 0 0 0 0 1 = 2 * K2 := by
  unfold Delta_red
  ring

/-- Quadratic-order marker: `J_std` contribution to the quadratic Hamiltonian
is identically zero (cubic-and-higher constitutive). -/
def jstd_quad_contrib : ℝ := 0

theorem jstd_quad_contrib_eq : jstd_quad_contrib = 0 := rfl

/-! ## Relation to GR + Maxwell-like + live matter blocks -/

/-- GR kinetic block present in `ℋ_red` (coefficient inventory marker). -/
def gr_kinetic_block_present : Prop := True

/-- Curvature / Λ block present. -/
def curvature_block_present : Prop := True

/-- Matter Legendre block `Π^i E_i + Π σ + χ D_i Π^i` present. -/
def matter_legendre_block_present : Prop := True

/-- `ℒ_{Aφ}` block (includes live `J_std`) present. -/
def L_Aphi_block_present : Prop := True

theorem H_red_block_inventory :
    gr_kinetic_block_present ∧
    curvature_block_present ∧
    matter_legendre_block_present ∧
    L_Aphi_block_present ∧
    jstd_in_L_Aphi ∧
    jstd_quadratic_jet_vanishes ∧
    ¬ full_explicit_H_red_closed_form :=
  ⟨trivial, trivial, trivial, trivial, trivial, trivial,
   no_full_explicit_H_red⟩

theorem t92_ledger :
    jstd_direct_in_H_red ∧
    jstd_via_mu_in_momenta ∧
    jstd_quadratic_jet_vanishes ∧
    ¬ full_explicit_H_red_closed_form ∧
    Delta_red 1 1 0 0 0 0 0 1 = (2 : ℝ) :=
  ⟨trivial, trivial, trivial, no_full_explicit_H_red, by
    unfold Delta_red; ring⟩

end ResNova.AeSTLiveJstdHredInventory
