/-!
# Standard-Model gauge algebra, hypercharges, anomalies and the Z6 quotient from SU(5)

Item 1 of the SM-from-ITT program (2026-12-01). Core Lean only (no Mathlib); every statement is
finite integer arithmetic checked by `decide`.

What is proved:
* E8 ⊃ SU(5)×SU(5): the branching 248 = (24,1)+(1,24)+(10,5)+(10̄,5̄)+(5,10̄)+(5̄,10) adds up.
* The Z2 Wilson line W = diag(1,1,1,-1,-1) has determinant 1 and squares to 1. Its commutant in
  su(5) has dimension 12 = dim su(3)⊕su(2)⊕u(1), and it is the commutant of the hypercharge
  generator 6Y = diag(-2,-2,-2,3,3).
* One generation from 5̄ ⊕ 10 has exactly the SM hypercharges: d̄ (6Y=2, ×3), L (6Y=-3, ×2),
  ū (6Y=-4, ×3), Q (6Y=1, ×6), ē (6Y=6, ×1).
* All four perturbative anomalies vanish per generation: Y³, gravitational Y, SU(3)²Y, SU(2)²Y.
* The element (e^{2πi/3}, -1, e^{2πiY}) acts trivially on Q, ū, d̄, L, ē and H, so the global group
  is (SU(3)×SU(2)×U(1))/Z6.

What is NOT proved: that nature picks this bundle and Wilson line (see AGLP_SELECTION.json), or any
coupling value.
-/

namespace SMFromSU5

def y : Fin 5 → Int | 0 => -2 | 1 => -2 | 2 => -2 | 3 => 3 | 4 => 3
def w : Fin 5 → Int | 0 => 1 | 1 => 1 | 2 => 1 | 3 => -1 | 4 => -1

theorem e8_branching_sums : 24 + 24 + 10*5 + 10*5 + 5*10 + 5*10 = 248 := by decide
theorem hypercharge_traceless : y 0 + y 1 + y 2 + y 3 + y 4 = 0 := by decide
theorem wilson_det_one : w 0 * w 1 * w 2 * w 3 * w 4 = 1 := by decide
theorem wilson_squares_to_one : ∀ i, w i * w i = 1 := by decide

/-- Commutant dimension in su(5) of a diagonal element: pairs (i,j) with equal entries, minus the trace. -/
def commutantDim (d : Fin 5 → Int) : Nat :=
  ((List.finRange 5).flatMap fun i => (List.finRange 5).filter fun j => d i = d j).length - 1

theorem wilson_commutant_is_sm : commutantDim w = 12 := by decide
theorem hypercharge_commutant_is_sm : commutantDim y = 12 := by decide
theorem sm_algebra_dim : (3*3 - 1) + (2*2 - 1) + 1 = 12 := by decide
theorem wilson_and_hypercharge_same_blocks : ∀ i j, (w i = w j ↔ y i = y j) := by decide

/-- 6Y of the 5̄ entries and of the 10 (antisymmetric pairs i<j). -/
def fiveBar : List Int := (List.finRange 5).map fun i => - y i
def ten : List Int := ((List.finRange 5).flatMap fun i =>
  ((List.finRange 5).filter fun j => i < j).map fun j => y i + y j)

theorem fiveBar_content : fiveBar.count 2 = 3 ∧ fiveBar.count (-3) = 2 := by decide
theorem ten_content : ten.count (-4) = 3 ∧ ten.count 1 = 6 ∧ ten.count 6 = 1 ∧ ten.length = 10 := by decide

/-- One generation as (color triality t, SU(2) doublet flag d, 6Y, colour dim, weak dim). -/
structure Field where (t d six cdim wdim : Int)
def Q : Field := ⟨1, 1, 1, 3, 2⟩
def u : Field := ⟨2, 0, -4, 3, 1⟩
def dbar : Field := ⟨2, 0, 2, 3, 1⟩
def L : Field := ⟨0, 1, -3, 1, 2⟩
def e : Field := ⟨0, 0, 6, 1, 1⟩
def H : Field := ⟨0, 1, 3, 1, 2⟩
def gen : List Field := [Q, u, dbar, L, e]

def mult (f : Field) : Int := f.cdim * f.wdim
theorem anomaly_Y3 : (gen.map fun f => mult f * f.six ^ 3).sum = 0 := by decide
theorem anomaly_grav : (gen.map fun f => mult f * f.six).sum = 0 := by decide
theorem anomaly_SU3sq_Y : ((gen.filter fun f => f.cdim = 3).map fun f => f.wdim * f.six).sum = 0 := by decide
theorem anomaly_SU2sq_Y : ((gen.filter fun f => f.wdim = 2).map fun f => f.cdim * f.six).sum = 0 := by decide

/-- (e^{2πi/3}, -1, e^{2πiY}) acts on a field by exp 2πi (t/3 + d/2 + Y); trivial iff 2t+3d+6Y ≡ 0 mod 6. -/
def z6Trivial (f : Field) : Bool := (2*f.t + 3*f.d + f.six) % 6 == 0
theorem z6_acts_trivially : (H :: gen).all z6Trivial = true := by decide

end SMFromSU5
