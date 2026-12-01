import Mathlib.Analysis.Convex.Deriv
import Mathlib.Analysis.SpecialFunctions.Gamma.Digamma
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.NumberTheory.Harmonic.Bounds

/-!
# Growth of the digamma function on the positive reals

On `[1, ∞)`, `‖ψ(x)‖ ≤ γ + 1 + log x`, and therefore
`‖ψ(x)‖ ≤ (γ + 1) (1 + x)`.

Log-convexity of `Γ` makes `ψ` monotone on `(0, ∞)`. The values at the positive
integers are `-γ + Hₙ`, and `Hₙ ≤ 1 + log n`.

This bounds `ψ` on the positive real axis. It does not bound `ψ` on the line
`Re = 1` at nonzero height, and it does not bound `ξ′/ξ` on a horizontal segment.
-/

namespace Rebuild.DigammaGrowth

open Complex Real Nat Set

local notation "γ" => Real.eulerMascheroniConstant

/-- A real derivative that agrees with a complex derivative along `ℝ` is that
complex derivative. Copied from the private lemma in `Harmonic/GammaDeriv`. -/
private lemma HasDerivAt.complex_of_real {f : ℂ → ℂ} {g : ℝ → ℝ} {g' s : ℝ}
    (hf : DifferentiableAt ℂ f s) (hg : HasDerivAt g g' s) (hfg : ∀ t : ℝ, f ↑t = ↑(g t)) :
    HasDerivAt f ↑g' s := by
  refine HasDerivAt.congr_deriv hf.hasDerivAt ?_
  rw [← (funext hfg ▸ hf.hasDerivAt.comp_ofReal.deriv :)]
  exact hg.ofReal_comp.deriv

private lemma gamma_ne_neg_nat {y : ℝ} (hy : 0 < y) (m : ℕ) : y ≠ -m := by
  refine ne_of_gt ?_
  calc
    -(m : ℝ) ≤ 0 := by simp [Nat.cast_nonneg]
    _ < y := hy

/-- On the positive reals, complex digamma is the derivative of `log ∘ Γ`. -/
theorem digamma_eq_deriv_log_Gamma {x : ℝ} (hx : 0 < x) :
    digamma (x : ℂ) = ↑(deriv (Real.log ∘ Real.Gamma) x) := by
  have hdiffC : DifferentiableAt ℂ Complex.Gamma (x : ℂ) :=
    Complex.differentiableAt_Gamma _ fun m => by exact_mod_cast gamma_ne_neg_nat hx m
  have hdiffR : DifferentiableAt ℝ Real.Gamma x :=
    Real.differentiableAt_Gamma fun m => gamma_ne_neg_nat hx m
  have hGpos : Real.Gamma x ≠ 0 := (Real.Gamma_pos_of_pos hx).ne'
  have hderivC : HasDerivAt Complex.Gamma (↑(deriv Real.Gamma x)) (x : ℂ) :=
    HasDerivAt.complex_of_real hdiffC hdiffR.hasDerivAt Complex.Gamma_ofReal
  have hlog : HasDerivAt (Real.log ∘ Real.Gamma) (deriv Real.Gamma x / Real.Gamma x) x :=
    hdiffR.hasDerivAt.log hGpos
  rw [digamma_def, logDeriv_apply, hderivC.deriv, hlog.deriv, Complex.Gamma_ofReal]
  exact (ofReal_div (deriv Real.Gamma x) (Real.Gamma x)).symm

/-- `ψ(n + 1) = -γ + Hₙ`. -/
theorem digamma_nat_succ (n : ℕ) :
    digamma ((n + 1 : ℕ) : ℂ) = -γ + harmonic n := by
  have hfac : (n ! : ℂ) ≠ 0 := by exact_mod_cast Nat.factorial_ne_zero n
  have hcast : ((n + 1 : ℕ) : ℂ) = (n : ℂ) + 1 := by push_cast; rfl
  rw [digamma_def, logDeriv_apply, hcast, Complex.deriv_Gamma_nat, Complex.Gamma_nat_eq_factorial]
  field_simp [hfac]

theorem deriv_log_Gamma_nat_succ (n : ℕ) :
    deriv (Real.log ∘ Real.Gamma) ((n + 1 : ℕ) : ℝ) = -γ + harmonic n := by
  have hx : 0 < ((n + 1 : ℕ) : ℝ) := by positivity
  have h := digamma_eq_deriv_log_Gamma hx
  have hn : digamma ((n + 1 : ℕ) : ℂ) = ↑(deriv (Real.log ∘ Real.Gamma) ((n + 1 : ℕ) : ℝ)) := by
    simpa using h
  rw [digamma_nat_succ] at hn
  exact_mod_cast hn.symm

private lemma differentiable_log_Gamma {y : ℝ} (hy : 0 < y) :
    DifferentiableAt ℝ (Real.log ∘ Real.Gamma) y := by
  have hdiffR : DifferentiableAt ℝ Real.Gamma y :=
    Real.differentiableAt_Gamma fun m => gamma_ne_neg_nat hy m
  exact (hdiffR.hasDerivAt.log (Real.Gamma_pos_of_pos hy).ne').differentiableAt

private lemma monotoneOn_deriv_log_Gamma :
    MonotoneOn (deriv (Real.log ∘ Real.Gamma)) (Ioi 0) :=
  Real.convexOn_log_Gamma.monotoneOn_deriv fun _ hy =>
    differentiable_log_Gamma (mem_Ioi.mp hy)

/-- On `[1, ∞)`, `‖ψ(x)‖ ≤ γ + 1 + log x`. -/
theorem norm_digamma_le_log {x : ℝ} (hx : 1 ≤ x) :
    ‖digamma (x : ℂ)‖ ≤ γ + 1 + Real.log x := by
  have hx0 : 0 < x := by linarith
  have hmono := monotoneOn_deriv_log_Gamma
  set n : ℕ := ⌊x⌋₊
  have hn1 : 1 ≤ n := (Nat.one_le_floor_iff x).mpr hx
  have hnpos : 0 < (n : ℝ) := by exact_mod_cast hn1
  have hxle : x ≤ (n + 1 : ℝ) := le_of_lt (Nat.lt_floor_add_one x)
  have hone : (1 : ℝ) ∈ Ioi 0 := by simp
  have hxI : x ∈ Ioi 0 := mem_Ioi.mpr hx0
  have hnat : (n + 1 : ℝ) ∈ Ioi 0 := mem_Ioi.mpr (by positivity)
  have hlow : deriv (Real.log ∘ Real.Gamma) 1 ≤ deriv (Real.log ∘ Real.Gamma) x :=
    hmono hone hxI hx
  have hhigh : deriv (Real.log ∘ Real.Gamma) x ≤ deriv (Real.log ∘ Real.Gamma) (n + 1) :=
    hmono hxI hnat hxle
  have h1 : deriv (Real.log ∘ Real.Gamma) 1 = -γ := by
    simpa using deriv_log_Gamma_nat_succ 0
  have hnatv : deriv (Real.log ∘ Real.Gamma) (n + 1 : ℝ) = -γ + harmonic n := by
    simpa [Nat.cast_add, Nat.cast_one] using deriv_log_Gamma_nat_succ n
  have hH : (harmonic n : ℝ) ≤ 1 + Real.log (n : ℝ) := harmonic_le_one_add_log n
  have hlogn : Real.log (n : ℝ) ≤ Real.log x :=
    Real.log_le_log hnpos (Nat.floor_le (by linarith : (0 : ℝ) ≤ x))
  have hγpos : 0 < γ := lt_trans (by norm_num) Real.one_half_lt_eulerMascheroniConstant
  have hd_low : -γ ≤ deriv (Real.log ∘ Real.Gamma) x := by simpa [h1] using hlow
  have hd_high : deriv (Real.log ∘ Real.Gamma) x ≤ 1 + Real.log x := by
    calc
      deriv (Real.log ∘ Real.Gamma) x ≤ -γ + harmonic n := by simpa [hnatv] using hhigh
      _ ≤ harmonic n := by linarith
      _ ≤ 1 + Real.log (n : ℝ) := hH
      _ ≤ 1 + Real.log x := by linarith
  have hlog0 : 0 ≤ Real.log x := Real.log_nonneg hx
  have hd_high' : deriv (Real.log ∘ Real.Gamma) x ≤ γ + 1 + Real.log x := by
    refine hd_high.trans ?_
    linarith
  rw [digamma_eq_deriv_log_Gamma hx0, Complex.norm_real, Real.norm_eq_abs, abs_le]
  refine ⟨?_, hd_high'⟩
  linarith

/-- The same bound is linear: `‖ψ(x)‖ ≤ (γ + 1) (1 + x)` for `x ≥ 1`. -/
theorem norm_digamma_le_linear {x : ℝ} (hx : 1 ≤ x) :
    ‖digamma (x : ℂ)‖ ≤ (γ + 1) * (1 + x) := by
  refine (norm_digamma_le_log hx).trans ?_
  have hlogx : Real.log x ≤ x := Real.log_le_self (by linarith)
  have hγ : 0 ≤ γ := le_of_lt (lt_trans (by norm_num) Real.one_half_lt_eulerMascheroniConstant)
  have hdiff : (γ + 1) * (1 + x) - (γ + 1 + x) = γ * x := by ring
  have hnonneg : 0 ≤ γ * x := mul_nonneg hγ (by linarith)
  linarith

#print axioms Rebuild.DigammaGrowth.norm_digamma_le_log
#print axioms Rebuild.DigammaGrowth.norm_digamma_le_linear

end Rebuild.DigammaGrowth
