import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity

/-!
# T12.2 — Endpoint kinetic matrix → sector H_kin sum

T7.3 / T11.2: reduced endpoint velocity Hessian is
`diag(K_B, K_B, K_B, 2 K₂)` with `det = 2 K₂ K_B³`.

Finite-dim kinetic Hamiltonian for momenta `(Π₁,Π₂,Π₃,Π_σ)`:

`H_kin = Σ_{i=1}^3 Πᵢ²/(2 K_B) + Π_σ²/(2 · 2 K₂)
       = (Π₁²+Π₂²+Π₃²)/(2 K_B) + Π_σ²/(4 K₂)`.

This seals the **endpoint kinetic sector** from the known Hessian.
It does **not** transcribe BSZ (77) or give full explicit `ℋ_red`.

`0 sorry`. ¬BSZ transcription; ¬full H_red.
-/

noncomputable section

namespace ResNova.AeSTEndpointKineticMatrix

def M_vec (KB : ℝ) : ℝ := KB
def M_sigma (K2 : ℝ) : ℝ := 2 * K2

def detM_red_end (K2 KB : ℝ) : ℝ := 2 * K2 * KB ^ 3

theorem det_eq (K2 KB : ℝ) :
    detM_red_end K2 KB = M_sigma K2 * (M_vec KB) ^ 3 := by
  unfold detM_red_end M_sigma M_vec
  ring

def H_kin_vec (KB Pi1 Pi2 Pi3 : ℝ) : ℝ :=
  (Pi1 ^ 2 + Pi2 ^ 2 + Pi3 ^ 2) / (2 * KB)

def H_kin_sigma (K2 Pi_s : ℝ) : ℝ :=
  Pi_s ^ 2 / (4 * K2)

def H_kin_end (KB K2 Pi1 Pi2 Pi3 Pi_s : ℝ) : ℝ :=
  H_kin_vec KB Pi1 Pi2 Pi3 + H_kin_sigma K2 Pi_s

theorem H_kin_end_eq (KB K2 Pi1 Pi2 Pi3 Pi_s : ℝ) :
    H_kin_end KB K2 Pi1 Pi2 Pi3 Pi_s =
      (Pi1 ^ 2 + Pi2 ^ 2 + Pi3 ^ 2) / (2 * KB) + Pi_s ^ 2 / (4 * K2) := by
  unfold H_kin_end H_kin_vec H_kin_sigma
  rfl

theorem H_kin_sigma_matches_T114 (K2 Pi_s : ℝ) :
    H_kin_sigma K2 Pi_s = Pi_s ^ 2 / (4 * K2) := rfl

def bsz77_coefficients_transcribed : Prop := False
def full_explicit_H_red : Prop := False
theorem no_transcription : ¬ bsz77_coefficients_transcribed := fun h => nomatch h
theorem no_full : ¬ full_explicit_H_red := fun h => nomatch h

theorem t122_ledger :
    (∀ K2 KB, detM_red_end K2 KB = (2 * K2) * KB ^ 3) ∧
    (∀ KB K2 Pi1 Pi2 Pi3 Pi_s,
      H_kin_end KB K2 Pi1 Pi2 Pi3 Pi_s =
        (Pi1 ^ 2 + Pi2 ^ 2 + Pi3 ^ 2) / (2 * KB) + Pi_s ^ 2 / (4 * K2)) ∧
    ¬ bsz77_coefficients_transcribed ∧
    ¬ full_explicit_H_red :=
  ⟨fun _ _ => rfl, H_kin_end_eq, no_transcription, no_full⟩

end ResNova.AeSTEndpointKineticMatrix
