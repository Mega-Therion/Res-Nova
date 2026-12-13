import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

/-!
# T21.1 — Appendix-B `Acal_(q_ij)` momentum-sector proxy `[D]`

Source: BSZ Appendix B first block of `Acal_(q_ij)` — the
`(8π G̃/√q){…ΠΠ…}` sector. Curvature/`R^{ij}`/`B^i B^j` remain schematic.

**Physical ontology (R14):** This sector is the quadratic-momentum response
of the Hamiltonian constraint variation w.r.t. the spatial metric — it
enters `Π̇^{ij} ≈ -N Acal_(q_ij) + …` (77b). Finite-dim ℝ charts for one
component; ¬live 3-tensors; ¬curvature expansion.

`0 sorry`. ¬full curved Acal live tensors.
-/

noncomputable section

namespace ResNova.AeSTAppendixBAcalQMomentum

/-- Diagonal/component momentum-sector proxy.
`Gt` absorbs `8π G̃/√q`; `quad` stands for the braced quadratic-Π form
`4 Π^{k(i}Π_k^{j)} - 2 Π̂ Π^{ij} + …`; `traceHalf` for the
`½[…] q^{ij}` subtraction. -/
def Acal_q_mom (Gt quad traceHalf : ℝ) : ℝ :=
  Gt * (quad - traceHalf)

theorem vanishes_at_zero_mom (Gt : ℝ) :
    Acal_q_mom Gt 0 0 = 0 := by
  unfold Acal_q_mom
  ring

theorem linear_in_Gt (Gt quad traceHalf μ : ℝ) :
    Acal_q_mom (μ * Gt) quad traceHalf =
      μ * Acal_q_mom Gt quad traceHalf := by
  unfold Acal_q_mom
  ring

/-- Pure-trace proxy: when `quad = traceHalf`, sector vanishes. -/
theorem cancels_when_quad_eq_trace (Gt t : ℝ) :
    Acal_q_mom Gt t t = 0 := by
  unfold Acal_q_mom
  ring

/-- Homogeneous degree-2 marker on a scaled momentum chart:
if both `quad` and `traceHalf` scale as `μ²`, Acal scales as `μ²`. -/
theorem homogeneous_deg2 (Gt quad traceHalf μ : ℝ) :
    Acal_q_mom Gt (μ * μ * quad) (μ * μ * traceHalf) =
      (μ * μ) * Acal_q_mom Gt quad traceHalf := by
  unfold Acal_q_mom
  ring

def curvature_sector_live : Prop := False
theorem no_curvature_live : ¬ curvature_sector_live := fun h => nomatch h

theorem t211_ledger :
    (∀ Gt, Acal_q_mom Gt 0 0 = 0) ∧
    (∀ Gt q t μ, Acal_q_mom (μ * Gt) q t = μ * Acal_q_mom Gt q t) ∧
    (∀ Gt t, Acal_q_mom Gt t t = 0) ∧
    ¬ curvature_sector_live :=
  ⟨vanishes_at_zero_mom, linear_in_Gt, cancels_when_quad_eq_trace,
   no_curvature_live⟩

end ResNova.AeSTAppendixBAcalQMomentum
