---
type: ledger
name: "Conditional Architecture — Millennium Correspondence Sketches"
status: canonical
epistemic_status: "[C] conditional / [O] vacuous — none proved"
targets: ["[[VOLUME_I_SOVEREIGN_LINEAGE]]", "[[D44_god_claim_graph_lean_audit]]", "[[DEPOSIT_VERIFICATION_LEDGER]]"]
tags: [ledger, lean, conditional, millennium, deposit]
verified: "axiom sets and theorem statements read directly, 2026-08-28"
date: 2026-08-28
---

# Conditional Architecture Ledger

**Nothing in this file proves a classical open problem, and nothing in it
claims to.** This ledger exists so that the correspondence sketches in the
Chyren Lean corpus can be deposited *honestly* — as conditional architecture and
as scaffolding — rather than excluded or, far worse, mislabelled.

## The rule that governs every row below

A theorem that **assumes** a hard result and derives consequences is a
**conditional result**. That is a normal, publishable form: mathematics is full
of "assuming RH, then X." It is `[C]`.

It is *not* a proof of the assumed result, and **no amount of downstream
validation converts it into one.** Peer review of the physics tier does not
discharge `riemann_hypothesis_ASSUMED`. The arrow runs the wrong way:

- What these files do: **assume** the problem → derive consequences
- What a claim would need: **derive** the problem from something already proved

A conditional result becomes unconditional if and only if someone proves the
assumption. Until then the honest stamp is *"Conditional on X, the framework
yields Y."*

## Tier A — Genuinely conditional `[C]`

These name the hard result as an explicit axiom and reason from it. The
assumption is visible in the source, which is what makes them honest.

| File | Assumed axiom | Thms | Status |
|---|---|---:|---|
| `RiemannHypothesis_CorrespondenceSketch` | `riemann_hypothesis_ASSUMED` | 17 | `[C]` conditional on RH |
| `P_vs_NP_CorrespondenceSketch` | `p_neq_np_ASSUMED`, `p_neq_np_implies_sat_not_in_p`, `factorization_not_in_p_security_assumption` | 17 | `[C]` conditional on P≠NP |
| `NavierStokes_CorrespondenceSketch` | `navier_stokes_uniqueness_serrin` | 21 | `[C]` conditional on Serrin uniqueness |
| `BSD_CorrespondenceSketch` | `mazur_torsion_classification`, `yett_bsd_winding_equivalence` | 49 | `[C]` — but see note |
| `NavierStokes_..._Reduced` | `leray_weak_existence_ASSUMED` | 5 | `[C]` |
| `RiemannHypothesis_..._Reduced` | `sovereign_states_at_gate` | 9 | `[C]` |

**Note on BSD.** `mazur_torsion_classification` is a *real external theorem*
(Mazur 1977), and assuming it is legitimate in the same way
`RamanujanSatakeHarmonics` assuming Deligne's bound is legitimate.
`yett_bsd_winding_equivalence` is **not** external — it is the framework's own
claim, asserted as an axiom. Those two axioms have different standing and must
never be cited as though they had the same one.

## Tier B — Vacuous `[O]`

These carry **zero axioms**, which looks stronger and is weaker. They need no
assumptions because they prove tautologies over toy record types. They are not
conditional on anything, so they cannot be deposited as conditional results
either.

| File | Thms | What it actually proves |
|---|---:|---|
| `YangMills_CorrespondenceSketch` | 61 | `ym_functional_nonneg (ym_val : Nat) : ym_val ≥ 0` — a `Nat` is always ≥ 0. `vacuum_is_minimum (h : ym_val = 0) : ym_val = 0 := h` — returns its own hypothesis. The rest is arithmetic on `sunDim N = N*N-1`: `sunDim 3 = 8` by `decide`. Correct, and unrelated to the mass gap. |
| `Poincare_Perelman_CorrespondenceSketch` | 20 | `IsSimplyConnected (_M : Manifold3)` **ignores its argument** — the underscore is in the source — and is then proved `trivial`. `S3_dimension : S3.dim = 3 := rfl` reads a field off a record literal. |
| `Hodge_CorrespondenceSketch` | 18 | Record algebra over `ProjectiveVariety` / `HodgeClass` structs; `hodge_conjecture_P1` is a statement about ℚ. |
| `ChyrenLogic/YettMillennium` | 27 | `bracket_generation_lower_bound (hm : 2 ≤ m) : 2*m - 3 ≥ 1`; `threshold_valid : (0.7:ℝ) ∈ Set.Ioo 0 1`. Header advertises "classical open problem mappings". |

## The Yang-Mills mass gap theorem — a name/statement mismatch `[O]`

`ChyrenLogic/StiefelSpectralGap.lean:303` carries the corpus's strongest-sounding
result:

```lean
theorem yang_mills_mass_gap_positive (N : ℕ) (hN : N ≥ 2) :
    ∃ Δ_YM : ℝ, Δ_YM > 0
```

**The conclusion is "there exists a positive real number."** `Δ_YM` is a bound
variable; nothing in the statement connects it to Yang-Mills, to `N`, or to the
Stiefel gap. The proof destructures the axiom
`yang_mills_gap_equals_stiefel_gap` and keeps the positivity component.

**[P] Demonstrated, not asserted.** The identical statement compiles with no
axiom, no manifold and no Casimir bound:

```lean
theorem yang_mills_mass_gap_positive_PROBE (N : ℕ) (hN : N ≥ 2) :
    ∃ Δ_YM : ℝ, Δ_YM > 0 := ⟨1, one_pos⟩
```

Lean exit 0, with a linter warning that `hN` is **unused** — even the hypothesis
`N ≥ 2` does no work.

**The file itself is honest.** Its docstring names
`yang_mills_gap_equals_stiefel_gap` as "the one remaining axiom" and its summary
calls it "the actual open frontier." The defect is confined to the theorem's
*name*, which promises the classical open problem while its *statement* delivers
`∃ x : ℝ, x > 0`.

**[O] Recommended:** rename to what it proves — `stiefel_gap_positivity_transfer`
or similar — following the precedent `CartanTrialityGenerations` already set by
suffixing its own weak theorems `_DEFINITIONAL_PLACEHOLDER`. And strengthen the
statement to bind `Δ_YM` to the Stiefel gap, which is what the axiom actually
asserts and what would make the theorem say something.

**The discriminator is substitutability**, the same test applied in
[[D44_god_claim_graph_lean_audit]]: replace the mathematics in the statement
with nonsense and see whether the proof still closes. For every Tier B row it
does.

## What may be said in a publication

**Permitted:**
- "Conditional on RH, the framework yields …" (Tier A, naming the axiom)
- "Formal scaffolding for a correspondence between … and …, with the
  correspondence itself assumed" (Tier A)
- "Type-level architecture; the mathematical content is not yet formalised"
  (Tier B, if included at all)

**Forbidden:**
- Any use of "proved", "solved", "verified", or "machine-verified" for a
  classical open problem
- Citing a Tier B file's zero-`sorry`, zero-`axiom` status as evidence of
  anything. Zero axioms here means the statements are too weak to need one.
- Aggregating these theorem counts into a corpus-wide "N theorems verified"
  figure

## Deposit disposition

Tier A ships, in a directory named `conditional_architecture/`, with this ledger
alongside it. Tier B ships only if it ships labelled — and it does not enter any
count of verified results.

The reason to deposit rather than delete: **an assumption stated in the source is
a virtue.** These files name what they assume. That is exactly the property that
lets a reader check them, and it is the opposite of the failure mode this corpus
has actually suffered, which was strong-sounding names over weak content.

---
#ledger #lean #conditional #millennium #deposit #information-tension
