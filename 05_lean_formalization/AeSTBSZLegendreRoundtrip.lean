import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp

/-!
# T23.4 — Trace-free projector roundtrip proxy `[D]`

The map `Π ↦ K ↦ Π` via `K^{ij}=(16πG̃/√q)(Π^{ij}-½Π̂ q^{ij})`
and its inverse is the GR/AeST ADM Legendre roundtrip on the metric
sector. Seal the finite-dim projector identity
`(Π - ½ Π̂) + ½ Π̂ = Π` on a diagonal proxy.

**Physical ontology (R14):** Invertibility of the metric-momentum
Legendre transform — physical configuration velocity ↔ momentum.

`0 sorry`. ¬full 3-tensor roundtrip.
-/

noncomputable section

namespace ResNova.AeSTBSZLegendreRoundtrip

/-- Trace-free part proxy. -/
def tf (Pi PiHat_half : ℝ) : ℝ := Pi - PiHat_half

theorem roundtrip (Pi half : ℝ) :
    tf Pi half + half = Pi := by
  unfold tf
  ring

theorem tf_vanishes_on_pure_trace (t : ℝ) : tf t t = 0 := by
  unfold tf
  ring

/-- Scaling: `K = 16 Gt · tf`, so inverse scales as `1/(16 Gt)`. -/
def K_from_Pi (Gt Pi half : ℝ) : ℝ := 16 * Gt * tf Pi half
def Pi_from_K (Gt K half : ℝ) : ℝ := K / (16 * Gt) + half

theorem roundtrip_scaled (Gt Pi half : ℝ) (hGt : Gt ≠ 0) :
    Pi_from_K Gt (K_from_Pi Gt Pi half) half = Pi := by
  unfold Pi_from_K K_from_Pi tf
  field_simp [hGt]
  ring

theorem t234_ledger :
    (∀ Pi h, tf Pi h + h = Pi) ∧
    (∀ t, tf t t = 0) :=
  ⟨roundtrip, tf_vanishes_on_pure_trace⟩

end ResNova.AeSTBSZLegendreRoundtrip
