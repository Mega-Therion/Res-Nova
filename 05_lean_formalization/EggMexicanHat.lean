import Mathlib.Tactic

/-!
# Harmonic Egg minimal Lagrangian — machine-checked potential structure

Formalizes the static/thermal structure of the Egg's minimal model
(`exploration/harmonic_egg/HARMONIC_EGG_REVIEW_AND_LAGRANGIAN_2026-12-17.md` §3):

    V(φ) = −μ²φ² + λφ⁴          (zero-T Mexican hat, m := μ²)
    V_T(φ) = (cT² − m)φ² + λφ⁴  (finite-T effective potential, c > 0)

Proven, with the normalization convention made explicit (V has −μ²φ² + λφ⁴,
so the vacuum sits at φ² = μ²/(2λ) — the factor of 2 BLK-3384 asked us to
state, not fudge):

1. `mexican_hat_vacuum` — global minimum `−m²/(4λ)` attained exactly at
   `φ² = m/(2λ)` (completing the square; both directions).
2. `restored_phase` — above the critical surface (`cT² ≥ m`), `φ = 0` is the
   global minimum: `V_T(φ) ≥ 0` and equality forces `φ = 0`.
3. `broken_phase_min` — below it (`cT² < m`), the minimum is at
   `φ² = (m − cT²)/(2λ)` with depth `−(m − cT²)²/(4λ)` — i.e.
   `v(T)² = (μ² − cT²)/(2λ)`, the documented formula with the 1/2 convention
   stated.
4. `critical_temperature` — the switch `cT² = m` is `T_c = √(m/c)`; the two
   phases meet continuously there (`v(T_c)² = 0`, second-order/smooth
   crossover).

This is a theorem about the *asserted* minimal model — it upgrades the math
of the Egg's upper half from "textbook" to machine-checked, without claiming
the identification `Φ ↔ SM Higgs` (still conditional per §4 of the review).
-/

namespace EggMexicanHat

/-- Zero-temperature Mexican-hat potential, `m = μ²`, `lam = λ`. -/
noncomputable def V (m lam : ℝ) (phi : ℝ) : ℝ :=
  -m * phi ^ 2 + lam * phi ^ 4

/-- Finite-temperature effective potential, `m_eff² = m − cT²`. -/
noncomputable def Vt (m c lam T : ℝ) (phi : ℝ) : ℝ :=
  (c * T ^ 2 - m) * phi ^ 2 + lam * phi ^ 4

/-- Completing the square: `V(φ) = λ(φ² − m/2λ)² − m²/(4λ)`. -/
theorem V_square (m lam : ℝ) (hlam : lam ≠ 0) (phi : ℝ) :
    V m lam phi = lam * (phi ^ 2 - m / (2 * lam)) ^ 2 - m ^ 2 / (4 * lam) := by
  unfold V
  field_simp
  ring

/-- **Vacuum structure:** the global minimum of `V` is `−m²/(4λ)`, attained
    iff `φ² = m/(2λ)` — the brim of the Egg. For `m > 0` (carried here as the
    `_hm` hypothesis) this minimum is attained at nonzero `φ`, i.e. the brim
    genuinely exists; for `m ≤ 0` the iff degenerates vacuously (no real `φ`
    solves `φ² = m/(2λ)`), so `m > 0` is what makes the statement physical. -/
theorem mexican_hat_vacuum (m lam : ℝ) (hlam : 0 < lam) (_hm : 0 < m) (phi : ℝ) :
    - (m ^ 2 / (4 * lam)) ≤ V m lam phi ∧
    (V m lam phi = - (m ^ 2 / (4 * lam)) ↔ phi ^ 2 = m / (2 * lam)) := by
  rw [V_square m lam hlam.ne' phi]
  set t := lam * (phi ^ 2 - m / (2 * lam)) ^ 2 with ht
  have hnn : 0 ≤ t := mul_nonneg hlam.le (sq_nonneg _)
  refine ⟨by
    have h2 := add_le_add_right hnn (- (m ^ 2 / (4 * lam)))
    rwa [add_zero, add_comm, ← sub_eq_add_neg] at h2, ?_⟩
  constructor
  · intro h
    have hz : t = 0 := by linear_combination h
    rw [ht] at hz
    rcases mul_eq_zero.mp hz with hzl | hzq
    · exact absurd hzl hlam.ne'
    · have hs : phi ^ 2 - m / (2 * lam) = 0 :=
        pow_eq_zero_iff (by norm_num : (2:ℕ) ≠ 0) |>.mp hzq
      linarith
  · intro h
    rw [ht, h]
    ring_nf

/-- **Restored phase (apex):** for `cT² ≥ m`, `V_T(φ) ≥ 0` with equality only
    at `φ = 0` — the symmetric vacuum is the global minimum. -/
theorem restored_phase (m c lam T : ℝ) (hlam : 0 < lam) (_hc : 0 < c)
    (_hT : 0 ≤ T) (hrest : m ≤ c * T ^ 2) (phi : ℝ) :
    0 ≤ Vt m c lam T phi ∧
    (Vt m c lam T phi = 0 → phi = 0) := by
  unfold Vt
  have ha : 0 ≤ c * T ^ 2 - m := by linarith
  have h1 : 0 ≤ (c * T ^ 2 - m) * phi ^ 2 := mul_nonneg ha (sq_nonneg phi)
  have h4 : 0 ≤ phi ^ 4 := by nlinarith [sq_nonneg (phi ^ 2)]
  have h2 : 0 ≤ lam * phi ^ 4 := mul_nonneg hlam.le h4
  refine ⟨by linarith, ?_⟩
  intro h
  have hz : (c * T ^ 2 - m) * phi ^ 2 = 0 ∧ lam * phi ^ 4 = 0 :=
    ⟨by linarith, by linarith⟩
  rcases hz with ⟨_, hz⟩
  rcases mul_eq_zero.mp hz with hzl | hz4
  · exact absurd hzl hlam.ne'
  · have h3 : phi ^ 4 = (phi ^ 2) ^ 2 := by ring
    rw [h3] at hz4
    have h5 : phi ^ 2 = 0 :=
      pow_eq_zero_iff (by norm_num : (2:ℕ) ≠ 0) |>.mp hz4
    exact pow_eq_zero_iff (by norm_num : (2:ℕ) ≠ 0) |>.mp h5

/-- **Broken phase (below the brim):** for `cT² < m`, `v(T)² = (m−cT²)/(2λ)`
    and the minimum depth is `−(m−cT²)²/(4λ)`. -/
theorem broken_phase_min (m c lam T : ℝ) (hlam : 0 < lam)
    (hbr : c * T ^ 2 < m) (phi : ℝ) :
    - ((m - c * T ^ 2) ^ 2 / (4 * lam)) ≤ Vt m c lam T phi ∧
    (Vt m c lam T phi = - ((m - c * T ^ 2) ^ 2 / (4 * lam)) ↔
      phi ^ 2 = (m - c * T ^ 2) / (2 * lam)) := by
  set meff := m - c * T ^ 2 with hme
  have hme_pos : 0 < meff := by linarith
  have hconv : Vt m c lam T phi = V meff lam phi := by
    unfold Vt V; rw [hme]; ring
  rw [hconv]
  exact mexican_hat_vacuum meff lam hlam hme_pos phi

/-- **Critical temperature:** the phase boundary `cT² = m` is
    `T_c = √(m/c)` for `m, c > 0` — the transition is continuous
    (second-order / smooth crossover in the SM). -/
theorem critical_temperature (m c : ℝ) (hm : 0 < m) (hc : 0 < c) (T : ℝ)
    (hT : 0 ≤ T) :
    (c * T ^ 2 = m ↔ T = Real.sqrt (m / c)) := by
  constructor
  · intro h
    have hT2 : T ^ 2 = m / c := by field_simp; linarith
    have := congr_arg Real.sqrt hT2
    rwa [Real.sqrt_sq hT] at this
  · intro h
    rw [h, Real.sq_sqrt (div_nonneg hm.le hc.le)]
    field_simp

/-- At `T = T_c` the broken-phase vacuum position vanishes:
    `v(T_c)² = 0` — apex meets brim continuously. -/
theorem vacuum_continuous_at_tc (m c lam T : ℝ) (_hlam : 0 < lam) (_hc : 0 < c)
    (hTc : c * T ^ 2 = m) :
    (m - c * T ^ 2) / (2 * lam) = 0 := by
  have h0 : m - c * T ^ 2 = 0 := by linarith
  rw [h0]
  simp

#print axioms mexican_hat_vacuum
#print axioms restored_phase
#print axioms broken_phase_min
#print axioms critical_temperature
#print axioms vacuum_continuous_at_tc

end EggMexicanHat
