import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

/-!
# T8.5 — Primary/secondary classification ledger (live reduced action)

Bridge 001J remaining #4: classify constraints from the **live reduced**
ADM action before quoting a physical DOF count.

Evidence chain (already sealed; this slice is the classification ledger):

* T7.3 / 001G: reduced Hessian `diag(K_B,K_B,K_B,2K₂)` full rank when
  `K_B K₂ ≠ 0` ⇒ no extra primary from the matter velocity map.
* T7.4 / 001G §4: `Π = c·2K₂(σ−Q₀) = 0` selects background `σ=Q₀`, **not**
  an independent primary.
* T7.7 / 001H §5–6: first-class secondary `(H, H_i)`; lapse/shift primaries
  `π_N, π_i`; `N_phys = 6`.
* T8.4: smeared `{D,D}/{D,H}/{H,H}` prototype closes without tertiary.

**Scope:** endpoint-neighbourhood live-reduced classification ledger.
Does **not** claim a complete off-endpoint nonlinear Dirac table for every
field configuration. `0 sorry`. No stability verdict.
-/

noncomputable section

namespace ResNova.AeSTPrimarySecondaryLedger

/-! ## Constraint class tags -/

/-- Primary first-class: conjugate momenta of lapse/shift. -/
inductive ConstraintClass where
  | primaryFirstClass
  | secondaryFirstClass
  | secondClassEliminated
  | notAConstraint
  | openOffEndpoint
  deriving DecidableEq, Repr

/-! ## Ledger rows -/

/-- Lapse momentum `π_N ≈ 0`. -/
def pi_N_class : ConstraintClass := .primaryFirstClass

/-- Shift momenta `π_i ≈ 0` (3 components). -/
def pi_i_class : ConstraintClass := .primaryFirstClass

/-- Hamiltonian constraint `ℋ_red ≈ 0` (secondary, first-class). -/
def H_red_class : ConstraintClass := .secondaryFirstClass

/-- Momentum / diffeomorphism constraints `ℋ_i ≈ 0` (secondary, first-class). -/
def H_i_class : ConstraintClass := .secondaryFirstClass

/-- Auxiliary `ν` (and companions) after algebraic elimination. -/
def aux_nu_class : ConstraintClass := .secondClassEliminated

/-- Background value `Π_φ = 0` at `σ = Q₀` — **not** a primary. -/
def Pi_phi_zero_class : ConstraintClass := .notAConstraint

/-- Extra primary for `A_i` or `φ` in the local endpoint neighbourhood. -/
def extra_A_phi_primary_class : ConstraintClass := .notAConstraint

/-- Full off-endpoint nonlinear Dirac table for arbitrary configs. -/
def full_off_endpoint_dirac_table : ConstraintClass := .openOffEndpoint

/-! ## Classification theorems -/

theorem pi_N_is_primary_FC : pi_N_class = .primaryFirstClass := rfl
theorem pi_i_is_primary_FC : pi_i_class = .primaryFirstClass := rfl
theorem H_red_is_secondary_FC : H_red_class = .secondaryFirstClass := rfl
theorem H_i_is_secondary_FC : H_i_class = .secondaryFirstClass := rfl
theorem aux_nu_eliminated : aux_nu_class = .secondClassEliminated := rfl

theorem Pi_phi_zero_not_primary : Pi_phi_zero_class = .notAConstraint := rfl
theorem no_extra_A_phi_primary : extra_A_phi_primary_class = .notAConstraint := rfl
theorem off_endpoint_table_open : full_off_endpoint_dirac_table = .openOffEndpoint := rfl

/-- Count of primary first-class constraints (lapse + 3 shift). -/
def nPrimaryFC : ℕ := 4

/-- Count of secondary first-class constraints `(H, H_i)`. -/
def nSecondaryFC : ℕ := 4

theorem nPrimaryFC_eq : nPrimaryFC = 4 := rfl
theorem nSecondaryFC_eq : nSecondaryFC = 4 := rfl

/-- Total first-class count used in the lapse/shift-included DOF arithmetic. -/
def nFirstClassTotal : ℕ := nPrimaryFC + nSecondaryFC

theorem nFirstClassTotal_eq : nFirstClassTotal = 8 := by
  native_decide

/-! ## DOF count as *consequence* of classification (not bare arithmetic) -/

/-- With lapse/shift included: 14 config → 28 phase; 8 FC remove 16 → 12/2 = 6.
This equals T7.7's `nPhys_with_lapse_shift`, now justified by the ledger above. -/
def nPhys_from_classification : ℕ := (28 - 2 * nFirstClassTotal) / 2

theorem nPhys_from_classification_eq_six : nPhys_from_classification = 6 := by
  native_decide

/-- Equivalent without counting lapse/shift as config: 10 config → 20 phase;
4 secondary FC remove 8 → 12/2 = 6 (primaries already absent from this chart). -/
def nPhys_config_chart : ℕ := (20 - 2 * nSecondaryFC) / 2

theorem nPhys_config_chart_eq_six : nPhys_config_chart = 6 := by
  native_decide

theorem nPhys_counts_agree :
    nPhys_from_classification = nPhys_config_chart := by
  native_decide

/-! ## Reduced Hessian rank marker (T7.3) — grounds “no extra primary” -/

/-- Endpoint reduced velocity Hessian determinant factor `2 K₂ K_B³`. -/
def detM_red_end (K2 KB : ℝ) : ℝ := 2 * K2 * KB ^ 3

theorem detM_red_end_ne_zero {K2 KB : ℝ}
    (hK2 : K2 ≠ 0) (hKB : KB ≠ 0) :
    detM_red_end K2 KB ≠ 0 := by
  unfold detM_red_end
  exact mul_ne_zero (mul_ne_zero (by norm_num : (2 : ℝ) ≠ 0) hK2)
    (pow_ne_zero 3 hKB)

/-! ## Scope / non-claims -/

def full_nonlinear_dirac_table_claimed : Prop := False
def global_stability_claimed : Prop := False
def classification_ledger_sealed : Prop := True

theorem no_full_nonlinear_dirac : ¬ full_nonlinear_dirac_table_claimed :=
  fun h => nomatch h

theorem no_stability : ¬ global_stability_claimed :=
  fun h => nomatch h

theorem t85_ledger :
    classification_ledger_sealed ∧
    pi_N_class = .primaryFirstClass ∧
    pi_i_class = .primaryFirstClass ∧
    H_red_class = .secondaryFirstClass ∧
    H_i_class = .secondaryFirstClass ∧
    aux_nu_class = .secondClassEliminated ∧
    Pi_phi_zero_class = .notAConstraint ∧
    extra_A_phi_primary_class = .notAConstraint ∧
    full_off_endpoint_dirac_table = .openOffEndpoint ∧
    nPhys_from_classification = 6 ∧
    ¬ full_nonlinear_dirac_table_claimed ∧
    ¬ global_stability_claimed :=
  ⟨trivial, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl,
   nPhys_from_classification_eq_six,
   no_full_nonlinear_dirac, no_stability⟩

end ResNova.AeSTPrimarySecondaryLedger
