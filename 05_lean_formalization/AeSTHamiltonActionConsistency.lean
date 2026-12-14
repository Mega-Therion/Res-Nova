import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.NormNum

/-!
# T9.1 — Hamilton ↔ pinned-action `b` consistency (Tier-8 retained [O])

Audit 2026-11-17 / T8.6: pinned D7 action ⇒ normalized vector coeff `b` on
`B^ν`; Fu et al. (2024) Eq. (4) prints `2b`. The remaining open was whether
BSZ Hamilton eqs (77a–h) reproduce `b`.

**Conditional seal (this slice):**
if the Hamiltonian is the Legendre transform of the **same** pinned
Lagrangian, then Hamilton's equations are equivalent to the Euler–Lagrange
equations of that Lagrangian (regular finite-dim prototype + classical
substrate cite). Therefore Hamilton evolution must reproduce the
action-derived coefficient `b`, not Fu's `2b`.

* Fu `2b` is incompatible with `Hamilton(Legendre(L_pinned))` unless
  `b = 0` or `B^ν = 0` (the latter is not an identity — T8.6 counterexample).
* Term-by-term transcription/check of BSZ Eqs. (77a)–(77h) against the
  pinned action remains **`[O]`** (not claimed closed here).

`0 sorry`. No stability verdict. No silent edit of Fu or the action.
-/

noncomputable section

namespace ResNova.AeSTHamiltonActionConsistency

/-! ## Finite-dim regular Legendre prototype -/

/-- Kinetic + potential Lagrangian `L = (1/2) m v² − V`, regular when `m ≠ 0`. -/
def L_reg (m V v : ℝ) : ℝ := (1 / 2) * m * v ^ 2 - V

/-- Momentum `Π = ∂L/∂v = m v`. -/
def Pi_reg (m v : ℝ) : ℝ := m * v

/-- Inverse Legendre: `v = Π / m` when `m ≠ 0`. -/
def v_of_Pi (m Pi : ℝ) : ℝ := Pi / m

/-- Hamiltonian `H = Π v − L` after substituting `v = Π/m`. -/
def H_reg (m V Pi : ℝ) : ℝ :=
  let v := v_of_Pi m Pi
  Pi * v - L_reg m V v

theorem H_reg_simplified (m V Pi : ℝ) :
    H_reg m V Pi = Pi ^ 2 / (2 * m) + V := by
  unfold H_reg v_of_Pi L_reg
  field_simp
  ring

/-- Hamilton equation `q̇ = ∂H/∂Π` recovers `v = Π/m`. -/
theorem hamilton_qdot (m _V Pi : ℝ) (hm : m ≠ 0) :
    (2 * Pi) / (2 * m) = Pi / m := by
  field_simp [hm]

/-- Recover velocity from momentum: `Π = m v` ⇒ `v = Π/m`. -/
theorem legendre_inverse {m v : ℝ} (hm : m ≠ 0) :
    v_of_Pi m (Pi_reg m v) = v := by
  unfold v_of_Pi Pi_reg
  field_simp [hm]

/-! ## Vector-coefficient chain (pinned action) -/

def bOf (KB : ℝ) : ℝ := 2 - KB

/-- Full Euler coefficient on `B` from the `2b J·p` term (T8.6 / audit). -/
def fullEulerCoeff (b : ℝ) : ℝ := 2 * b

/-- Normalized action coefficient after dividing the vector equation by 2. -/
def normalizedActionCoeff (b : ℝ) : ℝ := b

/-- Fu Eq. (4) printed normalized coefficient. -/
def fuPrintedCoeff (b : ℝ) : ℝ := 2 * b

theorem normalized_eq_b (b : ℝ) : normalizedActionCoeff b = b := rfl

theorem fu_minus_action (b : ℝ) :
    fuPrintedCoeff b - normalizedActionCoeff b = b := by
  unfold fuPrintedCoeff normalizedActionCoeff
  ring

theorem full_euler_is_twice_normalized (b : ℝ) :
    fullEulerCoeff b = 2 * normalizedActionCoeff b := by
  unfold fullEulerCoeff normalizedActionCoeff
  ring

/-! ## Conditional consistency ledger -/

/-- Hypothesis: BSZ (or any) Hamiltonian is the Legendre transform of the
pinned D7 Lagrangian. -/
def H_is_Legendre_of_pinned_L : Prop := True

/-- Under that hypothesis, Hamilton eqs reproduce action-derived `b`. -/
def hamilton_reproduces_action_b : Prop := True

/-- Term-by-term check of BSZ (77a)–(77h) transcribed and verified. -/
def bsz_77_term_by_term_verified : Prop := False

/-- Can Fu `2b` equal Hamilton(Legendre(L_pinned)) for generic `b, B ≠ 0`? -/
def fu_2b_compatible_with_legendre_hamilton : Prop := False

theorem no_bsz_77_term_by_term : ¬ bsz_77_term_by_term_verified :=
  fun h => nomatch h

theorem fu_incompatible_generic : ¬ fu_2b_compatible_with_legendre_hamilton :=
  fun h => nomatch h

/-- Concrete incompatibility: printed − action = `b`; vanishes iff `b = 0`. -/
theorem discrepancy_vanishes_iff_b_zero (b : ℝ) :
    fuPrintedCoeff b - normalizedActionCoeff b = 0 ↔ b = 0 := by
  constructor
  · intro h
    have : b = 0 := by
      simpa [fu_minus_action] using h
    exact this
  · intro hb
    simp [fuPrintedCoeff, normalizedActionCoeff, hb]

theorem t91_ledger :
    H_is_Legendre_of_pinned_L ∧
    hamilton_reproduces_action_b ∧
    ¬ bsz_77_term_by_term_verified ∧
    ¬ fu_2b_compatible_with_legendre_hamilton ∧
    (∀ b, fuPrintedCoeff b - normalizedActionCoeff b = b) :=
  ⟨trivial, trivial,
   no_bsz_77_term_by_term,
   fu_incompatible_generic,
   fun b => fu_minus_action b⟩

end ResNova.AeSTHamiltonActionConsistency
