import FirstRungFinite

/-!
# The First Rung — min/max is a choice, not a theorem (review companion)

`FirstRungFinite.lean` defines ternary AND/OR by case tables and proves the tables equal
min/max on {-1, 0, +1}. That confirms the definition; it does not show min/max are the
only lawful ternary connectives. This file exhibits a second lawful conjunction, the weak
(Bochvar) conjunction in which the held state is infectious. It agrees with Boolean AND on
the two poles, is commutative, associative and idempotent, and keeps `held` held, yet it
differs from min: held ∧ neg = held here, while min gives neg.

So kill criterion 3 of the First Rung ("a working ternary gate whose conjunction is not
governed by the weakest input") is met by textbook three-valued logic. Step 3 should state
min/max (strong Kleene) as an adopted choice [A], with the reason for choosing it.

Claude Code CLI, 2026-12-02, review of Muse's First Rung (BLK-1768).
-/

namespace FirstRungReview

open FirstRung

/-- Weak (Bochvar) conjunction on `FirstRung.Trit`: a held input makes the result held. -/
def wand : Trit → Trit → Trit
  | Trit.held, _ => Trit.held
  | _, Trit.held => Trit.held
  | Trit.pos, Trit.pos => Trit.pos
  | _, _ => Trit.neg

/-- It agrees with the strong conjunction `FirstRung.tand` (Boolean AND) on the poles. -/
theorem agree_on_poles :
    ∀ a b : Trit, a ≠ Trit.held → b ≠ Trit.held → wand a b = tand a b := by decide

theorem wand_comm : ∀ a b : Trit, wand a b = wand b a := by decide

theorem wand_assoc : ∀ a b c : Trit, wand (wand a b) c = wand a (wand b c) := by decide

theorem wand_idem : ∀ a : Trit, wand a a = a := by decide

/-- **Not min.** The weak conjunction is lawful but is not governed by the weakest input. -/
theorem wand_not_min : ∃ a b : Trit, toInt (wand a b) ≠ min (toInt a) (toInt b) :=
  ⟨Trit.held, Trit.neg, by decide⟩

#print axioms agree_on_poles
#print axioms wand_comm
#print axioms wand_assoc
#print axioms wand_not_min

end FirstRungReview
