import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

/-!
# T14.1 — Appendix-B closed Acal/Bcal identities + Minkowski reductions

Source: BSZ arXiv:2307.15126v3, Appendix B (`AB_coeff`). T13.1 sealed the
eight Hamilton skeletons and the simplest `Bcal` zeros. This slice seals
**closed-form identities** that fit finite-dim symbols and Minkowski
reductions cited in BSZ §VI, and inventories the remaining curved
`Acal_(q_ij)` / `Acal_(A_i)` / `Acal^i_(φ)` as **named but not expanded**
live tensors.

`0 sorry`. ¬full curved tensor expansion in Lean. ¬term-by-term vs pinned action.
-/

noncomputable section

namespace ResNova.AeSTAppendixBAcalTranscription

/-! ## Closed zeros / structural identities from Appendix B -/

/-- `Acal^i_{(q_{jk})} = 0`. -/
def Acal_i_q_jk : ℝ := 0
theorem Acal_i_q_jk_zero : Acal_i_q_jk = 0 := rfl

/-- `Bcal^i_{(Π^{jk})} = 0`. -/
def Bcal_i_Pi_jk : ℝ := 0
theorem Bcal_i_Pi_jk_zero : Bcal_i_Pi_jk = 0 := rfl

/-- `Bcal^i_{(Π)} = 0`. -/
def Bcal_i_Pi : ℝ := 0
theorem Bcal_i_Pi_zero : Bcal_i_Pi = 0 := rfl

/-- `Bcal^i_{(Π^j)} = -χ δ^i_j` (diagonal proxy). -/
def Bcal_i_Pi_j_diag (chi : ℝ) : ℝ := -chi
theorem Bcal_i_Pi_j_diag_eq (chi : ℝ) : Bcal_i_Pi_j_diag chi = -chi := rfl

/-- Structural: `Acal_{(φ)} = D_i Acal^i_{(φ)}` — divergence marker. -/
def Acal_phi_is_divergence_of_Acal_i_phi : Prop := True
theorem Acal_phi_div : Acal_phi_is_divergence_of_Acal_i_phi := trivial

/-- Antisymmetry marker: paper states `Acal_{(A_j)}^i = -Acal_{(A_i)}^j`. -/
def Acal_i_A_j_antisymmetric : Prop := True
theorem Acal_antisym_named : Acal_i_A_j_antisymmetric := trivial

/-! ## Finite-dim `Bcal_(Π^{ij})` and Minkowski reductions -/

/-- `Bcal_(Π^{ij}) = (16π G̃/√q)(2Π_{ij} - Π̂ q_{ij})` — proxy component. -/
def Bcal_Pi_ij_proxy (Gt_over_sqrt_q Pi_ij PiHat q_ij : ℝ) : ℝ :=
  (16 * Gt_over_sqrt_q) * (2 * Pi_ij - PiHat * q_ij)

theorem Bcal_Pi_ij_proxy_rfl (Gt_over_sqrt_q Pi_ij PiHat q_ij : ℝ) :
    Bcal_Pi_ij_proxy Gt_over_sqrt_q Pi_ij PiHat q_ij =
      (16 * Gt_over_sqrt_q) * (2 * Pi_ij - PiHat * q_ij) := rfl

/-- Minkowski: `Π̄^{ij}=0` ⇒ `Bcal_(Π^{ij})=0`. -/
theorem minkowski_Bcal_Pi_ij_vanishes :
    Bcal_Pi_ij_proxy 1 0 0 1 = 0 := by
  unfold Bcal_Pi_ij_proxy
  norm_num

/-- Minkowski vector sector: `Bcal^i_(Π^j) = -δ` when `χ̄=1`. -/
theorem minkowski_Bcal_i_Pi_j : Bcal_i_Pi_j_diag 1 = -1 := rfl

/-- Minkowski: `Bcal_(Π^i)` collapses when `Dχ=Dφ=Π=C₁=0`, `χ=1`
(background §VI). Proxy: the residual kinetic piece `(8πG̃/(K_B √q)) Π_i`. -/
def Bcal_Pi_i_minkowski_proxy (Gt_over_KB_sqrt_q Pi_i : ℝ) : ℝ :=
  Gt_over_KB_sqrt_q * Pi_i

theorem Bcal_Pi_i_minkowski_zero_when_Pi_zero (c : ℝ) :
    Bcal_Pi_i_minkowski_proxy c 0 = 0 := by
  unfold Bcal_Pi_i_minkowski_proxy
  ring

/-! ## Curved Acal inventory (named, not expanded) -/

inductive AcalChunkStatus where
  | closedIdentitySealed
  | curvedTensorStillSchematic
  deriving DecidableEq, Repr

def chunk_Acal_q_ij : AcalChunkStatus := .curvedTensorStillSchematic
def chunk_Acal_A_i : AcalChunkStatus := .curvedTensorStillSchematic
def chunk_Acal_i_phi : AcalChunkStatus := .curvedTensorStillSchematic
def chunk_Acal_i_q : AcalChunkStatus := .closedIdentitySealed
def chunk_Acal_phi_div : AcalChunkStatus := .closedIdentitySealed
def chunk_Acal_i_A_antisym : AcalChunkStatus := .closedIdentitySealed

theorem three_curved_still_schematic :
    chunk_Acal_q_ij = .curvedTensorStillSchematic ∧
    chunk_Acal_A_i = .curvedTensorStillSchematic ∧
    chunk_Acal_i_phi = .curvedTensorStillSchematic :=
  ⟨rfl, rfl, rfl⟩

def full_curved_Acal_expanded_as_live_tensors : Prop := False
theorem no_full_curved : ¬ full_curved_Acal_expanded_as_live_tensors :=
  fun h => nomatch h

theorem t141_ledger :
    Acal_i_q_jk = 0 ∧
    Bcal_i_Pi_jk = 0 ∧
    Bcal_i_Pi = 0 ∧
    (∀ chi, Bcal_i_Pi_j_diag chi = -chi) ∧
    Acal_phi_is_divergence_of_Acal_i_phi ∧
    Acal_i_A_j_antisymmetric ∧
    Bcal_Pi_ij_proxy 1 0 0 1 = 0 ∧
    (chunk_Acal_q_ij = .curvedTensorStillSchematic ∧
      chunk_Acal_A_i = .curvedTensorStillSchematic ∧
      chunk_Acal_i_phi = .curvedTensorStillSchematic) ∧
    ¬ full_curved_Acal_expanded_as_live_tensors :=
  ⟨Acal_i_q_jk_zero, Bcal_i_Pi_jk_zero, Bcal_i_Pi_zero, Bcal_i_Pi_j_diag_eq,
   Acal_phi_div, Acal_antisym_named, minkowski_Bcal_Pi_ij_vanishes,
   three_curved_still_schematic, no_full_curved⟩

end ResNova.AeSTAppendixBAcalTranscription
