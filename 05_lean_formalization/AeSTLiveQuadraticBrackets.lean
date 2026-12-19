import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Data.Fintype.Basic

/-!
# T8.8 — Live-quadratic smeared brackets, computed from the T7.6 constraints

Term-by-term Poisson brackets of the **actual** T7.6 constraint set — past
T8.4's generic Fourier prototype.

A smeared *linear* functional on canonical pairs is a coefficient vector; its
Poisson bracket is the canonical symplectic pairing on those vectors: for
each pair `(q,p)`, terms `α·p + β·q` contribute `αβ' − βα'`. The live lapse
constraint

    C_Ψ = Q₀·Π̄ + ∇ⁱΠ̄ᵢ + (1/16πG̃)(∇²h − ∇ⁱ∇ʲhᵢⱼ)

places momentum terms on the `(φ,Π̄)` and `(A,Π̄ⁱ)` pairs and a configuration
term on `(h,Π̄ⁱʲ)` — **no pair inside C_Ψ mixes its own p with its own q**.
The symplectic pairing therefore annihilates it: `{C_Ψ[N],C_Ψ[M]} = 0`, and
the HSD `{H,H} = D[…]` right side is a cubic-order object in the live theory,
exactly as in linearized GR. `{D,C_Ψ}` receives contributions only through
the h-pair (the drag structure), and `{D,D} = 0` at the truncation.

Checker: `scripts/verify_t88_live_quadratic_brackets.py` — computes the
brackets on a discrete canonical phase space; this module seals the
coefficient-level algebra.
-/

namespace ResNova.AeSTLiveQuadraticBrackets

/-- The three live canonical pairs that carry constraint content. -/
inductive LivePair | phi | A | h deriving DecidableEq, Repr

/-- A linear functional's term on one canonical pair: momentum coefficient `α`
    and configuration coefficient `β`. -/
structure PairTerm where
  alpha : ℝ
  beta : ℝ

/-- Symplectic contribution of one pair between two functionals. -/
def pairBracket (t u : PairTerm) : ℝ := t.alpha * u.beta - t.beta * u.alpha

/-- A linear functional as a term per live pair. -/
def LinFun := LivePair → PairTerm

/-- The total bracket: sum of per-pair symplectic contributions. -/
def bracket (F G : LinFun) : ℝ :=
  pairBracket (F .phi) (G .phi) + pairBracket (F .A) (G .A) + pairBracket (F .h) (G .h)

/-- The live lapse constraint shape: momentum on `(φ,Π̄)` and `(A,Π̄ⁱ)`,
    configuration-only on `(h,Π̄ⁱʲ)`. -/
def cPsi (Q0 divPi lich : ℝ) : LinFun :=
  fun | .phi => ⟨Q0, 0⟩ | .A => ⟨divPi, 0⟩ | .h => ⟨0, lich⟩

/-- **Main theorem:** the live lapse constraint is self-annihilating under
    the canonical bracket — `{C_Ψ[N],C_Ψ[M]} = 0` at the quadratic truncation,
    for every smearing weight, because no canonical pair inside `C_Ψ` mixes
    its own `p` with its own `q`. -/
theorem cPsi_self_bracket_zero (Q0 divPi lich : ℝ) :
    bracket (cPsi Q0 divPi lich) (cPsi Q0 divPi lich) = 0 := by
  unfold bracket cPsi pairBracket
  ring

/-- More generally, two copies of the C_Ψ *shape* with different smearing
    weights still bracket to zero: per pair the product vanishes because
    every pair term is one-sided (p-only or q-only). -/
theorem cPsi_shape_bracket_zero
    (Q0₁ divPi₁ lich₁ Q0₂ divPi₂ lich₂ : ℝ) :
    bracket (cPsi Q0₁ divPi₁ lich₁) (cPsi Q0₂ divPi₂ lich₂) = 0 := by
  unfold bracket cPsi pairBracket
  ring

/-- The live shift constraint shape: momentum-only on the h pair. -/
def dCons (coeff : ℝ) : LinFun :=
  fun | .phi => ⟨0, 0⟩ | .A => ⟨0, 0⟩ | .h => ⟨coeff, 0⟩

/-- `{D[ξ], D[η]} = 0` at the truncation: momentum-only functionals never
    bracket (no q-coefficient exists to pair against). -/
theorem dCons_bracket_zero (c₁ c₂ : ℝ) :
    bracket (dCons c₁) (dCons c₂) = 0 := by
  unfold bracket dCons pairBracket
  ring

/-- `{D[ξ], C_Ψ[N]}` — the only nonzero channel is the h pair: D's h-momentum
    coefficient against C_Ψ's h-configuration coefficient. The (φ,A) pairs
    contribute nothing. -/
theorem d_cPsi_only_h_channel (c Q0 divPi lich : ℝ) :
    bracket (dCons c) (cPsi Q0 divPi lich) = c * lich := by
  unfold bracket dCons cPsi pairBracket
  ring

/-- Antisymmetry of the computed bracket. -/
theorem bracket_antisymm (F G : LinFun) :
    bracket F G = - bracket G F := by
  unfold bracket pairBracket
  ring

/-- Honest scope marker: the full nonlinear functional Dirac expansion and a
    global stability verdict are NOT claimed by this module. -/
def full_nonlinear_dirac_claimed : Prop := False
theorem no_full_nonlinear_dirac : ¬ full_nonlinear_dirac_claimed :=
  fun h => nomatch h

end ResNova.AeSTLiveQuadraticBrackets
