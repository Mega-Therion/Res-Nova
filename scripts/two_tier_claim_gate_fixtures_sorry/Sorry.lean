-- Regression fixture: a sorry must be a hard ERROR, never a pass.

theorem sorry_fixture : True := by
  sorry
