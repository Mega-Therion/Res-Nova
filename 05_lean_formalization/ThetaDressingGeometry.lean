import GateHolonomySusceptibility
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Arctan
import Mathlib.Analysis.Complex.ExponentialBounds

/-!
# Theta dressing geometry

Machine-checks the exact real-analytic content of the corpus relation
`theta = ln 2 + c * kappa(theta)` under the GateHolonomy substitution
`theta = 1 - cos phi`, `kappa(theta) = sin phi`.

This module proves the trigonometric fixed-point form and its unique solution
for `c >= 0`.  It does **not** derive that `c` is `alpha_fs`, `2 * alpha_fs`,
or any electromagnetic angle increment; that physical identification remains
open.
-/

namespace ResNova.ThetaDressing

open Real
open scoped Topology

noncomputable section

/-- Natural-log floor used by the dressing relation. -/
def lnTwo : ℝ := Real.log 2

/-- Right-hand side target after moving the floor to the left:
`1 - ln 2`. -/
def dressingTarget : ℝ := 1 - lnTwo

/-- Amplitude `sqrt(1 + c^2)` of `cos phi + c sin phi`. -/
def couplingScale (c : ℝ) : ℝ := Real.sqrt (1 + c ^ 2)

/-- Phase of the coupling term in the amplitude-phase form. -/
def couplingAngle (c : ℝ) : ℝ := Real.arctan c

/-- Residual cone angle needed to hit the `1 - ln 2` target. -/
def residualAngle (c : ℝ) : ℝ := Real.arccos (dressingTarget / couplingScale c)

/-- Exact dressed cone angle solving `cos phi + c sin phi = 1 - ln 2`
on the principal interval for `c >= 0`. -/
def dressedAngle (c : ℝ) : ℝ := couplingAngle c + residualAngle c

/-! ## 0. Constants and scales -/

theorem lnTwo_pos : 0 < lnTwo := by
  unfold lnTwo
  exact Real.log_pos (by norm_num)

theorem lnTwo_lt_one : lnTwo < 1 := by
  unfold lnTwo
  linarith [Real.log_two_lt_d9]

theorem dressingTarget_pos : 0 < dressingTarget := by
  unfold dressingTarget
  linarith [lnTwo_lt_one]

theorem dressingTarget_lt_one : dressingTarget < 1 := by
  unfold dressingTarget
  linarith [lnTwo_pos]

theorem couplingScale_pos (c : ℝ) : 0 < couplingScale c := by
  unfold couplingScale
  exact Real.sqrt_pos.2 (by positivity)

theorem couplingScale_nonneg (c : ℝ) : 0 ≤ couplingScale c :=
  le_of_lt (couplingScale_pos c)

theorem couplingScale_sq (c : ℝ) : couplingScale c ^ 2 = 1 + c ^ 2 := by
  unfold couplingScale
  rw [Real.sq_sqrt]
  positivity

theorem one_le_couplingScale (c : ℝ) : 1 ≤ couplingScale c := by
  unfold couplingScale
  rw [Real.le_sqrt (by norm_num) (by positivity)]
  nlinarith [sq_nonneg c]

theorem couplingScale_ne_zero (c : ℝ) : couplingScale c ≠ 0 :=
  (couplingScale_pos c).ne'

/-! ## 1. Angle ranges -/

theorem couplingAngle_nonneg {c : ℝ} (hc : 0 ≤ c) : 0 ≤ couplingAngle c := by
  unfold couplingAngle
  exact Real.arctan_nonneg.2 hc

theorem couplingAngle_lt_pi_div_two (c : ℝ) : couplingAngle c < Real.pi / 2 := by
  unfold couplingAngle
  exact Real.arctan_lt_pi_div_two c

theorem couplingAngle_mem_Icc {c : ℝ} (hc : 0 ≤ c) :
    couplingAngle c ∈ Set.Icc 0 (Real.pi / 2) :=
  ⟨couplingAngle_nonneg hc, (couplingAngle_lt_pi_div_two c).le⟩

theorem target_over_scale_pos (c : ℝ) : 0 < dressingTarget / couplingScale c := by
  exact div_pos dressingTarget_pos (couplingScale_pos c)

theorem target_over_scale_lt_one (c : ℝ) : dressingTarget / couplingScale c < 1 := by
  have hD_lt_R : dressingTarget < couplingScale c := by
    have h1 : dressingTarget < 1 := dressingTarget_lt_one
    have h2 : 1 ≤ couplingScale c := one_le_couplingScale c
    linarith
  exact (div_lt_one (couplingScale_pos c)).2 hD_lt_R

theorem target_over_scale_mem_Ioo (c : ℝ) :
    dressingTarget / couplingScale c ∈ Set.Ioo 0 1 :=
  ⟨target_over_scale_pos c, target_over_scale_lt_one c⟩

theorem residualAngle_pos (c : ℝ) : 0 < residualAngle c := by
  unfold residualAngle
  exact Real.arccos_pos.2 (target_over_scale_lt_one c)

theorem residualAngle_lt_pi_div_two (c : ℝ) : residualAngle c < Real.pi / 2 := by
  unfold residualAngle
  exact Real.arccos_lt_pi_div_two.2 (target_over_scale_pos c)

theorem residualAngle_mem_Ioo (c : ℝ) : residualAngle c ∈ Set.Ioo 0 (Real.pi / 2) :=
  ⟨residualAngle_pos c, residualAngle_lt_pi_div_two c⟩

theorem dressedAngle_mem_Ioo {c : ℝ} (hc : 0 ≤ c) :
    dressedAngle c ∈ Set.Ioo 0 Real.pi := by
  have hδ0 := couplingAngle_nonneg hc
  have hδlt := couplingAngle_lt_pi_div_two c
  have hψ0 := residualAngle_pos c
  have hψlt := residualAngle_lt_pi_div_two c
  constructor
  · unfold dressedAngle; linarith
  · unfold dressedAngle; linarith [Real.pi_pos]

theorem dressedAngle_mem_Icc {c : ℝ} (hc : 0 ≤ c) :
    dressedAngle c ∈ Set.Icc 0 Real.pi :=
  Set.mem_Icc_of_Ioo (dressedAngle_mem_Ioo hc)

/-! ## 2. Amplitude-phase identities -/

theorem cos_couplingAngle (c : ℝ) :
    Real.cos (couplingAngle c) = 1 / couplingScale c := by
  unfold couplingAngle couplingScale
  rw [Real.cos_arctan]

theorem sin_couplingAngle (c : ℝ) :
    Real.sin (couplingAngle c) = c / couplingScale c := by
  unfold couplingAngle couplingScale
  rw [Real.sin_arctan]

theorem cos_residualAngle (c : ℝ) :
    Real.cos (residualAngle c) = dressingTarget / couplingScale c := by
  unfold residualAngle
  exact Real.cos_arccos (by
    have h := target_over_scale_pos c
    linarith) (target_over_scale_lt_one c).le

theorem sin_residualAngle (c : ℝ) :
    Real.sin (residualAngle c) =
      Real.sqrt (1 - (dressingTarget / couplingScale c) ^ 2) := by
  unfold residualAngle
  exact Real.sin_arccos _

/-- The coupling linear form is the amplitude-phase expression
`R cos(phi - delta)`. -/
theorem trigResidual_eq (c φ : ℝ) :
    Real.cos φ + c * Real.sin φ =
      couplingScale c * Real.cos (φ - couplingAngle c) := by
  have hR := couplingScale_pos c
  rw [Real.cos_sub, cos_couplingAngle, sin_couplingAngle]
  have hRn : couplingScale c ≠ 0 := couplingScale_ne_zero c
  field_simp [hRn]

/-- The candidate angle solves the trigonometric dressing equation. -/
theorem dressedAngle_solves (c : ℝ) :
    Real.cos (dressedAngle c) + c * Real.sin (dressedAngle c) = dressingTarget := by
  rw [trigResidual_eq]
  have hsub : dressedAngle c - couplingAngle c = residualAngle c := by
    unfold dressedAngle
    ring
  rw [hsub, cos_residualAngle]
  calc couplingScale c * (dressingTarget / couplingScale c)
      = dressingTarget * (couplingScale c / couplingScale c) := by ring
    _ = dressingTarget := by
        rw [div_self (couplingScale_ne_zero c), mul_one]

/-- On `[0, delta]` the linear form is at least `1`, hence cannot equal
`1 - ln 2 < 1`. -/
theorem trigResidual_ge_one_of_le {c φ : ℝ} (hc : 0 ≤ c) (h0 : 0 ≤ φ)
    (hφδ : φ ≤ couplingAngle c) :
    1 ≤ Real.cos φ + c * Real.sin φ := by
  have hR := couplingScale_pos c
  rw [trigResidual_eq]
  have hδmem := couplingAngle_mem_Icc hc
  have hδπ : couplingAngle c ≤ Real.pi := by
    have := couplingAngle_lt_pi_div_two c
    linarith [Real.pi_pos]
  have hδφ : couplingAngle c - φ ∈ Set.Icc 0 (couplingAngle c) := by
    constructor <;> linarith
  have hcos_ge : Real.cos (couplingAngle c) ≤ Real.cos (couplingAngle c - φ) := by
    have hsub_mem : couplingAngle c - φ ∈ Set.Icc 0 Real.pi :=
      ⟨hδφ.1, hδφ.2.trans hδπ⟩
    have hδ_mem_pi : couplingAngle c ∈ Set.Icc 0 Real.pi :=
      ⟨hδmem.1, hδπ⟩
    exact Real.cos_le_cos_of_nonneg_of_le_pi hsub_mem.1 hδ_mem_pi.2 hδφ.2
  have hcosδ : Real.cos (couplingAngle c) = 1 / couplingScale c := cos_couplingAngle c
  have hcosφδ : Real.cos (φ - couplingAngle c) = Real.cos (couplingAngle c - φ) := by
    have : φ - couplingAngle c = -(couplingAngle c - φ) := by ring
    rw [this, Real.cos_neg]
  rw [hcosφδ]
  calc
    couplingScale c * Real.cos (couplingAngle c - φ)
        ≥ couplingScale c * Real.cos (couplingAngle c) :=
          mul_le_mul_of_nonneg_left hcos_ge (couplingScale_nonneg c)
    _ = couplingScale c * (1 / couplingScale c) := by rw [hcosδ]
    _ = 1 := by field_simp [couplingScale_ne_zero c]

/-- The linear form is strictly decreasing on `[delta, pi]`. -/
theorem trigResidual_strictAntiOn {c : ℝ} (hc : 0 ≤ c) :
    StrictAntiOn (fun φ => Real.cos φ + c * Real.sin φ)
      (Set.Icc (couplingAngle c) Real.pi) := by
  intro a ha b hb hab
  have hR := couplingScale_pos c
  have ha0 : 0 ≤ a - couplingAngle c := by
    have := ha.1
    linarith
  have hbπ : b - couplingAngle c ≤ Real.pi := by
    have hb2 := hb.2
    have hδ0 := couplingAngle_nonneg hc
    linarith
  have haπ : a - couplingAngle c ≤ Real.pi := by
    have ha2 := ha.2
    have hδ0 := couplingAngle_nonneg hc
    linarith
  have hmem_a : a - couplingAngle c ∈ Set.Icc 0 Real.pi := ⟨ha0, haπ⟩
  have hmem_b : b - couplingAngle c ∈ Set.Icc 0 Real.pi := ⟨by linarith [ha.1, hab], hbπ⟩
  have hlt : a - couplingAngle c < b - couplingAngle c := by linarith
  have hcos := Real.strictAntiOn_cos hmem_a hmem_b hlt
  have hmul := mul_lt_mul_of_pos_left hcos hR
  have hrewrite_a := trigResidual_eq c a
  have hrewrite_b := trigResidual_eq c b
  change Real.cos b + c * Real.sin b < Real.cos a + c * Real.sin a
  rw [hrewrite_a, hrewrite_b]
  exact hmul

/-- The dressed angle lies on the decreasing branch `[delta, pi]`. -/
theorem dressedAngle_ge_couplingAngle {c : ℝ} (_hc : 0 ≤ c) :
    couplingAngle c ≤ dressedAngle c := by
  unfold dressedAngle
  have := residualAngle_pos c
  linarith

/-- The dressed angle is strictly below `pi`. -/
theorem dressedAngle_lt_pi {c : ℝ} (_hc : 0 ≤ c) : dressedAngle c < Real.pi := by
  have hδ := couplingAngle_lt_pi_div_two c
  have hψ := residualAngle_lt_pi_div_two c
  unfold dressedAngle
  linarith [Real.pi_pos]

/-! ## 3. Gate-equation translation and uniqueness -/

/-- Under the GateHolonomy identification on `[0, pi]`, the dressing fixed-point
equation is exactly the linear trigonometric equation. -/
theorem dressing_gate_eq_iff_trig {c φ : ℝ} (h0 : 0 ≤ φ) (hπ : φ ≤ Real.pi) :
    ResNova.GateHolonomy.gate φ = lnTwo + c * ResNova.GateHolonomy.kappa (ResNova.GateHolonomy.gate φ) ↔
      Real.cos φ + c * Real.sin φ = dressingTarget := by
  have hk := ResNova.GateHolonomy.kappa_gate_eq_sin h0 hπ
  constructor
  · intro h
    rw [hk] at h
    unfold ResNova.GateHolonomy.gate lnTwo at h
    unfold dressingTarget lnTwo at ⊢
    linarith
  · intro h
    unfold dressingTarget lnTwo at h
    rw [hk]
    unfold ResNova.GateHolonomy.gate lnTwo
    linarith

/-- The dressed angle solves the corpus gate equation for every `c >= 0`. -/
theorem dressedGate_solves {c : ℝ} (hc : 0 ≤ c) :
    ResNova.GateHolonomy.gate (dressedAngle c) =
      lnTwo + c * ResNova.GateHolonomy.kappa (ResNova.GateHolonomy.gate (dressedAngle c)) := by
  have hmem := dressedAngle_mem_Icc hc
  exact (dressing_gate_eq_iff_trig hmem.1 hmem.2).2 (dressedAngle_solves c)

/-- Uniqueness: for `c >= 0`, the principal solution of the gate dressing
equation is exactly `dressedAngle c`. -/
theorem dressedAngle_unique {c φ : ℝ} (hc : 0 ≤ c) (h0 : 0 ≤ φ) (hπ : φ ≤ Real.pi)
    (hsol : ResNova.GateHolonomy.gate φ =
      lnTwo + c * ResNova.GateHolonomy.kappa (ResNova.GateHolonomy.gate φ)) :
    φ = dressedAngle c := by
  have htrig : Real.cos φ + c * Real.sin φ = dressingTarget :=
    (dressing_gate_eq_iff_trig h0 hπ).1 hsol
  have hδ0 := couplingAngle_nonneg hc
  have hφδ : couplingAngle c ≤ φ := by
    by_contra hlt
    have hlt' : φ < couplingAngle c := lt_of_not_ge hlt
    have hge := trigResidual_ge_one_of_le hc h0 hlt'.le
    rw [htrig] at hge
    linarith [dressingTarget_lt_one]
  have hstarδ := dressedAngle_ge_couplingAngle hc
  have hstarπ := dressedAngle_lt_pi hc |>.le
  have hφmem : φ ∈ Set.Icc (couplingAngle c) Real.pi := ⟨hφδ, hπ⟩
  have hstarmem : dressedAngle c ∈ Set.Icc (couplingAngle c) Real.pi := ⟨hstarδ, hstarπ⟩
  by_contra hne
  rcases lt_or_gt_of_ne hne with hlt | hgt
  · have hlt' : φ < dressedAngle c := hlt
    have hdec := trigResidual_strictAntiOn hc hφmem hstarmem hlt'
    have hdec2 : Real.cos (dressedAngle c) + c * Real.sin (dressedAngle c) <
        Real.cos φ + c * Real.sin φ := hdec
    have hφeq : Real.cos φ + c * Real.sin φ = dressingTarget := htrig
    have hsteq : Real.cos (dressedAngle c) + c * Real.sin (dressedAngle c) = dressingTarget :=
      dressedAngle_solves c
    linarith
  · have hgt' : dressedAngle c < φ := hgt
    have hdec := trigResidual_strictAntiOn hc hstarmem hφmem hgt'
    have hdec2 : Real.cos φ + c * Real.sin φ <
        Real.cos (dressedAngle c) + c * Real.sin (dressedAngle c) := hdec
    have hφeq : Real.cos φ + c * Real.sin φ = dressingTarget := htrig
    have hsteq : Real.cos (dressedAngle c) + c * Real.sin (dressedAngle c) = dressingTarget :=
      dressedAngle_solves c
    linarith

/-- Required coupling for a prescribed cone angle: the unique `c` compatible
with `theta = ln 2 + c kappa(theta)` on `(0, pi)`. -/
noncomputable def requiredCoupling (φ : ℝ) : ℝ :=
  (ResNova.GateHolonomy.gate φ - lnTwo) / Real.sin φ

theorem requiredCoupling_spec {φ : ℝ} (h0 : 0 < φ) (hπ : φ < Real.pi) :
    ResNova.GateHolonomy.gate φ =
      lnTwo + requiredCoupling φ * ResNova.GateHolonomy.kappa (ResNova.GateHolonomy.gate φ) := by
  have hφ0 : 0 ≤ φ := h0.le
  have hφπ : φ ≤ Real.pi := hπ.le
  have hk := ResNova.GateHolonomy.kappa_gate_eq_sin hφ0 hφπ
  have hsin : 0 < Real.sin φ := Real.sin_pos_of_pos_of_lt_pi h0 hπ
  rw [hk]
  unfold requiredCoupling
  rw [div_mul_cancel₀ _ hsin.ne']
  ring

theorem requiredCoupling_unique {φ c : ℝ} (h0 : 0 < φ) (hπ : φ < Real.pi)
    (h : ResNova.GateHolonomy.gate φ =
      lnTwo + c * ResNova.GateHolonomy.kappa (ResNova.GateHolonomy.gate φ)) :
    c = requiredCoupling φ := by
  have hφ0 : 0 ≤ φ := h0.le
  have hφπ : φ ≤ Real.pi := hπ.le
  have hk := ResNova.GateHolonomy.kappa_gate_eq_sin hφ0 hφπ
  have hsin : 0 < Real.sin φ := Real.sin_pos_of_pos_of_lt_pi h0 hπ
  rw [hk] at h
  have hsub : ResNova.GateHolonomy.gate φ - lnTwo = c * Real.sin φ := by linarith
  unfold requiredCoupling
  rw [hsub, mul_div_cancel_right₀ _ hsin.ne']

end

end ResNova.ThetaDressing

#print axioms ResNova.ThetaDressing.lnTwo_pos
#print axioms ResNova.ThetaDressing.lnTwo_lt_one
#print axioms ResNova.ThetaDressing.dressingTarget_pos
#print axioms ResNova.ThetaDressing.dressingTarget_lt_one
#print axioms ResNova.ThetaDressing.couplingScale_pos
#print axioms ResNova.ThetaDressing.couplingScale_nonneg
#print axioms ResNova.ThetaDressing.couplingScale_sq
#print axioms ResNova.ThetaDressing.one_le_couplingScale
#print axioms ResNova.ThetaDressing.couplingScale_ne_zero
#print axioms ResNova.ThetaDressing.couplingAngle_nonneg
#print axioms ResNova.ThetaDressing.couplingAngle_lt_pi_div_two
#print axioms ResNova.ThetaDressing.couplingAngle_mem_Icc
#print axioms ResNova.ThetaDressing.target_over_scale_pos
#print axioms ResNova.ThetaDressing.target_over_scale_lt_one
#print axioms ResNova.ThetaDressing.target_over_scale_mem_Ioo
#print axioms ResNova.ThetaDressing.residualAngle_pos
#print axioms ResNova.ThetaDressing.residualAngle_lt_pi_div_two
#print axioms ResNova.ThetaDressing.residualAngle_mem_Ioo
#print axioms ResNova.ThetaDressing.dressedAngle_mem_Ioo
#print axioms ResNova.ThetaDressing.dressedAngle_mem_Icc
#print axioms ResNova.ThetaDressing.cos_couplingAngle
#print axioms ResNova.ThetaDressing.sin_couplingAngle
#print axioms ResNova.ThetaDressing.cos_residualAngle
#print axioms ResNova.ThetaDressing.sin_residualAngle
#print axioms ResNova.ThetaDressing.trigResidual_eq
#print axioms ResNova.ThetaDressing.dressedAngle_solves
#print axioms ResNova.ThetaDressing.trigResidual_ge_one_of_le
#print axioms ResNova.ThetaDressing.trigResidual_strictAntiOn
#print axioms ResNova.ThetaDressing.dressedAngle_ge_couplingAngle
#print axioms ResNova.ThetaDressing.dressedAngle_lt_pi
#print axioms ResNova.ThetaDressing.dressing_gate_eq_iff_trig
#print axioms ResNova.ThetaDressing.dressedGate_solves
#print axioms ResNova.ThetaDressing.dressedAngle_unique
#print axioms ResNova.ThetaDressing.requiredCoupling_spec
#print axioms ResNova.ThetaDressing.requiredCoupling_unique
