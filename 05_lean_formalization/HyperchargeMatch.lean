/-
SM hypercharge on the 27, in units of 6Y, as the traceless SU(5) generator.

The five diagonal entries are three color slots and two weak slots.
The 10 is the antisymmetric pairs, so its charges are sums of two entries.
The E6 U(1) charges 1, -2, 4 are constant on the 16, the 10, and the singlet,
so that U(1) is not this generator.
-/

def y6_color : Int := -2
def y6_weak : Int := 3

theorem su5_generator_traceless : 3 * y6_color + 2 * y6_weak = 0 := by native_decide

/-- D_L and H_u, the 5 inside the SO(10) 10. -/
theorem five_matches_generator : y6_color = -2 ∧ y6_weak = 3 := by native_decide

/-- The matter 5-bar is the conjugate: d_R^c and L_L. -/
theorem fivebar_is_the_conjugate : -y6_color = 2 ∧ -y6_weak = -3 := by native_decide

/-- Q_L, u_R^c, e_R^c from pairs of entries. -/
theorem ten_from_pairs :
    y6_color + y6_weak = 1 ∧ y6_color + y6_color = -4 ∧ y6_weak + y6_weak = 6 := by
  native_decide

/-- The electron slot (1, 0, 1, 6) is the pair of the two weak entries. -/
theorem electron_is_the_weak_pair : y6_weak + y6_weak = 6 := by native_decide
