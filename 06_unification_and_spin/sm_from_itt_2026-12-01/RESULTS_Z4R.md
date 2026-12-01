# Geometric Z4^R screen of the AGLP survivors: results (2026-12-01)

Pre-registration: `PREREG_Z4R.md`, committed at d83bcbf3 before the screen ran.

**Follow-up (same day): `RESULTS_ZN.md`.** It extends this screen to orders 3, 8, 12 and 24 and to non-R symmetries. There, a non-R Z2 passes on 6890 model 14. The R-symmetry verdict below stands.

| File | Role |
|---|---|
| `z4r_screen.py` | equivariant Koszul–Bott engine, candidate enumeration, smoothness certificate, scan |
| `z4r_report.py` | collects and labels the results |
| `z4r_validate.py` | certificate controls and rejection witnesses |
| `Z4R_SCREEN.json` | output |

The database is `sms202.m` (AGLP, arXiv:1202.1757; not committed).

## Bottom line
- **[X] within the pre-registered class.** No survivor in class admits a geometric R-symmetry with all of the following:
  - it forbids μ;
  - it keeps the top Yukawa;
  - it is anomaly-universal;
  - it acts on a smooth special member with Γ free and the exact MSSM spectrum.

  This covers all 84 in-class survivors, 20 of them on CICY 6732. The minimal anomaly-free μ-symmetry (Z4^R, P6b) is not realised by any diagonal automorphism, so this route does not select a bundle and Postulate A stays open. This is not a no-go: the out-of-class symmetries listed below remain.
- **The obstruction is a dichotomy.** Over every smooth, jump-free candidate–model pair, a symmetry that forbids μ also forbids the top Yukawa. The reverse combination does occur: μ allowed with the top Yukawa allowed, as the hand check below shows for g₄.
- **Every certified R-symmetry is an involution with Ω ↦ −Ω**, either a coordinate reflection or a product of reflections. That includes the 26 per Γ that the exhaustive 6732 rerun certified (`RESULTS_ZN.md`).
  - It is an involution of X with Ω ↦ −Ω, so W ↦ −W.
  - Through the spinor lift (θ ↦ ±iθ) it acts in 4D as Z4^R, with (−1)^F as its square.
  - No order-4 phase survives the smoothness and freeness certificate.
- **Anomaly universality held on every smooth, jump-free candidate:** 216 of 216 candidate–model pairs on 6770, 6777 and 6890. CICY 6732 has no certified candidate. In string theory a geometric discrete symmetry must be anomaly-free, so this is an independent internal check that the engine, the Wilson-line projection and the Serre-duality bookkeeping are right.
- **Generic symmetries.** In the diagonal class, only the identity and Γ preserve the full Γ-covariant families on all ten (CICY, Γ) pairs. That confirms, within this class, Lukas–Mishra's finding that these quotients have no generic symmetry (arXiv:1708.08943, Table 3).

## Validation gates (all passed before any result was used)
- **V1.** For 1260 of 1260 line bundles (84 models × 15), the Γ-projected equivariant Koszul–Bott virtual dimensions equal the database GCoh/GCoh2. This includes the 57 models with a nontrivial equivariant structure. For the 32 models whose database cohomology depends on an unresolved map rank, the comparison uses Euler characteristics.
  - *Added later the same day:* for a free Γ action, holomorphic Lefschetz makes every per-character Euler characteristic equal to χ/|Γ|. So V1 checks totals only.
  - The Wilson-line projection (which character is Q or u^c, doublet or triplet, and how the twist enters) is validated separately against the per-degree database data. All 146 sectors of the 52 numeric-rank models match: doublet h¹ on χ₂, triplet h¹ on χ₃, and the Higgs h² on χ₂ after the twist (`RESULTS_ZN.md`).
- **V2.** λ_Ω(γ) = 1 on all ten pairs.
- **V3.** The character of O_X equals 1 − λ_Ω⁻¹ symbolically on all ten pairs.
- **V4.** The generic database families certify smooth with Γ free on all ten pairs. The first certificate failed V4 because it treated every base-locus point as fatal. It was then made exact: the Jacobian rank at base-locus points is tested through normal derivatives, with a Bernstein–Kushnirenko criterion on the joint torus of points and null vectors. Only after that fix was any scan result used.
- **Certificate controls (CICY 6770).**
  - Accepted, as they should be: the generic family, and the g₄ and g₅ special families, which a hand Bertini argument shows are smooth and free.
  - Rejected, as they should be: a non-reduced family, a reducible family, and a cone family.
- **Rejection witnesses.** Every sampled rejection has an explicit numerical witness: either a Γ-fixed point on X, or a point of X where the Jacobian drops rank (σ_min/σ_max < 10⁻⁷).
  - 6777/1: 15 of 15 fixed-point rejections and 15 of 15 singular rejections.
  - 6890/1: 10 of 10 and 10 of 10.

  So the certificate does not throw away good candidates.

## Numbers
| Quotient (CICY/Γ) | Models | Valid candidates¹ | R-candidates (λ_Ω ≠ 1) | Certified R² | Pass |
|---|---|---|---|---|---|
| 6770/1, 6770/2 | 6 + 6 | 8 each | 4 each | 4 each: reflections of P¹₄ or P¹₅, times Γ | 0 |
| 6777/1–4 | 8 × 4 | 5436 each | 3838 each | 2 each: reflection of P¹₄, times Γ | 0 |
| 6890/1, 6890/2 | 10 + 10 | 47 270 each | 35 138 each | 8 each: reflections of P¹₃ or P¹₄, and two P¹₁ × P⁴ reflections | 0 |
| 6732/1, 6732/2 | 10 + 10 | 423 894 each | 317 302 each | All 164 920 candidates per Γ that pass the physics filters fail the certificate (162 383 / 162 375 at a Γ-fixed point, 2 844 singular), and so does a random sample of 600 per Γ. *Exhaustive rerun (`RESULTS_ZN.md`):* 26 per Γ certify. All are involutions with λ_Ω = −1, and none is jump-free, μ-forbidding and Yukawa-allowing | 0 |

¹ Every covariant family is nonempty and X passes through no torus-fixed point. Every coordinate point is Γ-fixed, so a candidate that puts one on X already fails freeness.
² Smooth special member with Γ acting freely. 6770, 6777 and 6890 were certified exhaustively. On 6732, every candidate that could pass was certified: jump-free, μ-forbidding and top-Yukawa-allowing for some model. A seeded random sample was certified for the statistics.

Outcome tally over the smooth candidate–model pairs on 6770, 6777 and 6890:

| Outcome | Pairs |
|---|---|
| family jump (extra vector-like states appear at the special locus) | 56 |
| μ allowed (top-Yukawa status not resolved, see note) | 136 |
| μ forbidden, top Yukawa forbidden | 80 |
| **μ forbidden, top Yukawa allowed** | **0** |

**Note (correction, same day).** An earlier version split the 136 μ-allowed pairs into 117 (Yukawa forbidden) and 19 (Yukawa allowed). That split was an artifact.
- When μ is allowed, the H² state shares its phase with an H¹ state, so the two cancel in the virtual character and the H² phase is not visible.
- The engine then defaulted that phase to 0.

The μ-forbidden rows and the 0 are unaffected, because there the H² phase is visible.

## The dichotomy on one model, checked by hand (6770, model 1, Higgs pair (1,2))
Representatives (Čech):
- Q₁ = x₂/(x₃x₄) and u^c₁ = x₁/(x₃x₄);
- Q₂ and u^c₂ come from {x₃,x₄}·{x₅,x₆}/(x₇x₈);
- the H_d/L doublets come from x₇^{-a}x₈^{-b}/(x₃x₄), with a + b = 4 and a odd;
- the H_u partner in H² is 1/(x₃x₄x₇x₈x₉x₁₀).

**g₄: x₈ ↦ −x₈.**
- The doublets carry −1, and so does the H² partner, so the bilinear and μ are allowed.
- Q₁u^c₂H_u is allowed.

**g₅: x₁₀ ↦ −x₁₀.**
- The doublets carry +1 and the partner −1, so μ is forbidden.
- But then every Q and u^c carries +1 and H_u carries +1, so Q u^c H_u has phase +1 ≠ λ_W = −1, and the top Yukawa is forbidden.

The engine agrees with both lines.

## Out of class: which routes are actually open (`z4r_out_of_class.py`, `Z4R_OUT_OF_CLASS.json`)
**Factor permutations are closed for all 88 survivors, the 7487 models included.**
- The configurations do have permutation symmetries: 11 on 6770, 23 on 7487, 1 each on 6732 and 6777.
- But no survivor's line-bundle sum V is invariant under any nontrivial factor permutation (0 of 88).
- The P¹₄ ↔ P¹₅ exchange on 6770, named as a next step in an earlier draft, is impossible for a second reason as well: p₁ and p₂ carry opposite Γ-characters.

**Swap-type P¹ elements** (antidiagonal on a set F of P¹ factors; they commute with Γ projectively) must preserve two parities: every polynomial's Γ-character, and V's equivariant structure.
- They cannot on 6732, 6777 or 6890 (0 of 72 models).
- They can on 6770 (12 of 12), where swap composites on four P¹ factors pass.

**What is genuinely still open:**
1. Swap-composite symmetries on 6770 (12 models).
2. Elements of the Pauli centraliser on 7487 (4 models).
3. Phases of order 3, 8 or 12 on all of them (Lee's Z6^R, Z8^R, Z12^R and Z24^R).

Items 1 and 2 need the same extension of the engine: ⟨g⟩×Γ is no longer jointly diagonalisable, so traces have to come from eigenvalues and the smoothness certificate from non-monomial families.

## Caveats
- "Allowed by g" is necessary for a nonzero Yukawa, not sufficient. Since nothing passes, this only matters for any future positive.
- Jumps are detected from equivariant Euler characteristics.
  - That detects only forced jumps. A same-phase H¹/H² pair that appears at the special locus cancels in the character.
  - This cannot turn the null result into a pass, because extra states only remove passes.
  - The one pass found later (`RESULTS_ZN.md`) was checked directly instead: its Koszul E1 pages leave no room for a jump.
  - *Correction, same day:* an earlier version said this detection is exact for generic members of each special family.
- The smoothness certificate is exact for generic coefficients (Bertini plus Bernstein–Kushnirenko). It is validated by the controls and witnesses above, but it is not a symbolic proof.

## Consequence for Postulate A
The Z4^R route (P6b) does not reach any of the 84 in-class survivors through a diagonal geometric symmetry, and no factor permutation can act on any of the 88. Postulate A stays open. The only geometric routes left are the three listed above:
- swap composites on 6770;
- the Pauli centraliser on 7487;
- higher-order phases.

If those also come back empty, the μ-term has to come from singlet VEVs (the MuTerm entries list the S-dependent operators), and Postulate A needs a selection principle other than a discrete μ-symmetry.
