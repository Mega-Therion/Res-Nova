# Trit census: heterotic SU(5) line-bundle models on trit (P²) ambient spaces (2026-12-01)

**Source.** The AGLP all-models database (`GUTall.m`, arXiv:1307.4787): 63,325 SU(5) GUT line-bundle models on the 68 favourable CICYs with h¹¹ < 7 that carry free symmetries.

**Why P² counts as a trit.** P² is the qutrit (quantum trit) state space, and a product of P² factors is the state space of several trit registers (the Segre embedding).

| Ambient | CICYs | GUT models |
|---|---|---|
| pure trit: every factor P² | 5 | 2,308 |
| some P² factors | 7 | 8,272 |
| no P² | 56 | 52,745 |

**Pure-trit CICYs** (h¹¹, h²¹; models per free-symmetry order):

| CICY | Ambient | h¹¹, h²¹ | Models |
|---|---|---|---|
| 3413 | (P²)⁶ | 6, 24 | Z3: 1,737 |
| 6024 | (P²)⁵ | 5, 32 | Z3: 509 |
| 7247 | (P²)⁴ | 4, 40 | Z3: 59 |
| 7669 | (P²)³ | 3, 48 | Z3: 2, Z9: 1 |
| 7884 | (P²)², the bicubic | 2, 83 | none |

**Finding.** Every pure-trit ambient carries only freely acting groups of order 3 or 9. Trit geometry comes with Z3 Wilson lines. None of these models is in the 88 standard-model survivors, which all sit on P¹/P⁴/P⁵ ambients with Z2 or Z2×Z2.

**Next.** Bring the 2,308 pure-trit models through the same pipeline:
1. the exact MSSM spectrum, with the Z3 Wilson-line projection;
2. then the geometric μ-symmetry screen.

The engines handle Z_N, so the main new piece is Z3 Wilson-line bookkeeping.

## Stage 1 of the trit pipeline: can the bundle be quotiented? (`trit_parse.py`, with Braun's actions from `cicylist.m`)
For V to descend to X/Γ it must be Γ-equivariant. If Γ permutes P² factors, a necessary condition is that the set of line bundles maps to itself under that permutation.

| CICY | Free Z3 action (Braun) | Models | V invariant as a set |
|---|---|---|---|
| 3413 | cycles three P² factors | 1,737 | 0 |
| 6024 | cycles three P² factors | 509 | 0 |
| 7247 | cycles three P² factors | 59 | 0 |
| 7669, (P²)³ | block-diagonal Heisenberg group: Z3 phases (1, ω, ω²) and the cyclic coordinate shift on every P² at once; Z3 or Z3×Z3 | 3 | 3 |

**Result.** Under the published free actions, the trit models that can actually be quotiented are the 3 on CICY 7669, the "three trits" manifold. Every symmetry there is Z3 or Z3×Z3. The larger trit manifolds' models fail at the first step, because their bundles break the factor-cycling Z3.

**Next stage.** Build these 3 models fully:
1. the Z3 equivariant structures;
2. the Wilson-line projection to the exact MSSM;
3. the geometric μ-symmetry screen.

The Heisenberg action is a monomial matrix group, which `nd_screen.py` already handles.
