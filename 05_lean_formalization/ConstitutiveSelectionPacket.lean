import Mathlib.Analysis.SpecialFunctions.Arsinh
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Tactic

/-!
# H1 — Constitutive μ_std selection packet

## Method

Constitutive inputs that select μ_std are stated as hypotheses.
Implications are theorems. Leftovers are predictions.

## Constitutive inputs (H1)

* **Postulate R (celerity form):** the interpolating family is
  `μ_C(x) = x/√(C²+x²)` (integration of rapidity conjugacy).
* **Normalization:** `μ′(0) = 1`, equivalently `C = 1`.

## Theorem

`C = 1` ∧ family `μ_C` ⟹ `μ = μ_std`.

Also: chiral Fisher identity `F′² · ℐ_±(μ_std) = x⁴` for
`F′(x) = x²/√(1+x²)`, and uniqueness on `0 < m < 1`:
`(x·m)² · ℐ_±(m) = x⁴ ↔ m = μ_std(x)`.

## Predictions

* P1: any admissible constitutive law realizing Postulate R + μ′(0)=1
  must yield μ_std.
* P2: measured μ at the crossover must match x/√(1+x²), not x/(1+x).

## Non-claims

* Postulate R is not derived from the AeST action here.
* Odd Fisher exponents k=3,5 are out of scope (even branch only).

`0 sorry`.
-/

namespace ResNova.ConstitutiveSelectionPacket

open Real

noncomputable section

def mu_std (x : ℝ) : ℝ := x / Real.sqrt (1 + x ^ 2)
def mu_fam (C x : ℝ) : ℝ := x / Real.sqrt (C ^ 2 + x ^ 2)
def F_std_deriv (x : ℝ) : ℝ := x ^ 2 / Real.sqrt (1 + x ^ 2)
def fisherChiral (m : ℝ) : ℝ := 1 / (1 - m ^ 2)

theorem mu_fam_one (x : ℝ) : mu_fam 1 x = mu_std x := by
  simp [mu_fam, mu_std]

/-- Normalization C=1 selects μ_std from the celerity family. -/
theorem normalization_selects_mu_std (C : ℝ) (hC : C = 1) (x : ℝ) :
    mu_fam C x = mu_std x := by
  subst C
  exact mu_fam_one x

/-- Slope at origin of μ_C is 1/C. -/
theorem mu_fam_deriv_at_zero (C : ℝ) (hC : 0 < C) :
    HasDerivAt (mu_fam C) (1 / C) 0 := by
  have hpoly : HasDerivAt (fun y : ℝ => C ^ 2 + y ^ 2) (2 * (0 : ℝ)) 0 := by
    simpa using ((hasDerivAt_pow 2 (0 : ℝ)).const_add (C ^ 2))
  have hpos : (0 : ℝ) < C ^ 2 + (0 : ℝ) ^ 2 := by positivity
  have hroot := hpoly.sqrt hpos.ne'
  have hnum : HasDerivAt (fun y : ℝ => y) 1 (0 : ℝ) := hasDerivAt_id 0
  have h := hnum.div hroot (Real.sqrt_ne_zero'.mpr hpos)
  have hsq : Real.sqrt (C ^ 2 + (0 : ℝ) ^ 2) = C := by
    norm_num [Real.sqrt_sq hC.le]
  rw [hsq] at h
  have hval : (1 * C - 0 * (2 * (0 : ℝ) / (2 * C))) / C ^ 2 = 1 / C := by
    field_simp
    ring
  rw [hval] at h
  exact h

/-- μ′(0)=1 forces C=1. -/
theorem mu_prime_zero_forces_C_one (C : ℝ) (hC : 0 < C)
    (h : HasDerivAt (mu_fam C) 1 0) : C = 1 := by
  have := (mu_fam_deriv_at_zero C hC).unique h
  field_simp at this
  linarith

/-- Combined selection: Postulate-R family + μ′(0)=1 ⇒ μ_std. -/
theorem constitutive_selection (C : ℝ) (hC : 0 < C)
    (hnorm : HasDerivAt (mu_fam C) 1 0) (x : ℝ) :
    mu_fam C x = mu_std x := by
  have hC1 := mu_prime_zero_forces_C_one C hC hnorm
  exact normalization_selects_mu_std C hC1 x

private lemma sq_sqrt_one_add (x : ℝ) :
    Real.sqrt (1 + x ^ 2) ^ 2 = 1 + x ^ 2 :=
  sq_sqrt (by positivity : (0 : ℝ) ≤ 1 + x ^ 2)

/-- Fisher identity for μ_std. -/
theorem fisher_identity (x : ℝ) :
    F_std_deriv x ^ 2 * fisherChiral (mu_std x) = x ^ 4 := by
  have hsq := sq_sqrt_one_add x
  have hmu2 : mu_std x ^ 2 = x ^ 2 / (1 + x ^ 2) := by
    rw [mu_std, div_pow, hsq]
  have hfis : fisherChiral (mu_std x) = 1 + x ^ 2 := by
    rw [fisherChiral, hmu2,
      show (1 : ℝ) - x ^ 2 / (1 + x ^ 2) = 1 / (1 + x ^ 2) by field_simp; ring,
      one_div_one_div]
  have hFd : F_std_deriv x ^ 2 = (x ^ 2) ^ 2 / (1 + x ^ 2) := by
    rw [F_std_deriv, div_pow, hsq]
  rw [hFd, hfis]
  field_simp

/-- On 0<m<1, Fisher identity ↔ m = μ_std(x). -/
theorem fisher_uniqueness {x m : ℝ} (hx : 0 < x) (hm : 0 < m) (hm1 : m < 1) :
    (x * m) ^ 2 * fisherChiral m = x ^ 4 ↔ m = mu_std x := by
  have hden : 1 - m ^ 2 ≠ 0 := by nlinarith
  have hs : 0 < Real.sqrt (1 + x ^ 2) := by positivity
  have hsq := sq_sqrt_one_add x
  constructor
  · intro h
    rw [fisherChiral] at h
    have h' : m ^ 2 = x ^ 2 * (1 - m ^ 2) := by
      field_simp at h; linarith [h]
    have hm2 : m ^ 2 * (1 + x ^ 2) = x ^ 2 := by linear_combination h'
    have : m * Real.sqrt (1 + x ^ 2) = x := by
      have hsq2 : (m * Real.sqrt (1 + x ^ 2)) ^ 2 = x ^ 2 := by
        calc (m * Real.sqrt (1 + x ^ 2)) ^ 2
            = m ^ 2 * (1 + x ^ 2) := by rw [mul_pow, hsq]
          _ = x ^ 2 := hm2
      have hnonneg : 0 ≤ m * Real.sqrt (1 + x ^ 2) := by positivity
      have hxpos : 0 < x := hx
      exact (sq_eq_sq₀ hnonneg hxpos.le).mp hsq2
    calc m = x / Real.sqrt (1 + x ^ 2) := by
          field_simp [hs.ne'] at this ⊢; linarith [this]
      _ = mu_std x := rfl
  · intro h
    subst m
    have hF : F_std_deriv x = x * mu_std x := by
      unfold F_std_deriv mu_std
      field_simp [hs.ne']
    have hid := fisher_identity x
    rw [← hF]
    exact hid

def postulate_R_derived_from_action : Prop := False
theorem postulate_R_not_derived : ¬ postulate_R_derived_from_action :=
  fun h => nomatch h

theorem h1_ledger (C : ℝ) (hC : 0 < C)
    (hnorm : HasDerivAt (mu_fam C) 1 0) (x : ℝ) (_hx : 0 < x) :
    mu_fam C x = mu_std x ∧
    F_std_deriv x ^ 2 * fisherChiral (mu_std x) = x ^ 4 ∧
    ¬ postulate_R_derived_from_action :=
  ⟨constitutive_selection C hC hnorm x, fisher_identity x, postulate_R_not_derived⟩

end

end ResNova.ConstitutiveSelectionPacket
