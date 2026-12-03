import FirstRungTensionMax

/-!
# The First Rung — a held trit stores order (R10)

R.W. Yett's ruling R10: at the same internal energy, a held trit carries up to
k_B T ln2 τ(p) more free energy than its resolved mixture. This file proves the
accounting. A held (definite) state has entropy 0; the resolved mixture with lean p
has entropy `binEntropy p` (nats). With F = E − k_B T S and E equal on both sides,
the free-energy gap is exactly k_B T ln2 τ(p), it is nonnegative on [0,1], and it
never exceeds one bit's worth, k_B T ln2.

Thermodynamic accounting only; which physical system realises the trit is not claimed.
Claude Code CLI, 2026-12-02.
-/

namespace FirstRung

open Real

/-- Free energy F = E − kT·S (entropy in nats). -/
noncomputable def freeEnergy (E kT S : ℝ) : ℝ := E - kT * S

/-- Free-energy gap between the held state (S = 0) and the resolved mixture. -/
noncomputable def orderGap (E kT p : ℝ) : ℝ :=
  freeEnergy E kT 0 - freeEnergy E kT (binEntropy p)

/-- **R10, exact form.** The gap is k_B T ln2 τ(p). -/
theorem orderGap_eq (E kT p : ℝ) : orderGap E kT p = kT * log 2 * tension p := by
  unfold orderGap freeEnergy
  rw [tension_eq_binEntropy]
  have h2 : log 2 ≠ 0 := by positivity
  field_simp
  ring

/-- The held trit never stores less than its mixture (kT ≥ 0, p ∈ [0,1]). -/
theorem orderGap_nonneg {E kT p : ℝ} (hk : 0 ≤ kT) (h0 : 0 ≤ p) (h1 : p ≤ 1) :
    0 ≤ orderGap E kT p := by
  rw [orderGap_eq]
  exact mul_nonneg (mul_nonneg hk (by positivity)) (tension_nonneg h0 h1)

/-- At most one bit of order: the gap never exceeds k_B T ln2. -/
theorem orderGap_le_bit {E kT p : ℝ} (hk : 0 ≤ kT) : orderGap E kT p ≤ kT * log 2 := by
  rw [orderGap_eq]
  have := tension_le_one p
  have hl : 0 ≤ kT * log 2 := mul_nonneg hk (by positivity)
  nlinarith

#print axioms orderGap_eq
#print axioms orderGap_nonneg
#print axioms orderGap_le_bit

end FirstRung

namespace FirstRung
open Real

/-- **Four legs (BLK-1807).** The event price splits over the two resolution legs by
surprisal: p·ln(1/p) + (1−p)·ln(1/(1−p)) = ln2·τ(p). -/
theorem surprisal_split (p : ℝ) :
    p * log p⁻¹ + (1 - p) * log (1 - p)⁻¹ = log 2 * tension p := by
  have h2 : log 2 ≠ 0 := by positivity
  rw [tension_eq_binEntropy, mul_div_cancel₀ _ h2]
  rfl

#print axioms surprisal_split

end FirstRung
