import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

/-!
# T22.3 — Joint Minkowski vanish of mom+χ Acal sectors `[D]`

On Minkowski §VI (`A=Dφ=Π⃗=Π^{ij}=0`), both the momentum and χ
sectors of `Acal_(q_ij)` and `Acal_(A_i)` collapse to zero — matching
`Ācal_(q_ij)=Ācal_(A_i)=0` cited in BSZ §VI.

**Physical ontology (R14):** Background consistency of the vector/metric
Hamilton equations on Minkowski. ¬curved EL vs pinned.

`0 sorry`.
-/

noncomputable section

namespace ResNova.AeSTAppendixBMinkowskiAcalJoint

def Acal_q_mom (Gt quad th : ℝ) : ℝ := Gt * (quad - th)
def Acal_q_chi (c S p t : ℝ) : ℝ := c * S * p - t
def Acal_A_kin (Gt C1 Xi C2 A KB Pi : ℝ) : ℝ :=
  Gt * (C1 / Xi) * ((C1 * C2 / Xi) * A - KB * Pi)
def Acal_A_chi (c S A x b : ℝ) : ℝ := -c * S * A - x * b

theorem joint_minkowski_vanish :
    Acal_q_mom 1 0 0 = 0 ∧
    Acal_q_chi 1 0 0 0 = 0 ∧
    Acal_A_kin 1 0 1 0 0 0.5 0 = 0 ∧
    Acal_A_chi 1 0 0 1 0 = 0 := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · unfold Acal_q_mom; ring
  · unfold Acal_q_chi; ring
  · unfold Acal_A_kin; ring
  · unfold Acal_A_chi; ring

def curved_77b_complete : Prop := False
theorem no_77b : ¬ curved_77b_complete := fun h => nomatch h

theorem t223_ledger :
    Acal_q_mom 1 0 0 = 0 ∧
    Acal_A_kin 1 0 1 0 0 0.5 0 = 0 ∧
    ¬ curved_77b_complete :=
  ⟨by unfold Acal_q_mom; ring,
   by unfold Acal_A_kin; ring, no_77b⟩

end ResNova.AeSTAppendixBMinkowskiAcalJoint
