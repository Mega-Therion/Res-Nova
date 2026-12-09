-- Regression fixtures for the two-tier gate: definition-only claims.
-- These are scanner fixtures (text the static gate classifies), written for
-- the gate's test suite. Expected bucket for every claim below:
-- DEFINITION-ONLY (flagged for human review).

def doubleNat (n : Nat) : Nat := n + n

theorem doubleNat_one : doubleNat 1 = 2 := rfl

theorem doubleNat_eq (n : Nat) : doubleNat n = n + n := rfl

theorem doubleNat_unfold (n : Nat) : doubleNat n = n + n := by
  unfold doubleNat

def isBig (n : Nat) : Prop := n > 10

theorem isBig_simp (n : Nat) : isBig n = (n > 10) := by
  simp only [isBig]

theorem doubleNat_self_iff (n : Nat) :
    (doubleNat n = doubleNat n) ↔ (doubleNat n = doubleNat n) := Iff.rfl
