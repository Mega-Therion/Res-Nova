# Geometric μ-symmetry: orders 3, 8, 12 and 24, non-R symmetries, and the non-diagonal class. Results (2026-12-01)

Pre-registrations, each committed before its run:
- `PREREG_ZN.md` (7879b6b1): the diagonal class at orders dividing 24, R and non-R.
- `PREREG_ND.md` (775e9f3f): the non-diagonal class on 6770 and 7487.

This extends `RESULTS_Z4R.md`.

| File | Role |
|---|---|
| `z4r_screen.py` | Diagonal engine, now with any μ_N (`--N`), `--exhaustive` and `--nonR`. The defaults reproduce the Z4^R run. |
| `nd_screen.py` | Non-diagonal engine: monomial-matrix Koszul–Bott traces, exact Reynolds families, explicit V-parity. |
| `fp_certify.py` | Independent smooth and Γ-free check of one member, by msolve Gröbner bases over F₆₅₅₂₁. |
| `e1_rigidity.py` | Koszul E1-page rigidity, i.e. whether any cohomology can jump. |
| `zn_report.py`, `ZN_SCREEN.json` | Merged diagonal-class output. |
| `ND_SCREEN.json` | Non-diagonal output, slimmed: stats, the need set, every certified entry, and the passes. |
| `zn_validation/` | Gates and cross-checks. They read the run outputs from `$ZN_SCRATCH`. |

## Update, same day: the top Yukawa computed (`top_yukawa.py`)
**Method.** When the Koszul types sum to dim 𝒜, the holomorphic coupling is the ambient cup product of the three top chain elements. The normal-bundle indices are contracted with ε (Blesneag–Buchbinder–Lukas, arXiv:1607.03461, eq. 4.11: only the term a_i = τ_i survives). It does not depend on the complex structure.

**Result for Bundle I: the renormalizable top Yukawa vanishes identically**, in both descriptions and on both quotients. Two things kill it:
- P¹₄ receives no top-degree class, so the Künneth degrees cannot add up;
- the N* indices of u^c and H_u overlap, so the ε contraction is zero.

**Bundle II vanishes too**, by the inequality. In fact the same holds for every one of the 84 in-class models.

**Engine check.** A constructed control triple gives a nonzero coupling, so the zeros are not an engine artifact.

**Consequence.**
- The "top Yukawa not identically zero" check, item 2 below, does not separate Bundle I from Bundle II. Both have a zero renormalizable top Yukawa.
- In this survivor set the top mass has to come from singlet-dressed operators, such as the database's YukawaUp entries S₅₄ Q u H. That is the same mechanism μ needs.
- **The selection therefore stands at two bundles, I and II, under the pre-registered criterion** (symmetry-allowed top Yukawa).
- The next discriminator is the dressed top coupling: which g-even singlet combinations multiply QuH_u, and with what suppression.

## Bottom line
**The criterion selects one bundle.** The criterion is a geometric symmetry that forbids μ, keeps a nonvanishing top Yukawa, and is anomaly-free on a smooth member with Γ free.

1. **What passed the pre-registered conditions** (P-b, P-c, P-d, P-e, jump-free): two bundles, both through an ordinary (non-R) Z2.
   - **Bundle I.** It lives on the Calabi–Yau threefold with h¹¹ = 5, h²¹ = 37, χ = −64 and c₂ = (24, 24, 24, 24, 56). The database lists this one manifold three times, as CICY 6890, 6732 and 6777, and marks them redundant (`Redun`).
     - Its line-bundle sum is carried by 16 survivor entries, each on all of that configuration's Z2 quotients: 6890 #14 and #23, 6732 #18 and #29, and 6777 #13 and #14. The identification uses class maps that preserve the triple intersection numbers and c₂.
     - The screen detects the symmetry on six of them: 6890 #14, and 6732 #18 and #29. On the others, the class identification is not induced by a coordinate symmetry of the configuration, so the same symmetry need not be diagonal in those coordinates. It is not detected there, and nothing contradicts it.
   - **Bundle II.** CICY 6770, models 5 and 6, on both quotients, through a swap composite.
2. **Added check, not pre-registered: is the top Yukawa forced to zero?**
   - **The theorem.** Blesneag, Buchbinder and Lukas (arXiv:1607.03461, eq. (1.2)): λ(ν₁, ν₂, ν₃) = 0 whenever τ₁ + τ₂ + τ₃ < dim 𝒜. Here τ is the ambient cohomological degree that an H¹ class descends from.
   - **Bundle II fails.** Its top-Yukawa triple has types 1 + 1 + 2 = 4, below dim 𝒜 = 5, so every top-Yukawa coupling vanishes identically.
   - **Bundle I is not forced to vanish.** Its types sum to exactly dim 𝒜 in both descriptions where it passes: 1 + 2 + 5 = 8 on 6890, and 1 + 2 + 6 = 9 on 6732. The two descriptions agree, as they must.
   - **So, requiring a top Yukawa that is not identically zero, Bundle I is the unique selection [D within the screened classes].** **7487 is closed.** On all 4 of its models, every centralizer element breaks V's equivariant structure (V-parity). Every one of the 3,456 X↔Y normalizer elements per quotient puts a Γ-fixed point on X (0 certified).
3. **No R-symmetry passes in any screened class.**
   - **Order 3** (Z6^R, Z12^R, Z24^R). No non-identity μ₃ element certifies on any diagonal pair:
     - 6770 has none valid at all;
     - 6777: 0 of 392;
     - 6890: 0 of 3,584;
     - 6732: 0 of 34,590 per Γ.

     By the reduction lemma, every element with a nontrivial 3-part is dead.
   - **Orders 4 and 8** (Z8^R). The μ₄ certification is exhaustive, R and non-R, on all 10 diagonal pairs, and every certified element is an involution. So no element has λ_Ω = ±i, and no order-8 lift can certify, because its square would be a certified element of order 4.
   - **Order 2** (Z4^R). 0 of 84 (`RESULTS_Z4R.md`), reproduced exactly by the regression.
   - **Swap composites on 6770.** The 3-part g⁸ of a swap composite is a diagonal μ₃ element, and on 6770 the only valid one is the identity. Its square g² is a diagonal μ₄ element, and none of order 4 certifies. So κ ∈ μ₄ covers every order dividing 24.
   - **7487.** The Wilson-line-preserving normalizer D4 has no element of order 3 and none of order 8.
4. **Why a Z2 can do it: the Wilson line.**
   - Lee et al.'s argument, and the Lean theorem `ordinary_never_anomaly_free`, assume SU(5)-universal charges. Under that assumption complete multiplets cancel in A₃ − A₂, which leaves q_Hu + q_Hd ≡ 0.
   - The Wilson line splits each 10. In Bundle I, Q and u^c from the same H¹(L₄) carry opposite g-charges, and the split 10s pay the anomaly the Higgs pair would owe.
   - On 6890, g = r₃r₄ is the product of two certified R-reflections. Each one alone obeys the Z4^R dichotomy, in which forbidding μ kills the top Yukawa. The non-R product escapes it.
   - This answers P6's question, whether ITT's Z2 ("two hands") can forbid μ: with the charges the Wilson line actually produces, it can.

## Bundle I: the symmetry, field by field
**The symmetry.**
- In 6890 coordinates it is the double reflection g that sends the second homogeneous coordinate of P¹₃ to minus itself, and does the same on P¹₄.
- In 6732 coordinates it is a reflection of P¹₂ and P¹₄ together with one P⁵ coordinate.
- λ_Ω = +1. The charge table is identical in both descriptions and on both quotients:

| Field | Origin (6890 labels, 1-based) | Charges under g, one sign per state |
|---|---|---|
| Q | H¹(L₄), H¹(L₅) | −; +, − |
| u^c = e^c | H¹(L₄), H¹(L₅) | +; +, − |
| d^c | H¹(L₂₄), H¹(L₂₅) | +; −, − |
| L | H¹(L₂₄), H¹(L₂₅) | +; −, − |
| H_d | H¹(L₄₅) | + |
| H_u | H²(L₄₅)*, by Serre duality | − |

**Allowed or forbidden:**
- μ and LH_u: forbidden.
- Top Yukawa (Q₄u^c₅H_u and Q₅u^c₄H_u): allowed, and not forced to vanish by the type theorem. Its value is not yet computed.
- Down and lepton Yukawas: some entries allowed.
- Dimension-4 RPV and dimension-5 proton-decay operators: some components allowed. This Z2 is not a matter parity.

**Where μ comes from [O].** g is not an R-symmetry, so μ needs g broken by the VEV of a g-odd field.
- Several bundle-moduli singlets are g-odd. For example, all three S₂₄ states are.
- The database lists μ operators with singlets, such as S₄₅S₅₄H H̄ and S₂₄S₄₅S₅₂H H̄.
- So μ_eff ∝ ⟨S⟩, through the singlet-VEV route, with a geometric Z2 protecting μ = 0 at the symmetric point.
- A spontaneously broken Z2 can form domain walls [O].

**Checks on Bundle I.**
- **Smooth and Γ-free.** The Bertini plus Bernstein–Kushnirenko certificate says so. msolve over F₆₅₅₂₁ confirms it independently:
  - 2 members per 6890 quotient;
  - 1 member for each of the 24 distinct passing families on 6732. Result: 24 of 24 smooth and Γ-free.
- **Rigid spectrum.** All 15 matter bundles of each passing entry have rigid Koszul E1 pages, so the charged spectrum is exactly the MSSM at every complex structure.
- **Anomaly-universal.**
- **Standing assumption of the class.** The complex structure sits at the symmetric locus.

## Bundle II (6770): what it does and why it drops out
**The symmetry.**
- A swap composite of order 2. It is the swap X on three P¹ factors, {P¹₂, P¹₃, P¹₄} for model 6 and {P¹₂, P¹₃, P¹₅} for model 5, times a reflection on one of the remaining two factors.
- λ_Ω = +1.

**It passes the pre-registered conditions:**
- it forbids μ and LH_u;
- its top Yukawa is allowed by symmetry;
- it is anomaly-universal;
- the F_p certificate shows the member smooth and Γ-free. The families are not monomial, so this exact Gröbner test is the certificate itself;
- all 15 bundles are rigid.

**The physics does not depend on the basis.** Conjugating the swapped factors by the Hadamard matrix makes g diagonal and Γ a swap, and every label and multiplicity agrees.

**Why it drops out.** Its top Yukawa vanishes identically by the type theorem (1 + 1 + 2 < 5). This is a property of the bundle, independent of the symmetry.

**Two corrections during the non-diagonal run, recorded here.**
- **V-parity.** The pre-registration said a V-parity failure would show up as non-integral multiplicities. It need not: for anticommuting operators tr(gγ) = 0, so the Fourier transform can come out integral anyway. The first run therefore labelled 6770 candidates on models where g is not a symmetry of V. That run was discarded, and `nd_screen.py` gained an explicit commutator test (`v_parity`) before any result was used.
- **The anomaly gate.** It was worded "P-c on every jump-free pair". P-c fails on uncertified candidates, whose members are singular or not Γ-free; the same thing happened on 6777 in the Z4^R run. The gate intended, the same as G3 of `PREREG_ZN.md`, is P-c on certified jump-free pairs. It holds on all of them: 8 of 8 on 6770/1 and 10 of 10 on 6770/2.

## Validation
**Pre-registered gates**
- **G1.** The N = 4 regression reproduces `Z4R_SCREEN.json` exactly on all 10 pairs:
  - n_valid and n_R;
  - the certified-R lists;
  - on 6732, n_need = 164,920 with 0 certified, plus the sample statistics and fail reasons.
- **G2.** V3 at N = 3: 10 of 10.
- **G3.** P-c on certified jump-free pairs: 1348 of 1348 in the diagonal class, and all of them in the non-diagonal class.
- **G4.** Numerical witnesses for μ₃ rejections:
  - 6777/1: 15 of 15 fixed-point and 15 of 15 singular;
  - 6890/1: 10 of 10 and 10 of 10.

**Non-diagonal engine, before its run**
- V-ND1: 84 of 84 against the linear-form engine;
- V-ND2: 252 of 252, Lefschetz on 7487;
- V-ND3: 16 of 16.

**Added because passes appeared**
- **Projection conventions against the per-degree database data.** All 146 sectors of the 52 numeric-rank models agree. V1's per-character Euler characteristics are uniform under a free action and could not test this.
- **F_p certificate controls.**
  - Accepted: the 6770 generic and g₄ families.
  - Rejected: the three known-bad 6770 families, and four candidates that the Bernstein–Kushnirenko certificate called singular, three of them at the smoothness step.
  - Why one member suffices: the singular and fixed loci are closed over Spec Z.
- **E1 rigidity.** Every passing entry is rigid in all 15 bundles. Every 6770 model is rigid. The 7487 models are rigid except in L₄₅.
- **Basis independence of the swap physics:** 12 of 12 (the Hadamard check).
- **Kähler-class maps** between 6890, 6732 and 6777 that preserve d_rst and c₂: four per pair. These are what identify Bundle I's 16 entries.

## Numbers (diagonal class; certification exhaustive)
| Quotient | Models | μ₃: valid / certified | μ₄: valid (R / non-R) | μ₄: certified (R / non-R) | Passing models |
|---|---|---|---|---|---|
| 6770/1, 6770/2 | 6 + 6 | 0 / 0 (only the identity is valid) | 7 (4 / 3) | 4 / 3 | none (diagonal) |
| 6777/1–4 | 8 × 4 | 392 / 0 | 5 435 (3 838 / 1 597) | 2 / 1 | none |
| 6890/1, 6890/2 | 10 + 10 | 3 584 / 0 | 47 269 (35 138 / 12 131) | 8 / 3 | 14 on each |
| 6732/1, 6732/2 | 10 + 10 | 34 590 / 0 | 423 893 (317 302 / 106 591) | 26 / 25 | 18 and 29 on each |

Outcomes over certified μ₄ candidate–model pairs:

| Outcome | R | non-R |
|---|---|---|
| family jump | 72 | 0 |
| μ allowed (H² phase not visible; see the `RESULTS_Z4R.md` note) | 616 | 292 |
| μ forbidden, top Yukawa forbidden | 104 | 284 |
| **μ forbidden, top Yukawa allowed (pass)** | **0** | **52** |

**Non-diagonal class**

| Pair | Candidates | Valid | V-parity fails (model pairs) | Certified | Passes |
|---|---|---|---|---|---|
| 6770/1 | 33 616 | 11 392 | 67 840 | 8 | models 5 and 6 |
| 6770/2 | 33 616 | 11 392 | 67 840 | 10 | models 5 and 6 |

| 7487/3 | 20 464 | 4 440 (984 centralizer, 3 456 normalizer) | 984 (all centralizer) | 0 | none |
| 7487/4 | 20 464 | 4 440 | 984 | 1 (a sampled centralizer element that is not a symmetry of V) | none |
| 7487/5 | 20 464 | 4 440 | 984 | 0 | none |
| 7487/6 | 20 464 | 4 440 | 984 | 1 (likewise) | none |

On 7487 every normalizer-coset candidate fails the F_p certificate at a Γ-fixed point. All 27,648 trials across the four quotients failed at a fixed point. So no normalizer element is ever labelled.

## Consequence for Postulate A
**Postulate A now has a working answer within the screened classes: Bundle I.** The criterion is a geometric symmetry that forbids μ while keeping a top Yukawa that is not identically zero, anomaly-free, on a smooth Γ-free member.
- It picks out one bundle among the 88 survivors.
- The database carries that bundle 16 times, and the screen detects its symmetry in 6 of those entries.
- The symmetry is a Z2, the structure P6 asked about.

**Next rungs:**
1. Compute Bundle I's top Yukawa. The type theorem allows it; the value is not yet computed.
2. Build μ from g-odd bundle moduli. The singlets and S-dependent μ operators are in the database.
3. Fix matter parity, since the Z2 leaves some dimension-4 and dimension-5 operators allowed.
4. **Literature sweep (paper prep).** Discrete symmetries in heterotic line-bundle models: Lukas, Constantin, Buchbinder, Anderson and others.
