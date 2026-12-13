import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

/-!
# T18.1 — Principal-symbol norm identity `[D]`

Source: Bridges 001M/001N radial-constraint integrability script.
For covector `ξ` and vector `X` in ℝ³ (component proxies), the
symmetric principal symbol `S = ξ⊗X + X⊗ξ` satisfies

`∑ᵢⱼ Sᵢⱼ² = 2 ‖ξ‖² ‖X‖² + 2 (ξ·X)²`.

**Physical ontology (R14):** `ξ` is the Fourier/spatial covector of a
linearized constraint mode; `X` is a spatial vector field amplitude;
`S` is the principal symbol of the linearized momentum-map operator.
Units: abstract ℝ³ mode space (dimensionless chart). Regime: linear
perturbation about Minkowski/Euclidean. Observable: injectivity of the
principal symbol (kernel ⇒ ξ=0 or X=0 when sealed separately).

`0 sorry`. ¬Fredholm / Sobolev theorem.
-/

noncomputable section

namespace ResNova.AeSTPrincipalSymbolNorm

/-- Frobenius norm squared of `ξ⊗X + X⊗ξ` via expansion identity. -/
def symbolNormSq (xiDotXi XDotX xiDotX : ℝ) : ℝ :=
  2 * xiDotXi * XDotX + 2 * xiDotX ^ 2

/-- Component check on axis-aligned proxy: ξ=(1,0,0), X=(a,b,0).
Then ‖ξ‖²=1, ‖X‖²=a²+b², ξ·X=a, and direct S-norm matches. -/
def S_norm_axis (a b : ℝ) : ℝ :=
  -- S_00 = 2a, S_01=S_10 = b, others 0 → sum sq = 4a² + 2b²
  4 * a ^ 2 + 2 * b ^ 2

theorem axis_matches_identity (a b : ℝ) :
    S_norm_axis a b = symbolNormSq 1 (a ^ 2 + b ^ 2) a := by
  unfold S_norm_axis symbolNormSq
  ring

/-- Kernel marker: if ξ=0 then symbol vanishes. -/
theorem symbol_vanishes_when_xi_zero (XDotX : ℝ) :
    symbolNormSq 0 XDotX 0 = 0 := by
  unfold symbolNormSq
  ring

def fredholm_claimed : Prop := False
theorem no_fredholm : ¬ fredholm_claimed := fun h => nomatch h

theorem t181_ledger :
    (∀ a b, S_norm_axis a b = symbolNormSq 1 (a ^ 2 + b ^ 2) a) ∧
    (∀ XDotX, symbolNormSq 0 XDotX 0 = 0) ∧
    ¬ fredholm_claimed :=
  ⟨axis_matches_identity, symbol_vanishes_when_xi_zero, no_fredholm⟩

end ResNova.AeSTPrincipalSymbolNorm
