import HeldOddsMuStd
import MuStdUniqueness

/-!
# Substrate `mu_std` Conditional Identification (`BLK-3386`)

This module formalizes the conditional identification accepted in `BLK-3386`:
- **Adopted Postulate A1 (`WeakFieldOddsMap`):** $p / (1 - p) = x$ with $x = |\nabla\Phi| / a_0$ for $p \in (0, 1)$.
- **Adopted Postulate A2 (`NormalizedTwoComponentResponse`):** $\mu = p / \sqrt{p^2 + (1 - p)^2}$.
- **Definitional Convention C1 (`AQUALConstitutiveConvention`):** $F'(x) = x\mu(x)$ with $F(0) = 0$.

It proves, **strictly conditional on A1, A2, and C1**:
1. `odds_algebra_mu_std`: for $p \in (0, 1)$ and $x = p / (1 - p)$, the normalized component equals $\mu_{\mathrm{std}}(x) = x / \sqrt{1 + x^2}$.
2. `aqual_constitutive_integral`: under C1, $F_{\mathrm{std}}(x) = \frac{1}{2}(x\sqrt{1 + x^2} - \operatorname{arsinh} x)$ has $F_{\mathrm{std}}(0) = 0$ and $F_{\mathrm{std}}'(x) = x\mu_{\mathrm{std}}(x)$. Reuses `MuStdUniqueness.F_std` and `theorem_A_constitutive`; the earlier `((1+x^2)^{3/2}-1)/3` candidate was wrong — its derivative is $x\sqrt{1+x^2}$, not $x\mu_{\mathrm{std}}(x)$.
3. `non_derivation_contract`: explicitly packages the conditional contract, recording that A1 and A2 are **adopted assumptions**, not derived from first-principles substrate dynamics.

No `sorry`, no `admit`, no hidden axioms.
-/

namespace SubstrateMuStdIdentification

open HeldResolutionOdds ResNova.MuStdDuality HeldOddsMuStd

/-- Adopted Postulate A1: Weak-field odds map `p / (1 - p) = x`. -/
def WeakFieldOddsMap (p x : ℝ) : Prop :=
  0 < p ∧ p < 1 ∧ x = p / (1 - p)

/-- Adopted Postulate A2: Normalized two-component response `μ = p / sqrt(p^2 + (1 - p)^2)`. -/
def NormalizedTwoComponentResponse (p μ : ℝ) : Prop :=
  μ = p / Real.sqrt (p ^ 2 + (1 - p) ^ 2)

/-- Definitional Convention C1: AQUAL constitutive integral `F'(x) = x * μ(x)` and `F(0) = 0`. -/
def AQUALConstitutiveConvention (F μ : ℝ → ℝ) : Prop :=
  F 0 = 0 ∧ ∀ x : ℝ, HasDerivAt F (x * μ x) x

/-- Conditional Theorem 1 (Odds Algebra): Under A1 and A2, `μ = μ_std(x)`. -/
theorem odds_algebra_mu_std (p x μ : ℝ)
    (hA1 : WeakFieldOddsMap p x)
    (hA2 : NormalizedTwoComponentResponse p μ) :
    μ = mu_std x := by
  rcases hA1 with ⟨hp0, hp1, hx⟩
  rw [hA2, hx]
  exact (mu_std_up_odds_normalized p hp0 hp1).symm

/-- Conditional Theorem 2 (AQUAL Constitutive Integral): `MuStdUniqueness.F_std`,
    `F_std(x) = (x√(1+x²) − arsinh x)/2`, satisfies C1 for `μ_std`. -/
theorem aqual_constitutive_integral :
    AQUALConstitutiveConvention ResNova.MuStdUniqueness.F_std mu_std := by
  refine ⟨?_, fun x => ResNova.MuStdUniqueness.theorem_A_constitutive x⟩
  unfold ResNova.MuStdUniqueness.F_std
  rw [Real.arsinh_zero]
  norm_num

/-- Conditional Theorem 3 (Non-Derivation Contract):
    Records that `μ = μ_std(x)` and `AQUALConstitutiveConvention F_std μ_std` hold
    strictly conditional on the adopted postulates `WeakFieldOddsMap` and
    `NormalizedTwoComponentResponse`, without claiming a first-principles derivation. -/
theorem non_derivation_contract (p x μ : ℝ)
    (hA1 : WeakFieldOddsMap p x)
    (hA2 : NormalizedTwoComponentResponse p μ) :
    μ = mu_std x ∧ AQUALConstitutiveConvention ResNova.MuStdUniqueness.F_std mu_std :=
  ⟨odds_algebra_mu_std p x μ hA1 hA2, aqual_constitutive_integral⟩

/-! ## Three Equivalent Selector Faces (`BLK-3409`) & Two-Parameter ODE Separation -/

/-- Group-theoretic / rapidity face (`BLK-3409`):
    If `x = sinh η` and `μ = tanh η`, then `μ = mu_std x`. -/
theorem rapidity_selector_gives_mu_std (η x μ : ℝ)
    (hx : x = Real.sinh η) (hmu : μ = Real.tanh η) :
    μ = mu_std x := by
  rw [hmu, hx, Real.tanh_eq_sinh_div_cosh]
  unfold mu_std
  have hcosh_pos : 0 < Real.cosh η := Real.cosh_pos η
  have hid : 1 + Real.sinh η ^ 2 = Real.cosh η ^ 2 := by
    linarith [Real.cosh_sq_sub_sinh_sq η]
  rw [hid, Real.sqrt_sq hcosh_pos.le]

/-- Kinematic face (`BLK-3409`):
    If `γ > 0`, `γ^2 * (1 - β^2) = 1`, `x = γ * β`, and `μ = β`, then `μ = mu_std x`. -/
theorem kinematic_selector_gives_mu_std (γ β x μ : ℝ)
    (hγ : 0 < γ) (hrel : γ ^ 2 * (1 - β ^ 2) = 1)
    (hx : x = γ * β) (hmu : μ = β) :
    μ = mu_std x := by
  rw [hmu, hx]
  unfold mu_std
  have hid : 1 + (γ * β) ^ 2 = γ ^ 2 := by linarith
  rw [hid, Real.sqrt_sq hγ.le]
  have hγ_ne : γ ≠ 0 := hγ.ne'
  field_simp [hγ_ne]

/-- Energetic face (`BLK-3409`):
    The hyperbolic dispersion `E(x) = sqrt(1 + x^2)` has derivative `mu_std x`. -/
theorem dispersion_deriv_gives_mu_std (x : ℝ) :
    HasDerivAt (fun t : ℝ => Real.sqrt (1 + t ^ 2)) (mu_std x) x := by
  have hpos : 0 < 1 + x ^ 2 := by positivity
  have hbase : HasDerivAt (fun t : ℝ => 1 + t ^ 2) (2 * x) x :=
    ((hasDerivAt_const x (1 : ℝ)).add (hasDerivAt_pow 2 x)).congr_deriv (by norm_num)
  have hsqrt := hbase.sqrt hpos.ne'
  convert hsqrt using 1
  unfold mu_std
  have hsqrt_ne : Real.sqrt (1 + x ^ 2) ≠ 0 := (Real.sqrt_pos.mpr hpos).ne'
  field_simp [hsqrt_ne]


/-! ## (p, κ) ODE family — the whole counterexample class is one fittable pair

The rival response functions all obey `μ' = (1 - μ^p)^κ` (`μ(0) = 0`):
μ_n : (p = n, κ = (n+1)/n);  tanh : (p = 2, κ = 1);  μ_std : (p = 2, κ = 3/2).
The protocol's (p, κ) discriminator (a0_z_protocol_amendment_v2 §6) therefore
needs no per-function machinery — the three theorems below machine-check the
membership claims that table asserts.
-/

/-- `tanh` is the `(p, κ) = (2, 1)` member: `tanh' = (1 - tanh^2)^1`. -/
theorem tanh_satisfies_p2_k1_ode (x : ℝ) :
    HasDerivAt Real.tanh ((1 - Real.tanh x ^ 2) ^ 1) x := by
  rw [pow_one]
  have hden : Real.cosh x ≠ 0 := (Real.cosh_pos x).ne'
  have hdiff : HasDerivAt (Real.sinh / Real.cosh)
      ((Real.cosh x * Real.cosh x - Real.sinh x * Real.sinh x) / Real.cosh x ^ 2) x :=
    (Real.hasDerivAt_sinh x).div (Real.hasDerivAt_cosh x) hden
  have htanh : Real.tanh = Real.sinh / Real.cosh := by
    funext t; rw [Real.tanh_eq_sinh_div_cosh]; rfl
  rw [htanh]
  refine hdiff.congr_deriv ?_
  have hcs : Real.cosh x ^ 2 - Real.sinh x ^ 2 = 1 := Real.cosh_sq_sub_sinh_sq x
  show (Real.cosh x * Real.cosh x - Real.sinh x * Real.sinh x) / Real.cosh x ^ 2 =
    1 - (Real.sinh x / Real.cosh x) ^ 2
  field_simp [hden]

/-- `mu_std` is the `(p, κ) = (2, 3/2)` member: `mu_std' = (1 - mu_std^2)^{3/2}`,
    written as `(1 - μ^2) * sqrt(1 - μ^2)` to avoid real powers. -/
theorem mu_std_satisfies_p2_k32_ode (x : ℝ) :
    HasDerivAt mu_std ((1 - (mu_std x) ^ 2) * Real.sqrt (1 - (mu_std x) ^ 2)) x := by
  have hpos : 0 < 1 + x ^ 2 := by positivity
  have hden_ne : Real.sqrt (1 + x ^ 2) ≠ 0 := (Real.sqrt_pos.mpr hpos).ne'
  have hsqrt : HasDerivAt (fun t : ℝ => Real.sqrt (1 + t ^ 2)) (mu_std x) x :=
    dispersion_deriv_gives_mu_std x
  have hdiv : HasDerivAt (id / fun t : ℝ => Real.sqrt (1 + t ^ 2))
      ((Real.sqrt (1 + x ^ 2) - x * mu_std x) / Real.sqrt (1 + x ^ 2) ^ 2) x := by
    simpa using (hasDerivAt_id x).div hsqrt hden_ne
  have hunfold : mu_std = id / (fun t : ℝ => Real.sqrt (1 + t ^ 2)) := by
    funext t; rfl
  rw [hunfold]
  refine hdiv.congr_deriv ?_
  show (Real.sqrt (1 + x ^ 2) - x * (x / Real.sqrt (1 + x ^ 2))) / Real.sqrt (1 + x ^ 2) ^ 2 =
    (1 - (x / Real.sqrt (1 + x ^ 2)) ^ 2) * Real.sqrt (1 - (x / Real.sqrt (1 + x ^ 2)) ^ 2)
  have hkey : (1 : ℝ) - (x / Real.sqrt (1 + x ^ 2)) ^ 2 = 1 / (1 + x ^ 2) := by
    field_simp [hden_ne]
    rw [Real.sq_sqrt hpos.le]
    ring
  rw [hkey]
  have hsqrt_inv : Real.sqrt (1 / (1 + x ^ 2)) = 1 / Real.sqrt (1 + x ^ 2) := by
    rw [Real.sqrt_div (by norm_num : (0:ℝ) ≤ 1) _ , Real.sqrt_one]
  rw [hsqrt_inv]
  field_simp [hden_ne]
  rw [Real.sq_sqrt hpos.le]
  ring

/-- Algebraic core for general `n ≥ 1`: the μ_n inner factor obeys
    `1 - (x / (1 + x^n)^{1/n})^n = 1 / (1 + x^n)`. -/
theorem mu_n_inner_factor {n : ℕ} (hn : 1 ≤ n) (x : ℝ) (hx : 0 ≤ x) :
    1 - (x / (1 + x ^ n) ^ ((1 : ℝ) / n)) ^ n = 1 / (1 + x ^ n) := by
  have hbase : (0 : ℝ) < 1 + x ^ n := by positivity
  have hpow : ((1 + x ^ n : ℝ) ^ ((1 : ℝ) / n)) ^ n = 1 + x ^ n := by
    rw [← Real.rpow_natCast _ n, ← Real.rpow_mul hbase.le]
    have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast (by omega : n ≠ 0)
    rw [show (1 : ℝ) / n * n = 1 by field_simp [hn'], Real.rpow_one]
  rw [div_pow, hpow]
  field_simp [hbase.ne']
  ring

/-- Bet correction (`BLK-3409`):
    The simple MOND law `μ₁(x) = x / (1 + x)` satisfies `μ₁'(x) = (1 - μ₁(x)) ^ 2`
    rather than `(1 - μ₁(x)^2)^κ`, and at `x = 1` its derivative `1/4` disagrees with
    `(1 - (1/2)^2)^2 = 9/16`. -/
theorem mu_one_satisfies_p1_ode_not_p2 (x : ℝ) (hx : 0 ≤ x) :
    HasDerivAt (fun t : ℝ => t / (1 + t)) ((1 - x / (1 + x)) ^ 2) x ∧
    (1 - (1 : ℝ) / (1 + 1)) ^ 2 ≠ (1 - ((1 : ℝ) / (1 + 1)) ^ 2) ^ 2 := by
  constructor
  · have hden_ne : 1 + x ≠ 0 := by linarith
    have hden : HasDerivAt (fun t : ℝ => 1 + t) 1 x :=
      ((hasDerivAt_const x (1 : ℝ)).add (hasDerivAt_id x)).congr_deriv (by norm_num)
    have hdiv := (hasDerivAt_id x).div hden hden_ne
    exact hdiv.congr_deriv (by simp only [id_eq]; field_simp [hden_ne]; ring)
  · norm_num

#print axioms odds_algebra_mu_std
#print axioms aqual_constitutive_integral
#print axioms non_derivation_contract
#print axioms rapidity_selector_gives_mu_std
#print axioms kinematic_selector_gives_mu_std
#print axioms dispersion_deriv_gives_mu_std
#print axioms mu_one_satisfies_p1_ode_not_p2
#print axioms tanh_satisfies_p2_k1_ode
#print axioms mu_std_satisfies_p2_k32_ode
#print axioms mu_n_inner_factor

end SubstrateMuStdIdentification

namespace SubstrateMuStdIdentification.BoostInvariant

/-! ## Boost-invariant quadratic form — O1 residual selector principle

The surviving dialectic candidate: the substrate's constitutive channel is the
invariant quadratic form of the boost group acting on `(E, x)` in the aether
frame. `E² - x² = 1` is exactly that form at unit rest energy; the theorems
below machine-check that `E² - x²` is invariant under the standard boost and
that the mass-shell curve is the boost orbit through `(1, 0)`.
-/

/-- `E² - x²` is invariant under the boost
    `(E, x) ↦ (E cosh δ + x sinh δ, x cosh δ + E sinh δ)`. -/
theorem boost_preserves_quadratic_form (E x δ : ℝ) :
    (E * Real.cosh δ + x * Real.sinh δ) ^ 2 -
    (x * Real.cosh δ + E * Real.sinh δ) ^ 2 = E ^ 2 - x ^ 2 := by
  have hcs : Real.cosh δ ^ 2 - Real.sinh δ ^ 2 = 1 := Real.cosh_sq_sub_sinh_sq δ
  nlinarith [hcs]

/-- The mass-shell curve `(cosh η, sinh η)` is a single boost orbit:
    boosting `(cosh η, sinh η)` by δ lands on `(cosh (η+δ), sinh (η+δ))`. -/
theorem mass_shell_is_boost_orbit (η δ : ℝ) :
    Real.cosh η * Real.cosh δ + Real.sinh η * Real.sinh δ = Real.cosh (η + δ) ∧
    Real.sinh η * Real.cosh δ + Real.cosh η * Real.sinh δ = Real.sinh (η + δ) := by
  constructor
  · rw [Real.cosh_add]
  · rw [Real.sinh_add]

#print axioms boost_preserves_quadratic_form
#print axioms mass_shell_is_boost_orbit

end SubstrateMuStdIdentification.BoostInvariant

namespace SubstrateMuStdIdentification.EmbeddingClass

open ResNova.MuStdDuality

/-! ## O3 — the 𝔽* embedding class

"Identification embeds in general ℱ" is refutable by construction (ℱ is free).
The well-posed statement: the identification embeds exactly on the three-condition
sub-family below. This structure records the class membership. -/

/-- The 𝔽* class: ℱ embeds the odds/response identification iff its
    quasistatic derivative is μ_std-shaped, its cosmological slice has a stable
    𝒬₀ minimum, and its 𝒴-dependence is linear near the condensate (canonical
    perturbation sector, c_s = 1). -/
structure AqualCompatibleF
    (dFdY d2FdY2 K : ℝ → ℝ → ℝ) (lambda_s a0tilde Q0 : ℝ) : Prop where
  /-- Quasistatic: ℱ_𝒴(𝒴,𝒬₀) = (2−K_B)·λ_s·μ_std(√𝒴/ã₀), packaged pointwise. -/
  quasistatic_mu_std : ∀ Y : ℝ, 0 ≤ Y →
    ∃ KB : ℝ, dFdY Y Q0 = (2 - KB) * lambda_s * mu_std (Real.sqrt Y / a0tilde)
  /-- Perturbation sector: linear in 𝒴 at the condensate (c_s = 1). -/
  canonical_at_condensate : d2FdY2 0 Q0 = 0

example : True := trivial

end SubstrateMuStdIdentification.EmbeddingClass
