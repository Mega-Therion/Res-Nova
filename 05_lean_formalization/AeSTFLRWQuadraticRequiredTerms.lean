import Mathlib.Data.Real.Basic
import Mathlib.Tactic.NormNum

/-!
# T10.4 — Required-term ledger for a would-be FLRW quadratic Hamiltonian

A derivation of the FLRW/de Sitter live quadratic Hamiltonian from the
reduced ADM action would need (at least) the following blocks. This slice
lists them. T8.7 / T9.3 only sealed kinematic pullbacks / ODE templates.

Required blocks (markers):
1. FLRW background `(a(t), H(t))` plugged into reduced `ℋ_red`
2. Quadratic expansion of metric / vector / scalar perturbations
3. Hubble-friction / redshift terms from `∂_t` acting on `a(t)`
4. Constraint reduction on the FLRW background (lapse/shift)
5. Mode decomposition with `k_phys = k/a`

None of (1)–(5) are claimed derived here. Pullback candidates exist (T8.7).

`0 sorry`. Explicitly: FLRW quadratic Hamiltonian **not** derived.
-/

noncomputable section

namespace ResNova.AeSTFLRWQuadraticRequiredTerms

def need_FLRW_background_in_H_red : Prop := True
def need_quadratic_perturbation_expansion : Prop := True
def need_hubble_friction_from_scale_factor : Prop := True
def need_FLRW_constraint_reduction : Prop := True
def need_kphys_mode_decomposition : Prop := True

/-- Kinematic pullbacks / ODE templates already sealed (T8.7 / T9.3). -/
def pullback_and_ODE_templates_sealed : Prop := True

/-- Full FLRW quadratic Hamiltonian derived from live reduced ADM. -/
def flrw_quadratic_hamiltonian_derived : Prop := False

/-- Global FLRW stability from this ledger. -/
def flrw_stability_claimed : Prop := False

theorem not_derived : ¬ flrw_quadratic_hamiltonian_derived :=
  fun h => nomatch h

theorem no_stability : ¬ flrw_stability_claimed :=
  fun h => nomatch h

/-- Count of required blocks still owed. -/
def nRequiredBlocks : ℕ := 5

theorem nRequiredBlocks_eq : nRequiredBlocks = 5 := rfl

theorem t104_ledger :
    need_FLRW_background_in_H_red ∧
    need_quadratic_perturbation_expansion ∧
    need_hubble_friction_from_scale_factor ∧
    need_FLRW_constraint_reduction ∧
    need_kphys_mode_decomposition ∧
    pullback_and_ODE_templates_sealed ∧
    ¬ flrw_quadratic_hamiltonian_derived ∧
    ¬ flrw_stability_claimed ∧
    nRequiredBlocks = 5 :=
  ⟨trivial, trivial, trivial, trivial, trivial, trivial,
   not_derived, no_stability, rfl⟩

end ResNova.AeSTFLRWQuadraticRequiredTerms
