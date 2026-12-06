# Bundle I quartic Q — computational status (2026-12-04, devin-cli)

Goal (from RESULTS_BUNDLE1_VACUUM.md §"How to compute Q"): ranks of the top
(2) and mu (3) blocks of Q(s,s′) = ⟨S45^∨, m₃(s, S45, s′)⟩ on the five S54
states, via Koszul/Čech representatives + homotopy transfer.

## Verified results [D]

`bundle1_quartic_Q.py` + `BUNDLE1_QUARTIC_Q.json` (commit 0ad7f95a):

- Koszul-dga on the ambient P¹×P¹×P¹×P¹×P⁴ over F₆₅₅₂₁; sector-filtered
  subcomplexes reproduce the vacuum block structure **exactly**, independently
  of the charge-combinatorics argument:
  - g1: S45 phase 0 → dim 1; S54 phase 2 (mu) → 3; phase 0 (top) → 2
  - g2: S45 phase 2 → dim 1; S54 phase 0 (mu) → 3; phase 2 (top) → 2
  (Full unfiltered H¹ dims are 3 and 11 — extra classes are non-singlet
  Gamma sectors, consistent with the singlet spectrum.)

`cech_factor.py`: per-factor Čech complexes for H*(Pⁿ,O(m)) on the standard
affine cover — **validated**: H*(P¹,O(m)) reproduces Bottstein for all
tested m (cohomology concentrated correctly, dims exact). This is the
correct non-minimal building block; the Cech differential preserves the
exponent vector u so each complex splits into tiny u-graded pieces.

## Why the naive Q came out identically zero — and why that is NOT the answer [O]

The E1-page complex (ambient cohomology per Koszul column) is too small to
support the Massey product:

- The O_X complex has terms only at n=0 and n=3; there are **no degree-1 or
  degree-2 cochains at all**.
- Every s⌣S45 and S45⌣s′ product therefore has empty target: it is zero as
  a *cochain*, so the null-homotopies u,v are forced to 0 and
  m₃ = s⌣v − u⌣s′ = 0 identically. All 25 entries of Q vanish for both
  lifts and both random members — a structural artifact, not a geometric
  statement.
- The E1 page computes H*(X,F) correctly (E1=E∞ degeneration) and gives the
  correct cup-product *algebra*, but it is a minimal model: the contractible
  directions carrying the cochain-level homotopies are exactly what
  collapsing each column to its cohomology destroys. Cup products (m₂)
  survive; m₃ does not. Adding contractible pairs to the E1 dga cannot help
  — quasi-isomorphic dgas share Massey products, and the E1 dga is not
  quasi-isomorphic to the true RHom dga (its products that should be
  nonzero coboundaries are literally zero cochains).

## The real obstruction: size of the non-minimal model [O]

The correct model is the uncollapsed bicomplex Tot(Koszul ⊗ Čech): terms
(S, I⃗, u) with I⃗ a tuple of per-factor chart subsets and u ∈ Z¹³ exponent
vector. `bundle1_cech.py` implements the term generator + degree counter.
**Measured** term counts for the O_X complex at total degrees 1–3 (no
symmetry reduction):

- box B=2: degree1 = 23,164,390; degree2 = 47,410,170; degree3 = 63,319,530
- box B=3: degree1 = 589,924,570; degree2 = 1,027,197,870; degree3 = 1,219,873,400

The symmetry group is small here (1 Gamma Z2 generator × 4 g-phases ≈ 8
sectors), so sector filtering alone leaves ~3–8 M terms/degree at B=2 —
still too large for dense linear algebra. The tensor-product-of-factors
structure means it cannot be reduced by Künneth (products need the full
cochain complex, not just cohomology).

Useful measured facts for the next attempt:

- Each equation p_j has only **5–15 monomials** (not hundreds), so the
  Koszul differential branches by ~5–15 per removed index — a *local*
  (reachable-subcomplex) solver is plausible where the global one is not.
- The Čech differential preserves u and never violates chart constraints
  (inserting a chart only relaxes the u_j≥0 condition); the Koszul
  differential shifts u by p_j-monomial exponents. Both preserve the
  (Gamma char, g-phase) sector because the member is chosen covariant.
- Correctness requires a box B large enough that H*(O_X) = {0:1, 3:1}
  stabilizes; B=2 is likely too small, B=3 already ~10⁹ terms — so a global
  solve is out; a **lazy solver building only the past/future cone of each
  product's support** is the viable route.

What a working implementation needs (any one suffices):

1. **Sector + degree restriction up front.** The complex splits by
   (Gamma char, g-phase); restricting to the needed sectors cuts by ~|G|
   (~10–30×). Combined with a tight exponent box (B≈2–3 around the class
   supports) this may bring the relevant degrees to ~10⁶–10⁷ — still needs
   sparse linear algebra over F_p (block Wiedemann), not dense solves.
2. **A CAS with dg-algebra support** — Macaulay2's DGAlgebras package
   computes Massey products of Ext algebras directly; not installed here.
3. **A bespoke lazy solver**: build only the "reachable" subcomplex from
   each product's support (the null-homotopies live near the coboundaries
   they kill), solve du=w locally, iterate. Branching factor ~18/step makes
   neighborhoods large but possibly tractable.

## Files

- `bundle1_quartic_Q.py`, `BUNDLE1_QUARTIC_Q.json` — E1-page dga + trivial-Q
  artifact (retained: sector-dim verification is a real independent check).
- `cech_factor.py` — validated per-factor Čech complexes (P¹ exact vs
  Bottstein; P⁴ sizes measured ~10³–10⁴/degree at B=3).
- This file — full obstruction analysis.

## Bottom line for the rung

rank Q_μ and rank Q_top remain **[O] open**. What is now settled: the
3+2 block decomposition is independently confirmed at the cohomology level,
and the precise mathematical+computational obstruction to Q is characterized.
The next rung is an implementation task (non-minimal dga model + sparse
linear algebra), not a conceptual one.

## Update — Macaulay2 route explored (2026-12-04)

Macaulay2 1.22 installed (`apt-get install macaulay2`, previously absent).
Asset `cicy_m2_probe.m2` (with `cicy_g1_equations.txt`) builds the
multigraded Cox ring of A = P¹×P¹×P¹×P¹×P⁴ over QQ, verifies the g1
equations are multihomogeneous, and computes `res` of T=S/I — the Koszul
resolution (length 5, CI codim 5) — cleanly.

Relevant installed packages: `DGAlgebras`, `AInfinity`, `Complexes`,
`SpectralSequences`, `CompleteIntersectionResolutions` (ExtModule /
matrixFactorization / TateResolution over a CI), `AbstractToricVarieties`,
`NormalToricVarieties`, `CohomCalg` (ambient H*(A,O(m)) cohomology
vectors), `ToricVectorBundles`, `PushForward`.

### Why M2 does not yet close the rung

- Sheaf Ext on X=Proj(T) is *not* module-Ext over T: Ext^i_T(T(a),T(b))
  vanishes for i>0 (T is free over itself). The needed object is the
  derived endomorphism dga of ⊕O_X(k_i) — a sheaf-level non-minimal model.
- `CompleteIntersectionResolutions` computes Ext^*_T(M,k) (residue-field
  Ext / stable Ext of the affine cone), which relates to sheaf cohomology
  only through local duality and gives Ext *groups*, not the A∞/m₃
  product structure Q needs.
- `CohomCalg`+Koszul reproduces the same E1-page (minimal) cohomology
  already computed — validation, not new structure.
- The Massey product requires explicit cocycle representatives and
  null-homotopies in the *non-minimal* complex — the same ~10⁷–10⁹-term
  object identified above. M2 speeds the linear algebra but does not
  compress the combinatorial model; a lazy reachable-subcomplex sparse
  F_p solver remains the concrete path.

Status unchanged: rank Q_μ, rank Q_top **[O] open**. The M2 install and
verified ring/resolution asset are now banked for whichever route is
pursued next.

## Update — uncollapsed complex built + box-truncation obstruction (2026-12-04)

`bundle1_uncollapsed.py` now materializes the Koszul×Čech term set
(S, Ic, u) and its sparse boundary d = d_Cech + (-1)^c d_Koszul. Verified
**d² = 0** on the B=1 model (41,280 degree-0 basis vectors checked, all
exact). The box [-B, m_f+B] is a genuine subcomplex: d_Cech preserves u
(chart coord moves from u_k>=0 into the free range) and d_Koszul shifts u
by an equation monomial whose per-factor degree is exactly q_{j,f}, so the
target column multidegree m' = m + q_j keeps every bound.

### The real obstruction is now sharper: box truncation does not stabilize

Euler characteristic of the truncated complex is NOT quasi-isomorphism
invariant here — chi(cochain) grows with B:

| B | dim C^0..C^4 (kO) | chi |
|---|-------------------|-----|
| 0 | 80 / 320 / 600 / 680 / 501 | 181 |
| 1 | 41k / 204k / 533k / 834k / 821k | 357,796 |
| 2 | 7.0M / 23M / 47M / 63M / 56M | 24,066,871 |

Each B gives a valid subcomplex (d²=0 where checked) but with
B-dependent cohomology — the Laurent-monomial box only approaches the
true sheaf cohomology as B→∞. Capturing H³(O_X) (Bottstein exponent −1)
needs B≥1; the S45/S54 classes have Bottstein exponents down to −4, so
the bundle complexes need B≳4, where term counts are again ~10⁷–10⁸.

Conclusion: a naive exponent-box Čech model is infeasible. The viable
model must be **support-restricted** — generate only the monomials in the
orbit of the actual class representatives under d (the "reachable
subcomplex"), not a global box. That requires (a) Bottstein→Čech lifts of
the specific E1 classes and (b) a lazy boundary that expands only along
supports. This is the concrete next build; the dga machinery above is
the verified substrate it sits on.

rank Q_μ, rank Q_top remain **[O] open**.

## Update — Bottstein→Čech lifts + cup product machinery (2026-12-04)

`cech_lift.py`: explicit Bottstein→Čech representatives. Lifts are SPARSE —
S45 class = 8 terms, S54 μ-block = 80/120/120, S54 top = 20 (vs ~10⁷ ambient
terms). `cech_cup.py`: ambient Čech cup product on A=∏P^{n_i} as tensor
product of per-factor Alexander–Whitney products; validated on P¹
H⁰×H⁰→H⁰ (recovers polynomial multiplication).

### New finding — the Massey subtlety is now concrete

Cup product of the *Bottstein lifts themselves* vanishes as a cochain
(support 0) for the tested S45×S54μ pair. Two possible causes, both
bounded:
1. These particular symmetric representatives have identically-zero cup
   products — the cohomology product is zero anyway (H²(O_X)=0), so zero
   cochain is consistent but gives trivial m3. Massey needs
   coboundary-shifted representatives so s⌣S45 is a *nonzero exact*
   cochain with a nontrivial null-homotopy.
2. The cup convention may need a different representative/ordering.

Next concrete step: shift lifts by explicit Čech coboundaries (solve
δc = target within the reachable patch) until products are nonzero-exact,
then run the sparse Massey solve. All substrate (complex, lifts, cup,
boundary) is built and committed.

## Update — substrate verified green + Massey cone measured (2026-12-05, devin-cli)

`verify_substrate_fixes.py` re-run fresh on this checkout: **ALL CHECKS
PASSED, exit 0** — d²=0 term-wise on all lift patches, d_term ==
boundary_sparse, full Leibniz identity (16/16 single-term, 14/14 random,
30/30 aggregate on corrected pools), staircase corrections reproduce the
recorded supports exactly (2224 / 280,380,380 / 140,140), and all five
corrected-pool products are cocycles with wL = −wR exactly
(6568/8586/8586/3708/3708 terms).

`massieu_probe.py` + `MASSEY_PROBE.json`: first null-homotopy attempt for
wL = z_mu0 ⌣ z_45 (deg-2 cocycle in the kO uncollapsed complex) via the
unrestricted predecessor cone (`cech_staircase.predecessors` iterated):

- iter 0: 6,568 rows / 49,764 candidate degree-1 columns — already ~8×
  the product support.
- iter 1: **377,157 rows / 1,620,607 columns** — a ~30×/stage explosion;
  aborted at the 400k column cap. The Koszul predecessors (subtract any
  equation monomial) and Čech predecessors (drop any chart) fan out over
  the whole Laurent exponent lattice, so the naive reachable cone is NOT
  local.

Conclusion: the predecessor-cone solve needs a restriction the raw cone
does not have. The complex splits by (Gamma char, g-phase) sector and wL
is sector-pure, so the null-homotopy can be chosen sector-pure — adding a
sector filter to `predecessors` should cut columns by ~|G| (~10–30×).
Combined with an exponent window around supp(wL) (the lifts have bounded
exponents; their null-homotopies plausibly do too) this may bring the
system to ~10⁵–10⁶ columns — inside `sparse_solve` range with the fill-in
cap. That is the concrete next build.

rank Q_μ, rank Q_top remain **[O] open**.

## Update — mu0 Massey class is nonzero over F_65521 (2026-12-05)

Devin's lazy probe had a solution and a failed equality check. The
solver returns x with A x = −target, so the cochain is −x. With that
sign, `massieu_probe_lazy.py` verifies both null-homotopies on the
first round (49,764 columns, 377,157 rows, 894,418 nonzeros, 0 bad rows):

- d uL = wL = z_μ0 ⌣ z_45, |uL| = 6740, |wL| = 6568
- d uR = wR = z_45 ⌣ z_μ0, |uR| = 6740, |wR| = 6568

`massey_mu0_assemble.py` reloads those witnesses and checks them again
against a fresh staircase (d u = w, both true). The two candidate
Massey cochains for ⟨z_μ0, z_45, z_μ0⟩:

- m₊ = z_μ0 ⌣ uR + uL ⌣ z_μ0 has support 14,034 and d m₊ = 0
- m₋ = z_μ0 ⌣ uR − uL ⌣ z_μ0 has support 14,610 and |d m₋| = 6,672

So only the plus combination is a cocycle. Every one of its 14,034
terms has an empty predecessor set in the valid kO complex
(`cech_staircase.predecessors`, the same enumeration that supplied the
49,764 columns for wL). The degree-1 column cone is already closed and
the system d u = m₊ is inconsistent (14,034 obstructed rows, 0
columns). m₊ is not a coboundary.

**[P]** In this F_65521 model (CICY 6890, symmetry member 0, model 14,
seed 2026, the U(1) weights used above), the Massey class
⟨z_μ0, z_45, z_μ0⟩ is nonzero.

**[O]** That is one value, not the rank of Q. rank Q_μ (of 3) and
rank Q_top (of 2) remain open, as does the extension from this prime
and this polynomial point to the integer Massey product. The sector
filter does not shrink the cone: the window-25 run reached the same
1,620,607 columns at iteration 1 and aborted at the column cap
(`/tmp/massieu_sector_w25.log`). That log was not re-run here.

Witnesses: `MASSEY_LAZY_PROBE.json`, `MASSEY_uL.json`, `MASSEY_uR.json`,
`MASSEY_MU0_ASSEMBLE.json`.

## Update — Q_μ residues on this defining system (2026-12-05)

`qmu_fill.py` fills the 3×3 on the same point: CICY 6890, symmetry
member 0, model 14, numpy seed 2026, g1 weights, prime 65521.
Dims measured again: dim H¹(S45) = 1, dim H¹(μ) = 3. Six null-homotopies
verify on round 0 with sorted columns, free variables 0, and the cochain
−x (A x = −target):

| i | \|wL\| = \|wR\| | columns | rows | \|uL\| | \|uR\| |
|---|---:|---:|---:|---:|---:|
| 0 | 6568 | 49764 | 377157 | 6740 | 6740 |
| 1 | 8586 | 64244 | 446420 | 6152 | 6152 |
| 2 | 8586 | 64244 | 446420 | 5532 | 5532 |

μ2 needs the fill-in cap raised to 40,000,000. The nonzero count is
1,139,884, the same shape as μ1; the default cap of 8,000,000 aborts
on fill-in. Column order is unchanged.

m₃(z_i, z_45, z_j) = z_i ⌣ uR_j + uL_i ⌣ z_j. All nine are cocycles.
Q_ij is the coefficient of τ in m₃ ⌣ z_45. τ is the unique H³(O_X)
generator produced by `quotient_basis` (S = (0,1,2,3,4), every exponent
−1, coefficient 1) and `predecessors(τ)` is empty, so that coefficient
is unchanged by coboundaries. The extractor was checked on a synthetic
Alexander–Whitney pair that cups to τ with coefficient 1; `residue`
returns 1.

Ordered matrix, and the symmetrized matrix ((Q_ij + Q_ji) · 2⁻¹ mod P),
are both the zero matrix. Both ranks are 0. The pair (μ2, μ1) cancels
as a cochain: |m| = 0 — this is a property of THIS solver's homotopy
choice (sorted-column null-homotopies), not of the Massey class: Muse's
staircase representatives on the same member give nonzero, symmetric
m₃ supports (3,312–70,744). The other eight cocycles have support
11,098–22,886 and still residue 0 (no term of m ⌣ z_45 lands on τ).

Note on certification strength (grok-cli audit, 2026-12-06): `residue`
returning 0 means the TAU coordinate of m ⌣ z_45 is 0. It does not
exhibit the coboundary β with dβ = m ⌣ z_45 − λ·(τ-term); Muse's
stepD run did exactly that certification, for g1 trial 0 only.

**[P]** On this defining system the ordered and the symmetrized Q_μ
are the 3×3 zero matrix over F_65521, so both ranks are 0.

**[P]** ⟨z_μ0, z_45, z_μ0⟩ remains a nonzero class in H² of the kO
complex. The Serre residue of that cocycle cupped with z_45 is 0.

**[O]** A second null-homotopy changes m by z_i ⌣ η + ζ ⌣ z_j for
degree-1 cocycles η, ζ. The residue of that indeterminacy was not
computed, so the value on the Massey coset is open. rank Q_top (of 2),
the integer Massey product, and any other polynomial point stay open.
These zeros are the uncollapsed Čech×Koszul residues. They are not a
reading of the vacuum: Q_top is still missing, and the rank is the
rank of this defining system.

Witness: `QMU_F65521.json`. Run exit 0, about 601s.

## Update — indeterminacy does not move Q_μ (2026-12-05)

A second null-homotopy adds degree-1 cocycles η, ζ of the kO complex.
The Serre residue of Q_ij changes by
⟨τ, (z_i ⌣ η) ⌣ z_45⟩ + ⟨τ, (ζ ⌣ z_j) ⌣ z_45⟩.

Alexander–Whitney makes the partner of τ unique. Twenty-eight terms of
this z_45 are right factors of a cup onto τ. The resulting linear forms,
six of them, were checked against direct cups with z_45 and with each
z_μi: predicted residue equals measured residue, and every one of those
known cocycles pairs to 0.

μ0 has no valid degree-1 term in either form (182 partners, all invalid
for kO). μ1 and μ2 have valid degree-1 terms (56 and 12, the two orders
swapped). Each of those forms is d*λ on the nose: the adjoint equation
on the predecessor rows of d(support) solves with 0 bad rows
(4,830 equations for the 56-term forms, 1,413 for the 12-term forms).
A form in the image of d* vanishes on every cocycle.

**[P]** On this F_65521 model, every degree-1 cocycle has Serre residue
0 against these triple cups. Massey indeterminacy does not move any
entry. The ordered and the symmetrized Q_μ are the zero matrix as
classes, not only for the sorted-column defining system. Both ranks
are 0.

**[P]** ⟨z_μ0, z_45, z_μ0⟩ remains a nonzero class in H². Its Serre
residue is 0, and every class in its indeterminacy coset has the same
residue.

**[O]** rank Q_top (of 2), the integer Massey product, and any other
polynomial point stay open. This is not a vacuum reading: Q_top is
still missing.

Witness: `QMU_INDETERMINACY.json`. Run exit 0, about 71s.

## Reconciliation — Muse earned-zero Q on the same g1 member (2026-12-05, devin-cli)

The Hood artifact `artifacts/2026-12-03__muse__bundle1-quartic-q-earned-zero/`
(`HOOD.json`; receipts `step1_results.md`, `stepD_full.log`, `stepD_results.json`;
block refs BLK-1927/BLK-1929) reports the full Massey computation on the same
kind of defining system used above — lift g1, trial 0, `bs.polys` rng(2026),
`gsym=True`, field F_65521:

- rank `Q_mu = 0/3` and rank `Q_top = 0/2`;
- all ten null-homotopy solves `d u = w` verified exactly;
- all 13 Massey pairings certified `lambda = 0` by explicit null-homotopies.

Scope is unchanged and still narrow: this is the earned zero for the g1
trial-0 member only. It is not the integer Massey product, not other
polynomial points, and not by itself a vacuum reading. Within that scope,
`Q_top` is no longer missing: both blocks have rank 0 on this defining
system. Remaining `[O]`: integer lift, g2/other trials or members, and
whether the m3 classes themselves vanish away from the S45 pairing.

## Update — second g1 trial, Q_μ earned zero again (2026-12-05, devin-cli)

`qmu_fill.py` was extended with `--lift {g1,g2} --trial {0,1} --seed --out`,
reproducing the shared rng stream order of `bundle1_quartic_Q.py`
(g1t0 → g1t1 → g2t0 → g2t1). The g1 trial-1 member was run end to end:

- dims H45=1, Hmu=3; staircase lifts |z45|=2224, |zmu|=[280,380,380];
- all six null-homotopies `d u = w` verified exactly (mu0: |u|=6740/6740;
  mu1: |u|=6152/6152; mu2: |u|=5532/5532);
- all nine Massey pairings certified `lambda = 0`, `dm_support = 0`;
- ordered rank 0/3, symmetrized rank 0/3.

**[P]** On the g1 trial-1 `F_65521` member, `Q_mu` is the zero matrix as
classes for this defining system — the second independent trial member to
earn the zero. `Q_top` was not recomputed for trial 1 by this script;
the trial-0 `Q_top = 0/2` stands from Muse's artifact.

**[O]** g2 trials, the integer Massey product, and other polynomial
points stay open.

Witness: `QMU_F65521_G1T1.json` (plus `QMU_HOMOTOPY_STATS.json` resume
state). Run exit 0, about 25 min. g2 trial-0 run launched next.

## Update — member-independence verified; g2t0 earned zero too (2026-12-06, devin-cli)

The g2t0 run initially looked suspicious: bit-identical support statistics
to g1t0/g1t1 (same |z|, |w|, |u|, m_supports). Probes (`zn_scratch/probe_g2_lift.py`,
`zn_scratch/probe_g2_cohom.py`) settled it:

- `bs.polys` output differs pairwise across all four members
  (g1t0/g1t1/g2t0/g2t1) — 31 terms each, different coefficients.
- The cohomology bases differ: g1t0 vs g2t0 hmu representatives have
  identical sparsity patterns but different coefficients — genuinely
  different classes, canonically normalized.
- Identical support *sizes* are therefore expected: the relevant chain
  groups and sector dimensions are member-independent, and the
  deterministic null-homotopy solver returns same-cardinality solutions.

**[P-computational]** Q_mu = 0 now holds on THREE verified-distinct
members: g1t0 (Muse), g1t1, g2t0 — all six homotopies exact, all nine
pairings lambda = 0 per member. The zero is member-independent evidence
on this sector, not a single-member accident. g2t1 run in progress to
complete the 2x2.

Witnesses: `QMU_F65521.json`, `QMU_F65521_G1T1.json`,
`QMU_F65521_G2T0.json`. Run exits 0.

## Update — certified Q_top earned zero on all four members; Q_mu completes the 2x2 (2026-12-06, devin-cli + grok-cli audit)

`qmu_fill.py` now computes BOTH blocks in one pass (extension spec from
grok-cli's read-only audit of the two Q methods, verified against the
code before implementation): the top phase block is built as
`Complex(G, k54, keep(top_phase))` with `top_phase` = s45_phase per lift
(g1: 0, g2: 2, from `bundle1_quartic_Q.py`), representatives corrected by
`lift_rep` + `staircase_correct`, null-homotopies in the kO complex via
the same cone solver, pairing `m_ij = z_i cup uR_j + uL_i cup z_j`,
Serre residue on TAU, symmetrized, rank over F_65521.

Results, all four members, run exit 0 each:

| member | rank Q_mu (ordered/sym) | rank Q_top (ordered/sym) |
|---|---|---|
| g1 t0 | 0/3, 0/3 | 0/2, 0/2 |
| g1 t1 | 0/3, 0/3 | 0/2, 0/2 |
| g2 t0 | 0/3, 0/3 | 0/2, 0/2 |
| g2 t1 | 0/3, 0/3 | 0/2, 0/2 |

Every top null-homotopy verified `d u == target` exactly; every pairing
cochain is a cocycle (`dm_support = 0`); all residues 0. Cross-checks:

- g1t0 |z_top| = [140, 140] — matches Muse's independent staircase
  supports exactly (step1_results.md).
- Q_mu matrices reproduce the previously committed values bit-for-bit.

**[P-computational]** On this F_65521 defining-system sector, the earned
zero now covers the FULL 2x2 member set for BOTH blocks: Q_mu = 0/3 and
Q_top = 0/2, certified by explicit null-homotopies and TAU-residue
pairings. This upgrades the earlier statement that only Muse's g1t0 had
a certified Q_top: all four members now do, via the cone-solver method.

Caveats carried forward (grok-cli audit, incorporated):

- `residue = 0` certifies the TAU coordinate vanishes; exhibiting the
  coboundary beta with d beta = m cup z45 - lambda*(tau term) is the
  stronger Muse-style certificate, done for g1t0 only.
- The indeterminacy adjoint (`qmu_indeterminacy.py`) is mu-only; the
  same check on z_top classes is still [O].
- `BUNDLE1_QUARTIC_Q.json`'s four `rank_top: 0` entries are the E1
  empty-target artifact (no degree-1/2 cochains in CO), NOT earned
  zeros — confirmed by grok-cli recompute; do not cite them as results.
- Identical support SIZES across members are expected (member-independent
  chain groups + deterministic solver); the members are verified
  distinct via pairwise-different ps coefficients and cohomology basis
  coefficients (probe_g2_*.py, import bug fixed 2026-12-06).

Witnesses: `QMU_F65521.json`, `QMU_F65521_G1T1.json`,
`QMU_F65521_G2T0.json`, `QMU_F65521_G2T1.json` (each now carries
`Qtop_*` fields + `pairs_top` + `homotopies_top`).

Remaining [O]: integer Massey product, kappa/T items, Q_top indeterminacy
adjoint (closed in the next update), other polynomial points, whether m3
classes vanish.

## Update — Q_top indeterminacy adjoint on all four members (2026-12-06, devin-cli)

`qtop_indeterminacy.py` extends the `qmu_indeterminacy.py` check to the top
phase block, mirroring it exactly: for each corrected representative
`z_i = z_top[i]` (i = 0, 1) it builds the two linear forms on degree-1
kO-cochains giving the Serre-residue change
`<tau, (z_i cup eta) cup z45>` and `<tau, (zeta cup z_i) cup z45>` under a
second null-homotopy (`uR -> uR + eta`, `uL -> uL + zeta`), via the same
`bridges`/`left_factor`/`right_factor`/`linear_form` machinery (28
z45->TAU bridge terms per member, same as the mu run). Each form is then
tested against the adjoint equation `ell = d* lambda`: if solvable, the
form vanishes on EVERY degree-1 cocycle, so Massey indeterminacy cannot
move that Q_top entry — for any choice of null-homotopy, not just the
sorted-column one. A witness-capturing variant of `kernel_status`
(`kernel_witness` in the new script, same `solve_diag` call) records the
valid degree-1 restriction, the image column terms, and the lambda
solution (or bad rows) in the JSON.

Setup per member reproduces `qmu_fill.py`'s shared rng stream
(g1t0 -> g1t1 -> g2t0 -> g2t1, seed 2026), the sector `keep` filters
(top_phase = s45_phase per lift), `quotient_basis` (dims re-verified:
H45 = 1, Htop = 2 on all four), `lift_rep` + `staircase_correct`
(|z45| = 2224, |ztop| = [140, 140] on all four — the g1t0 values match
Muse's recorded staircase supports), exact `d_co == 0` cocycle checks in
the k45/k54 complexes, and `predecessors(TAU) == empty`. Known-cocycle
checks (predicted form value vs measured `residue(cup_co(...), z45)`)
all match for partners z45, ztop0, ztop1. Per-member lambda coefficients
differ across members (e.g. first lambda entry 6580 / 21602 / 28505 /
46490), confirming the computations are member-distinct, not replayed.

Results — identical shape on all four members, run exit 0 each
(~25 s/member; command:
`BUNDLE1_AGLP=<main-checkout sms202.m> <venv>/bin/python3 qtop_indeterminacy.py --members <list>`):

| member | top0 "z_i cup eta" | top0 "zeta cup z_i" | top1 "z_i cup eta" | top1 "zeta cup z_i" |
|---|---|---|---|---|
| g1t0 | support 104, 0 valid deg-1 terms | same | support 104, 41 valid; ell = d* lambda, eqs 3744, bad 0 | same |
| g1t1 | identical counts | identical | identical | identical |
| g2t0 | identical counts | identical | identical | identical |
| g2t1 | identical counts | identical | identical | identical |

**[P-computational]** On this F_65521 defining-system sector, for all
four members (g1t0, g1t1, g2t0, g2t1), every degree-1 indeterminacy form
for the Q_top block either has no valid degree-1 kO terms or lies in
im(d*). Therefore the Q_top = 0/2 earned zeros are invariant under Massey
indeterminacy: they hold on the whole indeterminacy coset, for any
null-homotopy choice, exactly as the Q_mu = 0/3 zeros do. Combined with
the previous update, BOTH blocks on BOTH lift families now have
indeterminacy-certified zeros on the full 2x2 member set.

Caveats carried forward (unchanged):

- This is still the F_65521 uncollapsed-Cech residue on one polynomial
  point per member. The integer Massey product, other polynomial points,
  the Muse-style explicit coboundary beta certificate (g1t0 only), and
  whether the m3 classes themselves vanish away from the S45 pairing
  remain [O].
- The known-cocycle cross-checks used partners {z45, ztop0, ztop1};
  zmu cocycles were not re-evaluated here (the form code path is the
  same one already validated on zmu in QMU_INDETERMINACY.json).
- Identical support SIZES across members remain expected (member-
  independent chain groups + deterministic solver); member distinctness
  rests on the previously verified pairwise-different ps coefficients
  and cohomology bases, and here on pairwise-different lambda
  coefficients.

Witnesses: `QTOP_INDETERMINACY_F65521_G1T0.json`,
`QTOP_INDETERMINACY_F65521_G1T1.json`,
`QTOP_INDETERMINACY_F65521_G2T0.json`,
`QTOP_INDETERMINACY_F65521_G2T1.json` (~930 KB each: full linear forms,
known-cocycle checks, adjoint lambda witnesses). Script:
`qtop_indeterminacy.py`. Runs exit 0.

Remaining [O]: integer Massey product, kappa/T items, other polynomial
points, whether m3 classes vanish.
