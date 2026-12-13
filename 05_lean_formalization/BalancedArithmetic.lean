import FirstRungFinite
import FirstRungOrder
import Mathlib.Data.Countable.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.SetTheory.Cardinal.Basic

/-!
# Balanced Arithmetic — the founding identification `aleph_0 = 0` [A]

Work order BLK-1930 (RY ruling, adopted `[A]`): write balanced arithmetic
down as one object — states `{-1, 0, +1}`, composition `(+)`, gates
min/max, resolution Trit → Bit, price functional τ — and prove the
identity theorem.

Two layers are kept distinct, per R10 (shared notation is not shared
objects):

* **State layer** (`balAdd`): composition on the trit states is addition
  mod 3 written in balanced digits — the group law of Z/3. `held` is the
  identity; the poles are a paired inverse couple.
* **Bookkeeping layer** (`BookLabel`): exponent, charge, and the two phase
  coordinates under componentwise addition. Composition literally *is* `+`,
  so the identity is the all-zero label — the abstract form of the
  program's `kO = (0,)*5`.

The interior of held `0` is the loop-counter `LoopCounter =
(ZMod 4 × ZMod 3) × ℕ` — phase × station, station unbounded — whose
cardinality is ℵ₀. That is the formal receipt for BLK-1930 item (b).

Finite combinatorics, countability, and reused First Rung analysis only;
no physical claim is made by this file.
-/

namespace BalancedArithmetic

open FirstRung

/-! ## State layer: composition on trit states -/

/-- Composition on trit states: addition modulo 3 in balanced digits
    (neg = 2, held = 0, pos = 1 in ZMod 3). Adopted `[A]` by BLK-1930.
    This is the Z/3 group law on the state carrier; it is not a claim
    that the held trit is the Z₃ family label of THROUGH_LINE (R10). -/
def balAdd : Trit → Trit → Trit
  | .held, b => b
  | a, .held => a
  | .pos, .pos => .neg
  | .neg, .neg => .pos
  | .pos, .neg => .held
  | .neg, .pos => .held

/-- The additive inverse in balanced arithmetic: swap the poles, fix held. -/
def balNeg : Trit → Trit
  | .pos => .neg
  | .neg => .pos
  | .held => .held

theorem balAdd_comm : ∀ a b : Trit, balAdd a b = balAdd b a := by decide

theorem balAdd_assoc : ∀ a b c : Trit,
    balAdd (balAdd a b) c = balAdd a (balAdd b c) := by decide

theorem balAdd_held_left : ∀ a : Trit, balAdd .held a = a := by decide

theorem balAdd_held_right : ∀ a : Trit, balAdd a .held = a := by decide

theorem balAdd_neg : ∀ a : Trit, balAdd a (balNeg a) = .held := by decide

/-- In characteristic-3 dress: doubling a state is negating it. -/
theorem balAdd_self_eq_neg : ∀ a : Trit, balAdd a a = balNeg a := by decide

/-- **Identity theorem, state layer.** `held` — the balanced-arithmetic
    zero — is the two-sided identity of composition, and it is the unique
    identity: no other state acts as one. In particular the pole `pos`
    ("+1") is not an identity. -/
theorem balAdd_unique_identity :
    ∀ e : Trit, (∀ a : Trit, balAdd e a = a) → e = .held := by decide

/-- "+1" survives only as a VALUE: `pos` is not idempotent under
    composition — `pos ⊕ pos = neg`, it moves. -/
theorem pos_not_idempotent : balAdd .pos .pos ≠ .pos := by decide

theorem pos_not_identity : ¬ (∀ a : Trit, balAdd .pos a = a) := by decide

/-- The poles are a paired inverse couple: their compositions are the
    identity. Pairing values sums to held — the bookkeeping shadow of
    `aleph_0 = 0`. -/
theorem poles_pair :
    balAdd .pos .neg = .held ∧ balAdd .neg .pos = .held := by decide

/-- **Price layer.** The resolution-tension functional τ never exceeds
    one bit, with equality exactly at the perfectly held lean p = 1/2.
    So "1" survives in the arithmetic only as a *price* — one bit —
    never as a compositional identity. -/
theorem tau_le_one_bit (p : ℝ) : tension p ≤ 1 := tension_le_one p

theorem tau_max_eq_one_bit_iff (p : ℝ) :
    tension p = 1 ↔ p = 2⁻¹ := tension_eq_one_iff p

/-! ## Bookkeeping layer: composition IS addition -/

/-- **Bookkeeping label**: (exponent, charge, phase mod 4, phase mod 3).
    Composition is componentwise addition — "exponents add, charges add,
    phases compose mod 4 and mod 3" — so the carrier is a product of
    additive groups and ⊕ is literally `+`. The all-zero label is the
    abstract form of the program's `kO = (0,)*5`. -/
abbrev BookLabel := ℤ × ℤ × ZMod 4 × ZMod 3

/-- A pure charge label: exponent 0, trivial phases, charge `n`. -/
def chargeLabel (n : ℤ) : BookLabel := (0, n, 0, 0)

/-- **Identity theorem, bookkeeping layer.** The all-zero label is the
    two-sided identity of composition, and the identity is unique. -/
theorem book_add_zero_left (x : BookLabel) : (0 : BookLabel) + x = x :=
  zero_add x

theorem book_add_zero_right (x : BookLabel) : x + (0 : BookLabel) = x :=
  add_zero x

theorem book_unique_identity :
    ∀ e : BookLabel, (∀ x : BookLabel, e + x = x) → e = 0 := by
  intro e h
  have h0 := h 0
  rwa [add_zero] at h0

/-- Pairing values at the bookkeeping layer: charges +1 and −1 compose to
    the neutral label. -/
theorem charges_pair_to_zero :
    chargeLabel 1 + chargeLabel (-1) = (0 : BookLabel) := by decide

/-- Phases compose componentwise: the turn phase (mod 4) and the loop
    phase (mod 3) are independent additive coordinates — three loops of
    four turns make the 12-beat cycle. -/
theorem phase_twelve : Fintype.card (ZMod 4 × ZMod 3) = 12 := by
  rw [Fintype.card_prod, ZMod.card 4, ZMod.card 3]

/-! ## The turn phase as fourth roots of unity -/

/-- The multiplicative form of the turn coordinate `ZMod 4`:
    one step, two steps, three steps, and the identity. -/
inductive FourthRoot
  | one
  | i
  | neg
  | negI
  deriving DecidableEq, Repr

namespace FourthRoot

/-- Multiplication of fourth roots. `i * i = neg`, and `i` four times is `one`. -/
def mul : FourthRoot → FourthRoot → FourthRoot
  | one,  x    => x
  | x,    one  => x
  | i,    i    => neg
  | i,    neg  => negI
  | i,    negI => one
  | neg,  i    => negI
  | neg,  neg  => one
  | neg,  negI => i
  | negI, i    => one
  | negI, neg  => i
  | negI, negI => neg

instance : Mul FourthRoot := ⟨mul⟩

theorem i_sq : i * i = neg := rfl

theorem i_pow_four : i * i * i * i = one := rfl

theorem neg_sq : neg * neg = one := rfl

end FourthRoot

/-- `k ↦ iᵏ` on the turn phase. This is the group homomorphism from
    `(ZMod 4, +)` to the fourth roots under multiplication.
    Algebra only: no rapidity, no temperature, no mass. -/
def phaseToFourth : ZMod 4 → FourthRoot
  | 0 => .one
  | 1 => .i
  | 2 => .neg
  | 3 => .negI

theorem phaseToFourth_zero : phaseToFourth 0 = .one := rfl

theorem phaseToFourth_one : phaseToFourth 1 = .i := rfl

/-- Two steps of the generator are the order-2 element. -/
theorem phaseToFourth_two : phaseToFourth 2 = .neg := rfl

/-- Four steps are the identity, since `4 = 0` in `ZMod 4`. -/
theorem phaseToFourth_four : phaseToFourth 4 = .one := rfl

theorem phaseToFourth_hom (a b : ZMod 4) :
    phaseToFourth (a + b) = phaseToFourth a * phaseToFourth b := by
  fin_cases a <;> fin_cases b <;> rfl

/-- Inverse of `phaseToFourth`: read a fourth root back as a residue. -/
def fourthToPhase : FourthRoot → ZMod 4
  | .one => 0
  | .i => 1
  | .neg => 2
  | .negI => 3

theorem fourthToPhase_phaseToFourth (k : ZMod 4) :
    fourthToPhase (phaseToFourth k) = k := by
  fin_cases k <;> rfl

theorem phaseToFourth_fourthToPhase (r : FourthRoot) :
    phaseToFourth (fourthToPhase r) = r := by
  cases r <;> rfl

/-! ## The interior of held 0: phase × station -/

/-- **The loop-counter inside held `0`.** Phase (turn mod 4 × loop mod 3)
    times station in ℕ, unbounded: the countable interior that `aleph_0 = 0`
    names. Generations are counter stations; the observer is the step. -/
abbrev LoopCounter := (ZMod 4 × ZMod 3) × ℕ

theorem counter_countable : Countable LoopCounter := inferInstance

theorem counter_infinite : Infinite LoopCounter := by
  refine Infinite.of_injective (fun n : ℕ => ((0, 0), n)) ?_
  intro a b h
  exact congrArg Prod.snd h

/-- **Countability receipt (BLK-1930 item b).** The phase × station
    configuration space of the held state's interior is countably
    infinite: its cardinality is ℵ₀. Station unboundedness is the [A]
    boundary of this receipt — a bounded counter would give a finite
    type instead (see the Cantor fault line, item d). -/
theorem counter_aleph0 : Cardinal.mk LoopCounter = Cardinal.aleph0 :=
  Cardinal.mk_eq_aleph0 LoopCounter

/-- No bound carried by the counter stops the station. For every proposed
    `N` there is a later station. A halt has to be supplied from outside
    `LoopCounter`. Algebra only. -/
theorem no_uniform_station_halt (N : ℕ) : ∃ c : LoopCounter, N < c.2 := by
  exact ⟨((0, 0), N + 1), Nat.lt_succ_self N⟩

/-! ## Interaction-law tests (BLK-1930 item c): witnesses of failure -/

/-- The two resolution read-offs Trit → Bit: `resUp` reads held as pos,
    `resDown` as neg; poles read themselves. Both are many-to-one by
    `FirstRung.no_injective_resolution`. -/
def resUp : Trit → Bit
  | .neg => .neg | .held => .pos | .pos => .pos

def resDown : Trit → Bit
  | .neg => .neg | .held => .neg | .pos => .pos

/-- **Interaction test, witness 1.** Composition does not distribute over
    the AND gate: `a ⊕ (b ⊓ c) ≠ (a ⊕ b) ⊓ (a ⊕ c)` for some trits.
    Failure is a result — ⊕ and ⊓ obey no joint distributive law. -/
theorem balAdd_not_distrib_tand :
    ∃ a b c : Trit, balAdd a (tand b c) ≠ tand (balAdd a b) (balAdd a c) := by
  decide

/-- Same for the OR gate. -/
theorem balAdd_not_distrib_tor :
    ∃ a b c : Trit, balAdd a (tor b c) ≠ tor (balAdd a b) (balAdd a c) := by
  decide

/-- **Interaction test, witness 2.** Composition and resolution do not
    form a homomorphism: two decompositions of the same composite can
    resolve differently. The resolution event does not respect ⊕ —
    consistent with `no_injective_resolution`: the map forgets, so it
    cannot track the composition's bookkeeping. -/
theorem resolution_not_hom :
    ∃ a b c d : Trit, balAdd a b = balAdd c d ∧
      ¬ (resUp a = resUp c ∧ resUp b = resUp d) := by decide

/-! ## The fixed-point reading: held is the greatest fixed point -/

/-- **Held is the unique ⊕-idempotent.** `a ⊕ a = a` iff `a = held`:
    doubling fixes only the held state — `pos` and `neg` move under
    doubling (they negate). Composition singles out held. -/
theorem balAdd_idem_iff : ∀ a : Trit, balAdd a a = a ↔ a = .held := by decide

/-- By contrast the gates are idempotent on *every* state: every trit is
    a fixed point of `min` and `max` against itself. Only composition
    has a unique fixed point, and it is held — the algebraic shadow of
    "held = greatest fixed point = the infinite behavior; the poles are
    the resolved, least-fixed-point outcomes." -/
theorem gates_idempotent_all :
    (∀ a : Trit, tand a a = a) ∧ (∀ a : Trit, tor a a = a) := by decide

/-- **Collapse obstruction.** In any additive monoid, an element that is
    both absorbing (`a + x = a` for all `x`) and equal to the identity
    `0` forces the whole carrier to be a subsingleton: `a + x = a` with
    `a = 0` gives `0 + x = 0`, hence `x = 0` for every `x`. So
    "ℵ₀ = 0" can be an *equation* only in the trivial structure; in every
    nontrivial arithmetic it remains a naming convention across two
    structures — exactly the `[A]` status the identification carries. -/
theorem absorbing_eq_zero_subsingleton {M : Type*} [AddMonoid M] {a : M}
    (habs : ∀ x : M, a + x = a) (ha : a = 0) : Subsingleton M := by
  have h0 : ∀ x : M, x = 0 := by
    intro x
    have h := habs x
    rw [ha, zero_add] at h
    exact h
  exact ⟨fun x y => (h0 x).trans (h0 y).symm⟩

#print axioms balAdd_unique_identity
#print axioms balAdd_not_distrib_tand
#print axioms resolution_not_hom
#print axioms book_unique_identity
#print axioms charges_pair_to_zero
#print axioms counter_aleph0
#print axioms balAdd_idem_iff
#print axioms gates_idempotent_all
#print axioms absorbing_eq_zero_subsingleton

end BalancedArithmetic
