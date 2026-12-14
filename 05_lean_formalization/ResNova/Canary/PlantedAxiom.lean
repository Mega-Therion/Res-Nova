/-!
# Canary module — planted non-budget axiom (BLK-3036 M2).

This module intentionally uses an axiom outside the project budget
`{propext, Classical.choice, Quot.sound}` to verify that the canary target
detects axiom violations. Canary modules stay out of the production gate.

`-/

axiom planted_axiom_outside_budget : ∀ (P : Prop), P

theorem planted_axiom_exploit : False := by
  exact planted_axiom_outside_budget False