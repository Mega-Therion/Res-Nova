import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

/-!
# T15.1 — Appendix-B finite-dim factorizations (harden toward `[D]`)

T14.1 sealed closed zeros and Minkowski `Bcal_(Π^{ij})=0`. This slice seals
additional **algebraic factorizations** that are true on the finite-dim
proxies without expanding curved `Acal_(q_ij)` as live tensors:

* Trace-proportional momenta ⇒ `Bcal_(Π^{ij})` proxy vanishes.
* Antisymmetry proxy for `Acal^i_(A_j)` as a finite-dim identity.
* Minkowski `χ=1` recovers the `-1` diagonal factor.

`0 sorry`. ¬full curved Acal live tensors. ¬term-by-term vs pinned.
-/

noncomputable section

namespace ResNova.AeSTAppendixBFactorizations

/-- `Bcal_(Π^{ij})` proxy from Appendix B / T14.1. -/
def Bcal_Pi_ij_proxy (Gt_over_sqrt_q Pi_ij PiHat q_ij : ℝ) : ℝ :=
  (16 * Gt_over_sqrt_q) * (2 * Pi_ij - PiHat * q_ij)

/-- Trace-proportional proxy: `2 Π_ij = Π̂ q_ij` ⇒ Bcal vanishes. -/
theorem Bcal_vanishes_when_trace_proportional
    (Gt_over_sqrt_q PiHat q_ij : ℝ) :
    Bcal_Pi_ij_proxy Gt_over_sqrt_q (PiHat * q_ij / 2) PiHat q_ij = 0 := by
  unfold Bcal_Pi_ij_proxy
  ring

/-- Double the trace-proportional case: `Π_ij = Π̂ q_ij` ⇒ factor `16·Gt·Π̂·q`. -/
theorem Bcal_at_Pi_eq_PiHat_q (Gt_over_sqrt_q PiHat q_ij : ℝ) :
    Bcal_Pi_ij_proxy Gt_over_sqrt_q (PiHat * q_ij) PiHat q_ij =
      16 * Gt_over_sqrt_q * PiHat * q_ij := by
  unfold Bcal_Pi_ij_proxy
  ring

/-- Antisymmetry proxy: paper `Acal_{(A_j)}^i = -Acal_{(A_i)}^j`. -/
def Acal_i_A_j_proxy (x : ℝ) : ℝ := x
def Acal_j_A_i_proxy (x : ℝ) : ℝ := -x

theorem acal_antisym_proxy (x : ℝ) :
    Acal_i_A_j_proxy x = - Acal_j_A_i_proxy x := by
  unfold Acal_i_A_j_proxy Acal_j_A_i_proxy
  ring

/-- Minkowski diagonal: `Bcal^i_(Π^j) = -χ` at `χ=1` is `-1`. -/
def Bcal_i_Pi_j_diag (chi : ℝ) : ℝ := -chi
theorem minkowski_chi1 : Bcal_i_Pi_j_diag 1 = -1 := rfl

/-- Curved Acal chunks still not live tensors. -/
def full_curved_Acal_live_tensors : Prop := False
theorem no_full_curved : ¬ full_curved_Acal_live_tensors := fun h => nomatch h

theorem t151_ledger :
    (∀ Gt PiHat q, Bcal_Pi_ij_proxy Gt (PiHat * q / 2) PiHat q = 0) ∧
    (∀ x, Acal_i_A_j_proxy x = - Acal_j_A_i_proxy x) ∧
    Bcal_i_Pi_j_diag 1 = -1 ∧
    ¬ full_curved_Acal_live_tensors :=
  ⟨Bcal_vanishes_when_trace_proportional, acal_antisym_proxy,
   minkowski_chi1, no_full_curved⟩

end ResNova.AeSTAppendixBFactorizations
