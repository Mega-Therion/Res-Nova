import Mathlib.Tactic
import Mathlib.Algebra.Order.Field.Basic
import Mathlib.Data.Real.Basic

/-!
# Black Funnel Wrap — machine-checked ledger (2026-12-18, Devin)

Machine-checks the algebraic content of the funnel-wrap derivation series
(`exploration/black_funnel_wrap/`). Everything here is `[P]` real analysis over
the Hawking ledger; the physical identifications (wrap = condensate membrane,
`A_f ∝ y_f` as an S-matrix amplitude) remain `[O]`/`[I]` in the write-up and are
NOT asserted here — only the conditional consequences are proved.

## Rungs

1. `hawking_temperature_strictAnti` — `T(M) = C/M` is strictly antitone on
   `M > 0`: shrinking raises temperature (the runaway ledger).
2. `hawking_flux_strictAnti` — flux `∝ C/M²` strictly antitone.
3. `page_time_strictMono` — evaporation time `∝ M³` strictly increasing:
   small remnants decay fast.
4. `sorted_emission_mono` — given the adopted wrap channel `W_f = κ·y_f²·s`
   (`κ, s > 0`), heavier-Yukawa species are emitted more: the mass-sorting
   ordering is a theorem of the channel's functional form.
5. `edge_temperature_iff` — the cut-off: `T(M) < T_c ↔ M > C/T_c`. The sorted
   channel is ON exactly above `M_c`; the edge is a hard threshold, unique.
6. `sorted_channel_on_upward_closed` — the channel's mass domain is upward
   closed.

Non-claims: no GR junction content, no finite-T field theory, no S-matrix
derivation — those live in the write-up with their `[O]`/`[I]` labels.
-/

namespace BlackFunnelWrap

open Real Set

variable {C D E κ s Tc : ℝ}

/-- Hawking temperature `T(M) = C/M`, `C > 0` packaging `ħc³/(8πGk_B)`. -/
noncomputable def hawkingTemp (C M : ℝ) : ℝ := C / M

/-- Hawking flux normalization `F(M) = D/M²`. -/
noncomputable def hawkingFlux (D M : ℝ) := D / M ^ 2

/-- Page/evaporation time `τ(M) = E·M³`. -/
noncomputable def pageTime (E M : ℝ) := E * M ^ 3

/-- Wrap-channel emission weight `W_f = κ·y_f²·s` (`s` = shared phase space). -/
noncomputable def wrapWeight (κ y s : ℝ) := κ * y ^ 2 * s

theorem hawking_temperature_strictAnti (hC : 0 < C) :
    StrictAntiOn (hawkingTemp C) (Set.Ioi 0) := by
  intro M hM N hN hMN
  simp only [Set.mem_Ioi] at hM hN
  simp only [hawkingTemp]
  apply div_lt_div_of_pos_left hC hM hMN

theorem hawking_flux_strictAnti (hD : 0 < D) :
    StrictAntiOn (hawkingFlux D) (Set.Ioi 0) := by
  intro M hM N hN hMN
  simp only [Set.mem_Ioi] at hM hN
  simp only [hawkingFlux]
  apply div_lt_div_of_pos_left hD (sq_pos_of_pos hM)
  exact pow_lt_pow_left₀ hMN (by positivity) (by norm_num : (2:ℕ) ≠ 0)

theorem page_time_strictMono (hE : 0 < E) :
    StrictMonoOn (pageTime E) (Set.Ioi 0) := by
  intro M hM N hN hMN
  simp only [Set.mem_Ioi] at hM hN
  simp only [pageTime]
  apply mul_lt_mul_of_pos_left _ hE
  exact pow_lt_pow_left₀ hMN hM.le (by norm_num : (3:ℕ) ≠ 0)

theorem sorted_emission_mono (hκ : 0 < κ) (hs : 0 < s) {y₁ y₂ : ℝ}
    (h : |y₁| < |y₂|) : wrapWeight κ y₁ s < wrapWeight κ y₂ s := by
  have hsq : y₁ ^ 2 < y₂ ^ 2 := sq_lt_sq.mpr h
  exact mul_lt_mul_of_pos_right (mul_lt_mul_of_pos_left hsq hκ) hs

/-- The cut-off edge: temperature below `T_c` iff mass above `C/T_c`.
    The sorted-channel window is a single hard threshold. -/
theorem edge_temperature_iff (_hC : 0 < C) (hTc : 0 < Tc) {M : ℝ} (hM : 0 < M) :
    hawkingTemp C M < Tc ↔ C / Tc < M := by
  simp only [hawkingTemp]
  rw [div_lt_iff₀ hM, div_lt_iff₀ hTc, mul_comm Tc M]

/-- The unique crossing mass exists and is unique (edge is sharp). -/
theorem edge_unique (_hC : 0 < C) (hTc : 0 < Tc) {M : ℝ} (hM : 0 < M) :
    hawkingTemp C M = Tc ↔ M = C / Tc := by
  simp only [hawkingTemp]
  rw [div_eq_iff hM.ne', eq_div_iff hTc.ne', mul_comm Tc M, eq_comm]

/-- The sorted-channel mass domain is upward closed. -/
theorem sorted_channel_on_upward_closed (hC : 0 < C) (hTc : 0 < Tc)
    {M₁ M₂ : ℝ} (hM : 0 < M₁) (h1 : hawkingTemp C M₁ < Tc) (hle : M₁ ≤ M₂) :
    hawkingTemp C M₂ < Tc := by
  rw [edge_temperature_iff hC hTc hM] at h1
  have hM2 : 0 < M₂ := (div_pos hC hTc).trans_le (h1.le.trans hle)
  rw [edge_temperature_iff hC hTc hM2]
  exact h1.trans_le hle

end BlackFunnelWrap
