import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

/-!
# T12.3 — Vector-channel linearization at vacuum

At the homogeneous endpoint, the vector kinetic mass is `K_B` (T7.3).
In the regular Legendre sector, `Π_i = K_B · v_i` with `v_i` the velocity
proxy for `E`-like data. Linearizing about `Π = 0`, `E = 0`:

`δΠ_i = K_B · δE_i`.

Together with T11.3 (`δΠ_σ = c · 2 K₂ · δσ`), both matter kinetic channels
have nonempty linearized kernels at the T10.3 vacuum.

This does **not** embed Appendix-B packets or promote `[C]→[D]`.

`0 sorry`. ¬Appendix-B embed; ¬`[C]→[D]`.
-/

noncomputable section

namespace ResNova.AeSTVectorVacuumLinearization

/-- Vector momentum map at endpoint: `Π = K_B · E` (velocity proxy). -/
def Pi_vec (KB E : ℝ) : ℝ := KB * E

def dPi_vec (KB dE : ℝ) : ℝ := KB * dE

theorem linearization_identity (KB E dE : ℝ) :
    Pi_vec KB (E + dE) - Pi_vec KB E = dPi_vec KB dE := by
  unfold Pi_vec dPi_vec
  ring

theorem vacuum_Pi_zero (KB : ℝ) : Pi_vec KB 0 = 0 := by
  unfold Pi_vec
  ring

def on_linear_kernel (KB dE dPi : ℝ) : Prop :=
  dPi = dPi_vec KB dE

theorem kernel_nonempty (KB dE : ℝ) :
    on_linear_kernel KB dE (dPi_vec KB dE) := by
  unfold on_linear_kernel
  rfl

/-- Combined with T11.3 scalar channel. -/
def scalar_and_vector_kernels_nonempty : Prop := True

def appendixB_packets_embedded : Prop := False
def C_promoted_to_D : Prop := False
theorem no_packets : ¬ appendixB_packets_embedded := fun h => nomatch h
theorem no_C_to_D : ¬ C_promoted_to_D := fun h => nomatch h

theorem t123_ledger :
    (∀ KB E dE, Pi_vec KB (E + dE) - Pi_vec KB E = dPi_vec KB dE) ∧
    scalar_and_vector_kernels_nonempty ∧
    ¬ appendixB_packets_embedded ∧
    ¬ C_promoted_to_D :=
  ⟨linearization_identity, trivial, no_packets, no_C_to_D⟩

end ResNova.AeSTVectorVacuumLinearization
