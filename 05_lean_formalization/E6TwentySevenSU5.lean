/-
The 27, opened one step past 16 + 10 + 1.

The slots are the eleven rows of `e6_27_multiplets` in UnifiedSpineGaps.lean.
Dimensions only. This file does not choose a vacuum or a Yukawa.
-/

/-- One generation inside the 16: Q_L, u_R^c, e_R^c. 6 + 3 + 1. -/
def su5_10_from_16 : Int := 3 * 2 + 3 * 1 + 1

/-- The 5-bar inside the 16: d_R^c and L_L. 3 + 2. -/
def su5_5bar_from_16 : Int := 3 * 1 + 1 * 2

/-- The right-handed neutrino slot. -/
def su5_1_from_16 : Int := 1

/-- The 5 inside the SO(10) 10: D_L and H_u. 3 + 2. -/
def su5_5_from_10 : Int := 3 * 1 + 1 * 2

/-- The 5-bar inside the SO(10) 10: D_R^c and H_d. 3 + 2. -/
def su5_5bar_from_10 : Int := 3 * 1 + 1 * 2

/-- The SO(10) singlet S_0. -/
def su5_1_from_1 : Int := 1

theorem sixteen_under_su5 :
    su5_10_from_16 + su5_5bar_from_16 + su5_1_from_16 = 16 := by native_decide

theorem ten_under_su5 :
    su5_5_from_10 + su5_5bar_from_10 = 10 := by native_decide

/-- 27 = 10 + 5-bar + 1 + 5 + 5-bar + 1. -/
theorem twentyseven_under_su5 :
    su5_10_from_16 + su5_5bar_from_16 + su5_1_from_16
      + su5_5_from_10 + su5_5bar_from_10 + su5_1_from_1 = 27 := by native_decide
