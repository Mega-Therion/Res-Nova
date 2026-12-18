# v_wrap(T_H) — the Part IV named derivation (Devin, 2026-12-18)

## Setup
Question: does the condensate survive on the wrap membrane, i.e. is `v_wrap = v(T_H)` or is it killed by the horizon environment? This sets where the P-FW-2 cut-off window closes.

## The naive intuition is wrong — and that's the derivation's content
Guess: tidal curvature near the remnant horizon is enormous (~10⁸ GeV² for M~10⁷ kg) → curvature-induced mass `ξRφ²` restores symmetry early → channel dies from the small-M side too.

**Arithmetic kills it: Schwarzschild is Ricci-FLAT — R = 0 identically.** The `ξRφ²` coupling vanishes on the background; only Weyl invariants (Kretschmann ~ 48G²M²/r⁶) are nonzero, and Weyl curvature does not enter the scalar effective potential at this order. The horizon's tidal violence is gravitationally real but *invisible to the Higgs mass term*. So curvature does NOT kill the condensate — the naive bump-narrowing mechanism is dead, and the correct answer is the thermal one.

## Result
`v_wrap(T_H) = v(T_H)` — the cosmological finite-T effective potential applies: symmetry restoration at `T_H ≈ T_c ≈ 160 GeV` (SM crossover value), broken condensate below. The wrap emits through Yukawa vertices whenever `T_H < T_c`, i.e. `M > M_c = 6.6×10⁷ kg` — the sorted channel is ON for the entire remnant regime above M_c.

Two honest caveats:
1. Membrane DOF may have their own effective dynamics (a true membrane field theory could carry its own restoration scale) — model-dependent, flagged [O].
2. If a nonzero `ξ` couples to a membrane-localized effective metric scalar, the gate can shift — again model-dependent; the clean statement stands on the Schwarzschild background.

## Consequence for P-FW-2
The window's upper edge is purely thermal: sorted emission for `T_H ∈ (few GeV, 160 GeV)` ⇔ `M ∈ (6.6×10⁷ kg, ~10¹⁰ kg)`, with weight `∝ (v(T)/T)²` peaking well below T_c. No curvature floor: the channel persists all the way down in mass until T_H crosses T_c. The cut-off feature is a single hard edge — cleaner to search for than a window: terminal-stage PBH emission should show mass-sorted content switching OFF above M_c, with no gradual fade.
