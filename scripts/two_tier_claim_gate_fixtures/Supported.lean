-- Regression fixtures for the two-tier gate: supported claims.
-- Expected bucket for every claim below: SUPPORTED (not flagged).

theorem add_comm_fixture (a b : Nat) : a + b = b + a := Nat.add_comm a b

theorem ring_fixture (a b : Nat) : (a + b) ^ 2 = a ^ 2 + 2 * a * b + b ^ 2 := by
  ring

theorem base_lemma (n : Nat) : n + 0 = n := Nat.add_zero n

theorem uses_base (n : Nat) : n + 0 + 0 = n := by
  rw [base_lemma, base_lemma]

theorem hyp_fixture (n : Nat) (h : n = 5) : n = 5 := h

theorem norm_num_fixture : (7 : Nat) + 5 = 12 := by
  norm_num
