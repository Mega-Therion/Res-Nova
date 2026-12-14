/-!
# Canary module — vacuous proof (BLK-3036 M2).

`planted_vacuous_true` is a theorem of `True`. `planted_vacuous_rfl` is proved
by `Eq.refl`. Both stay out of `ResNova.Gated`. The walker must mark the first
vacuous and the second trivial, and must exit 0.
-/

theorem planted_vacuous_true : True := trivial

theorem planted_vacuous_rfl : 0 = 0 := Eq.refl 0

def planted_definition_only : Nat := 0
