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

## Stage 2: downstairs spectrum on CICY 7669 (`trit_spectrum.py`)
**Validation.** The traces pass holomorphic Lefschetz (χ_γ(X, L) = 0 for every γ ≠ 1, on all 16 bundles of every model) with Braun's `polyact` in its given orientation. Four of the seven factor-preserving actions fail equivariance: the lifted Heisenberg generators anticommute on some L_a.

**Results**, with abelian equivariant structures and every Z3 Wilson line, scanning all twists:

| Action | Model | Generic complex structure (Q, u, e, d, T, 10̄, L+H_d, H_u) | Where the Higgs-sector map vanishes |
|---|---|---|---|
| sym 2, Z3×Z3 | 1 | (3, 3, 3, 3, 0, 0, 3, **0**) | (3, 3, 3, 4, 1, 0, 5, 2) |
| sym 7, Z3×Z3 | 1 | (3, 3, 3, 3, 0, 0, 3, **0**) | (3, 3, 3, 4, 1, 0, 5, 2) |
| sym 4, Z3 | 1, 2 | (3, 3, 3, 3, 0, 0, 3, **0**) | (3, 3, 3, 6, 3, 0, 7, 4) |

**Reading.**
- Every equivariant trit model gives exactly three families and no exotics, but no light Higgs at generic complex structure.
- The Higgs doublets live in a sector whose Koszul E1 page is not rigid. A differential d₃ pairs the H¹ and H² states, which gives them a mass that depends on the complex-structure moduli: a geometric μ-term.
- The Wilson line splits that map into a doublet block and a triplet block. An exact MSSM with one Higgs pair exists on the locus where the doublet block loses one unit of rank while the triplet block stays full. That is geometric doublet–triplet splitting [O].
- **Next:** compute d₃ explicitly on the Γ-invariant family; find that locus and its codimension; and check whether a symmetry forces it, which would tie it to the μ-symmetry criterion.

**Not covered:** non-abelian equivariant structures. Three line bundles are identical, (−1, 0, 1), so Γ may also act by mixing them.

## Stage 3: the Higgs mass map d₃ on CICY 7669 (`trit_d3.py`)
**Setup.** For the Higgs sector L = O(3, 0, −3), d₃ is multiplication by D(x, z) = det_{j,β} ∂p_j/∂y_β, a determinant of bidegree (3, 3). Its 10 × 10 coefficient matrix is the Higgs mass matrix. It is evaluated on the Γ-covariant family (dimension 9 for both Z3×Z3 actions, sym 2 and sym 7).

**Results**, the same for both actions:
- **Generic member: rank 10.** No massless Higgs, as stage 2 found. The matrix splits by Γ-character into one 2 × 2 block, the doublet block (character (0,0)), and eight 1 × 1 blocks. One of the 1 × 1 blocks is the Higgs-triplet block for the Wilson line w = (0,1). This is exactly the block structure stage 2 predicted from the characters.
- **The doublet-block determinant** is not identically zero. Along a random complex line in the family it has zeros, so its zero set is a hypersurface: codimension 1 in complex-structure moduli.
- **On that hypersurface:** the total rank is 9. The doublet block drops to rank 1, and every other block, the triplet block included, stays full.
  - So exactly one massless Higgs pair appears there, with no Higgs triplets. With the counts of stage 2, that is an exact MSSM (3 families, 1 Higgs pair, no exotics) on a codimension-1 locus [D, numerical rank].

**Meaning.** In this trit model, μ is the distance in complex-structure moduli from that hypersurface, and the Z3 Wilson line performs the doublet–triplet splitting through the block structure.

**Next.**
- Certify that members of the locus are smooth and Γ-free (msolve over F_p at a point of the locus).
- Check whether a symmetry of the covariant family forces the doublet determinant to vanish. That would make μ = 0 a symmetry statement, as in Bundle I.
