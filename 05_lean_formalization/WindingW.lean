/-
Provenance: promoted to Res-Nova canon by the Chyren import triage (2026-12-02).
Source: lean/BSD_WINDING_2026-11-24/WindingW.lean (Chyren import quarantine: imports/chyren_2026-12-01)
Adjudication: compiler PASS against the canon pin (leanprover/lean4:v4.33.0-rc1, Mathlib 5eec30bc); axiom audit CLEAN (9/9 declarations printed; axioms within {propext, Classical.choice, Quot.sound}; no sorry).
-/

import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Data.Real.Sqrt
import Mathlib.Data.Complex.Basic
import Mathlib.Order.Filter.Basic
import Mathlib.Topology.Order.Basic
import Mathlib.Topology.Instances.Real.Lemmas
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Push

/-!
# W(E): structural properties & local RH ⇔ Hasse (P2 / BSD track)

Only a_p data enters, as a sequence `a : ℕ → ℤ`.

Outside results are taken as explicit **hypotheses**, never as axioms:
* `hTate`: isogenous curves have equal a_p (Tate).
* `hConrad`: if the limit exists, it equals the analytic rank (Goldfeld / Conrad).
* `hP2`: the BSD rank postulate.

Also proves `pole_on_circle_iff` and its corollary `local_RH_iff_hasse`: for a prime `p`
and Frobenius trace `a_p`, both roots of the local Euler factor `1 - a_p u + p u²` lie on
the local critical circle `|u|² = 1/p` iff `|a_p| ≤ 2√p` (Hasse's bound).
-/

namespace Rebuild.WindingW

open Real Filter Topology Complex

/-- Truncated prime-loop sum. -/
noncomputable def S (a : ℕ → ℤ) (X : ℕ) : ℝ :=
  ∑ p ∈ (Finset.range (X + 1)).filter Nat.Prime, (a p : ℝ) * Real.log p / p

/-- W_X(a) := ½ − S_X(a) / log X. -/
noncomputable def WX (a : ℕ → ℤ) (X : ℕ) : ℝ := 1 / 2 - S a X / Real.log X

/-- Well-definedness on a_p data: W depends on the curve only through its a_p.
Combined with Tate (equal a_p across an isogeny class), this gives isogeny invariance. -/
theorem WX_congr {a b : ℕ → ℤ} (h : ∀ p, Nat.Prime p → a p = b p) (X : ℕ) :
    WX a X = WX b X := by
  unfold WX S
  congr 2
  apply Finset.sum_congr rfl
  intro p hp
  rw [h p (Finset.mem_filter.mp hp).2]

/-- Isogeny invariance, with Tate's theorem as an explicit hypothesis. -/
theorem WX_isogeny_invariant {Curve : Type*} (ap : Curve → ℕ → ℤ) (Isog : Curve → Curve → Prop)
    (hTate : ∀ E E', Isog E E' → ∀ p, Nat.Prime p → ap E p = ap E' p)
    {E E' : Curve} (h : Isog E E') (X : ℕ) : WX (ap E) X = WX (ap E') X :=
  WX_congr (hTate E E' h) X

/-- Ш-blindness: if two curves share a_p, W cannot tell them apart, whatever their Ш. -/
theorem WX_sha_blind {Curve : Type*} (ap : Curve → ℕ → ℤ) (sha : Curve → ℕ)
    {E E' : Curve} (h : ∀ p, Nat.Prime p → ap E p = ap E' p) (_hsha : sha E ≠ sha E') (X : ℕ) :
    WX (ap E) X = WX (ap E') X :=
  WX_congr h X

/-- Conditional H2 (P2 → H2): if W_X converges to a limit `w`, the limit equals the analytic
rank (`hConrad`), and analytic rank = algebraic rank (`hP2`, BSD), then `w` is the rank. -/
theorem P2_implies_H2 {Curve : Type*} (ap : Curve → ℕ → ℤ) (anRank algRank : Curve → ℕ)
    (E : Curve) (w : ℝ) (hlim : Tendsto (fun X => WX (ap E) X) atTop (𝓝 w))
    (hConrad : ∀ w', Tendsto (fun X => WX (ap E) X) atTop (𝓝 w') → w' = anRank E)
    (hP2 : anRank E = algRank E) : w = algRank E := by
  rw [hConrad w hlim, hP2]

/-!
## Local RH for an elliptic curve ⇔ Hasse's bound

At a good prime `p`, the local Euler factor of `L(E, s)` is `1 - a_p u + p u²` (`u = p^(-s)`).
`pole_on_circle_iff` (identical to Res-Nova `IharaGraphRH.pole_on_circle_iff`) specialized to
`q = p`, `l = a_p` gives `local_RH_iff_hasse` directly as a corollary.
-/

/-- Quadratic root lemma: every complex root of `q u² - l u + 1 = 0` (`q > 0`) lies on the
circle `|u|² = 1/q` iff `l² ≤ 4q`. -/
theorem pole_on_circle_iff (q l : ℝ) (hq : 0 < q) :
    (∀ u : ℂ, (q : ℂ) * u ^ 2 - (l : ℂ) * u + 1 = 0 → Complex.normSq u = 1 / q) ↔
      l ^ 2 ≤ 4 * q := by
  constructor
  · intro h
    by_contra hlt
    push Not at hlt
    set D := l ^ 2 - 4 * q with hD
    have hDpos : 0 < D := by linarith
    set s := Real.sqrt D with hs
    have hs2 : s ^ 2 = D := Real.sq_sqrt hDpos.le
    have hspos : 0 < s := Real.sqrt_pos.mpr hDpos
    set u1 : ℝ := (l + s) / (2 * q)
    set u2 : ℝ := (l - s) / (2 * q)
    have hq0 : q ≠ 0 := hq.ne'
    have root : ∀ v : ℝ, q * v ^ 2 - l * v + 1 = 0 →
        (q : ℂ) * (v : ℂ) ^ 2 - (l : ℂ) * (v : ℂ) + 1 = 0 := by
      intro v hv
      have : ((q * v ^ 2 - l * v + 1 : ℝ) : ℂ) = 0 := by rw [hv]; simp
      push_cast at this
      exact this
    have r1 : q * u1 ^ 2 - l * u1 + 1 = 0 := by
      have e : q * ((l + s) / (2 * q)) ^ 2 - l * ((l + s) / (2 * q)) + 1
          = (s ^ 2 - D) / (4 * q) := by rw [hD]; field_simp; ring
      simp only [u1]; rw [e, hs2, sub_self, zero_div]
    have r2 : q * u2 ^ 2 - l * u2 + 1 = 0 := by
      have e : q * ((l - s) / (2 * q)) ^ 2 - l * ((l - s) / (2 * q)) + 1
          = (s ^ 2 - D) / (4 * q) := by rw [hD]; field_simp; ring
      simp only [u2]; rw [e, hs2, sub_self, zero_div]
    have n1 := h _ (root u1 r1)
    have n2 := h _ (root u2 r2)
    rw [Complex.normSq_ofReal] at n1 n2
    have prod : u1 * u2 = 1 / q := by
      have e : (l + s) / (2 * q) * ((l - s) / (2 * q)) = (l ^ 2 - s ^ 2) / (4 * q ^ 2) := by
        field_simp; ring
      simp only [u1, u2]; rw [e, hs2, hD]; field_simp; ring
    have hdiff : (u1 - u2) ^ 2 = 0 := by linear_combination n1 + n2 - 2 * prod
    have : u1 - u2 = 0 := by simpa using hdiff
    have : s / q = 0 := by
      have e : u1 - u2 = s / q := by simp only [u1, u2]; field_simp; ring
      linarith [e]
    have : s = 0 := by
      rcases div_eq_zero_iff.mp this with h0 | h0
      · exact h0
      · exact absurd h0 hq0
    linarith
  · intro hle u hu
    have hre := congrArg Complex.re hu
    have him := congrArg Complex.im hu
    simp [pow_two, Complex.mul_re, Complex.mul_im] at hre him
    set x := u.re
    set y := u.im
    rw [Complex.normSq_apply]
    have hq0 : q ≠ 0 := hq.ne'
    by_cases hy : y = 0
    · have hre' : q * (x * x) - l * x + 1 = 0 := by
        rw [hy] at hre; linarith [hre]
      have hsq : (2 * q * x - l) ^ 2 = l ^ 2 - 4 * q := by linear_combination 4 * q * hre'
      have h0 : (2 * q * x - l) ^ 2 = 0 := by
        have := sq_nonneg (2 * q * x - l); rw [hsq] at this ⊢; linarith
      have hx : 2 * q * x = l := by
        have := pow_eq_zero_iff (n := 2) (by norm_num) |>.mp h0; linarith
      show x * x + y * y = 1 / q
      rw [eq_div_iff hq0]
      rw [hy] at hre ⊢
      linear_combination (-1) * hre + x * hx
    · have hx : 2 * q * x = l := by
        have : y * (2 * q * x - l) = 0 := by linarith [him]
        rcases mul_eq_zero.mp this with h0 | h0
        · exact absurd h0 hy
        · linarith
      show x * x + y * y = 1 / q
      rw [eq_div_iff hq0]
      linear_combination (-1) * hre + x * hx

lemma abs_le_two_sqrt_iff (q l : ℝ) (hq : 0 < q) :
    |l| ≤ 2 * Real.sqrt q ↔ l ^ 2 ≤ 4 * q := by
  have h4 : 2 * Real.sqrt q = Real.sqrt (4 * q) := by
    rw [Real.sqrt_mul (by norm_num : (0:ℝ) ≤ 4)]
    have hsqrt4 : Real.sqrt (4 : ℝ) = 2 := by
      rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 2)]
    rw [hsqrt4]
  rw [h4, ← Real.sqrt_sq_eq_abs]
  exact Real.sqrt_le_sqrt_iff (by positivity)

/-- **Local RH ⇔ Hasse** (corollary of `pole_on_circle_iff`): for a prime `p` and trace `a_p`,
every root of `1 - a_p u + p u²` lies on `|u|² = 1/p` iff `|a_p| ≤ 2√p`. -/
theorem local_RH_iff_hasse (p : ℕ) (hp : p.Prime) (a : ℤ) :
    (∀ u : ℂ, ((p : ℝ) : ℂ) * u ^ 2 - ((a : ℝ) : ℂ) * u + 1 = 0 → Complex.normSq u = 1 / (p : ℝ)) ↔
      |(a : ℝ)| ≤ 2 * Real.sqrt p := by
  have hq : (0 : ℝ) < p := by exact_mod_cast hp.pos
  rw [pole_on_circle_iff (p : ℝ) (a : ℝ) hq, abs_le_two_sqrt_iff (p : ℝ) (a : ℝ) hq]

end Rebuild.WindingW

#print axioms Rebuild.WindingW.WX_congr
#print axioms Rebuild.WindingW.WX_isogeny_invariant
#print axioms Rebuild.WindingW.WX_sha_blind
#print axioms Rebuild.WindingW.P2_implies_H2
#print axioms Rebuild.WindingW.pole_on_circle_iff
#print axioms Rebuild.WindingW.local_RH_iff_hasse
