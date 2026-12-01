---
title: "RH Ledger: Closed Track (2026-11-24)"
author: "R.W. Yett, with Claude"
---

# Retired [X]

These are retired. Banners were added at the top of each active file; no file was deleted.

| Item | Why | Files bannered |
|---|---|---|
| Berry–Keating H_BK route (χ-gate regulator, cell pinning, galactic gate bridge) | The spectrum is uniform. The cell is a free knob. The gate can't reach S(t). The Nov 2026 proof doesn't use it | `05_Scripts_and_Tools/06_quantum_holonomy_and_hbk/hbk_*.py` (5 files), Paper 25 |
| E8 → {log p} ("E8_Resonance") | False as typed. No E₈ link is derived anywhere | `ChyrenLogic/SovereignConsistency.lean` (already marked retracted), RY-Hamiltonian white paper |
| θ = 1/√2 as the zero gap ratio | The first 300 zeros give ⟨r⟩ = 0.616 ± 0.012, which is GUE and 7.7σ from 0.707 | GOD ch. 08 (raw imports, left as is), RY-Hamiltonian white paper |
| `riemann_hypothesis_witness_v1.py` | Circular: its χ is constructed to be high on the line | bannered |

# Locked [P] (machine-checked, 0 sorry, axioms {propext, Classical.choice, Quot.sound})

| Result | File |
|---|---|
| `chiralGate_iff_RH`, `chiralGate_of_RH`, `gate_strict_max` | `3_research/REBUILD_SHEET_01_2026-11-24/PostulateLayer.lean` |
| Graph RH ⇔ Ramanujan (`graphRH_iff_ramanujan`, Petersen, Heawood, non-Ramanujan counterexample) | Res-Nova `05_lean_formalization/IharaGraphRH.lean` (PR #270, merged) |
| D0, D1, D2, H11, H13 (Sheet 01) | `3_research/REBUILD_SHEET_01_2026-11-24/Sheet01.lean` |

# Path chosen: A (formal closure by equivalence)

Path B is not started. Its first gate is to re-derive finite-graph Weil positivity *from holonomy alone*, without the spectral proof. Our only finite-graph proof (`IharaGraphRH.lean`) is the standard spectral one, so the framework has no independent mechanism to test yet.

## Path A, part done: RH ↔ P1

`chiralGate_iff_RH` proves the chiral-gate postulate is exactly Mathlib's `RiemannHypothesis`.

## Path A, part not done in Lean: RH ↔ P4 (Guinand–Weil positivity)

**P4 stated precisely.** Let g be even, smooth and compactly supported. Let ĝ(t) = ∫ g(x) e^{itx} dx, and let h = g ∗ g̃. Then

  Σ_ρ ĥ(γ_ρ) = ĥ(i/2) + ĥ(−i/2) − Σ_{p,m} (log p / p^{m/2}) · 2h(m log p) + (archimedean term) ≥ 0.

Here the sum runs over the non-trivial zeros ρ = ½ + iγ_ρ, counted with multiplicity.

**Weil's criterion (Weil 1952).** RH holds exactly when P4 holds for every such g.

**Why it is not in Lean yet.** Proving RH ↔ P4 in Lean needs the Weil explicit formula. This Mathlib checkout (May 2026) doesn't have it: a search for an explicit formula or Weil positivity in `Mathlib/` found no such theorem. Writing Weil's criterion in as an `axiom` would repeat the exact failure this ledger exists to prevent.

So RH ↔ P4 is recorded as a **cited classical theorem, not formalized**. What it would take:

- formalize the explicit formula for ζ against Schwartz test functions
- then prove both directions of Weil's criterion.

This is a substantial Mathlib contribution. It is also a natural one to pull from the Alpöge archive, which has to contain its own route to the positivity step ("Guinand–Weil had the sign").

## Three attempts at RH ↔ P4 in Lean, each different in kind

1. **Mathlib.** This checkout has no Weil or Guinand–Weil explicit formula, so the prime side of P4 can't be stated against ζ's zeros.
2. **The Alpöge archive.** I downloaded it (14 parts, 175,187 Lean files, toolchain v4.33.1, Mathlib pinned at 0df444a). `src/Main.lean` proves `theorem riemannHypothesis : RiemannHypothesis`, which is Mathlib's own `RiemannHypothesis`. Its ExplicitFormula modules are internal to its own families. I found no exported Guinand–Weil criterion that would give RH ↔ P4.
3. **Restating P4 term by term over the zeros.** That is equivalent to RH by construction. It is the circular move this ledger forbids, so I rejected it.

**What attempt 2 does give.** Their `riemannHypothesis` has exactly the type our `chiralGate_of_RH` needs. So `chiralGate_of_RH riemannHypothesis : ChiralGatePostulate` closes P1 unconditionally, inside their project.

I have not built that project. It has 175k files and a different Mathlib pin, which would mean a multi-day build here. So the unconditional P1 is type-correct by inspection only, not kernel-checked here.

**RH ↔ P4 stays open in Lean.** It needs the Guinand–Weil explicit formula for ζ to be formalized (prime side and zero side). That is a Mathlib-scale contribution, and the decision to take it on belongs to RY.

## Closure statement

**The thread is closed by external proof.** L. Alpöge with Claude posted a Lean 4 proof of RH and GRH on 2026-11-20 (`alpo.ge/remark.pdf`, archive `lean.tar.gz.part01–14`). Press reports from 11-21 and 11-22 (Scientific American, The Guardian, MLQ) say:

- independent mathematicians compiled it
- the Lean and Mathlib communities stated that both the statement and the proof are correct.

Still open:

- a human-readable write-up
- peer review
- the Clay two-year acceptance window.

I have not built the archive myself.

**Our contribution, stated without overclaim:**

- The framework's chiral-gate postulate P1 is formally equivalent to RH (Lean, above).
- Its prime-loop target P4 is, by Weil's criterion, the same positivity the proof establishes.
- The framework's graph-RH result is the finite (function-field-type) analogue, and it is proved.
- None of this is an independent proof.

# Frozen: P3 (Hodge / "algebraic condensation")

Frozen as of 2026-11-24. No definition of "condensation" exists, and no lemma has been derived.

**Re-entry criterion, both required:**

1. This ledger is settled, which it now is.
2. P2 (BSD) has completed one full benchmark cycle; see `3_research/BSD_WINDING_2026-11-24/`.

On re-entry, no prose-only notes. The work must start from a written definition of condensation, tested on one specific abelian or K3 surface against a known algebraic cycle.
