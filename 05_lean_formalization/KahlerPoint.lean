import Mathlib.Tactic
import Mathlib.Topology.Order.IntermediateValue

/-
Kähler point for the line bundles in SchoenBundle.lean.

Intersections are arXiv:1106.4804 (5.12), summed as κ_i = d_ijk t^j t^k.
The cone in that paper is t^i > 0. Set t^5 = 1. The positive point is
t = (a, b, b, a, 1), where b is the root in (1, 2) of
2x^4 + 5x^3 - 10x^2 - 3x + 2 = 0 and a = (b + 1) / (b - 1).
-/

def kahlerQuartic (b : Int) : Int :=
  2 * (b * b * b * b) + 5 * (b * b * b) - 10 * (b * b) - 3 * b + 2

theorem kahlerQuartic_sign_change : kahlerQuartic 1 = -4 ∧ kahlerQuartic 2 = 28 := by
  native_decide

def kahlerPoly (x : ℝ) : ℝ :=
  2 * x ^ 4 + 5 * x ^ 3 - 10 * x ^ 2 - 3 * x + 2

theorem kahlerPoly_at_endpoints : kahlerPoly 1 = -4 ∧ kahlerPoly 2 = 28 := by
  constructor <;> norm_num [kahlerPoly]

theorem exists_kahler_root : ∃ x : ℝ, 1 < x ∧ x < 2 ∧ kahlerPoly x = 0 := by
  have hle : (1 : ℝ) ≤ 2 := by norm_num
  have hf : ContinuousOn kahlerPoly (Set.Icc 1 2) := by
    refine (by unfold kahlerPoly; continuity : Continuous kahlerPoly).continuousOn
  have h0 : (0 : ℝ) ∈ Set.Icc (kahlerPoly 1) (kahlerPoly 2) := by
    rw [kahlerPoly_at_endpoints.1, kahlerPoly_at_endpoints.2]
    norm_num
  obtain ⟨x, hx, hfx⟩ := (intermediate_value_Icc hle hf) h0
  refine ⟨x, ?_, ?_, hfx⟩
  · exact lt_of_le_of_ne hx.1 (by
      intro h
      have : kahlerPoly 1 = 0 := by simpa [h] using hfx
      rw [kahlerPoly_at_endpoints.1] at this
      norm_num at this)
  · exact lt_of_le_of_ne hx.2 (by
      intro h
      have : kahlerPoly 2 = 0 := by simpa [h] using hfx
      rw [kahlerPoly_at_endpoints.2] at this
      norm_num at this)

def kappa1 (a b : Rat) : Rat := 8 * a * b + 8 * a + 4 * b ^ 2 + 16 * b + 8
def kappa2 (a b : Rat) : Rat := 4 * a ^ 2 + 8 * a * b + 16 * a + 4 * b + 4
def kappa5 (a b : Rat) : Rat := 8 * a ^ 2 + 32 * a * b + 32 * a + 4 * b ^ 2 + 16 * b + 8

theorem slopes_match_on_the_quartic (a b : Rat)
    (hq : 2 * b ^ 4 + 5 * b ^ 3 - 10 * b ^ 2 - 3 * b + 2 = 0)
    (hrel : a * (b - 1) = b + 1)
    (hb : b ≠ 1) :
    2 * kappa1 a b = kappa2 a b ∧ 5 * kappa1 a b = kappa5 a b := by
  have ha : a = (b + 1) / (b - 1) := by
    field_simp [sub_ne_zero.mpr hb]
    linear_combination hrel
  constructor
  · unfold kappa1 kappa2 at *
    rw [ha]
    field_simp [sub_ne_zero.mpr hb]
    linear_combination 4 * hq
  · unfold kappa1 kappa5 at *
    rw [ha]
    field_simp [sub_ne_zero.mpr hb]
    linear_combination 8 * hq
