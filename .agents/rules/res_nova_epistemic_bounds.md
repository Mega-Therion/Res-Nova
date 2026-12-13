---
name: res_nova_epistemic_bounds
description: Always-on canon pointer and guardrails for Res-Nova. Read RULINGS.md and CANON.md before writing anything about the theory.
always_on: true
---

# Res-Nova: read the canon first

**Authority order.** If a lower item disagrees with a higher one, the lower one is wrong.
1. `RULINGS.md`: R.W. Yett's rulings, dated and sourced.
2. `CANON.md`, the one-page card, and the paper it is generated from: `manuscripts/2026-12-02-itt-evidence/itt_evidence_manuscript.pdf`.
3. `CURRENT_STATE_READ_THIS_FIRST.md`, the dated ledger of results.
4. Everything else. That is history and working files, not canon.

**Agent-written requirements carry no authority until R.W. Yett ratifies them.**
- Precedent: Erratum E-16 records that the joint Cassini × SPARC requirement was agent-written and that he never stated it.
- If an agent's "correction" overrode something he said, his original stands until he rules otherwise.

1. **Scope (ruling of 2026-11-21, E-16).**
   - μ_std(x) = x/√(1+x²) with the measured a₀ is the galaxy law. It covers the low-acceleration regime and is scored on galaxies.
   - Newtonian gravity and GR govern the solar system and the other high-acceleration regimes.
   - The Cassini quadrupole Q₂ is not a gate on μ_std, a₀, or SPARC.
   - Never write that μ_std fails Cassini, and never write that it clears Cassini.
   - Never reopen a solar-system screen as a requirement.
   - Saturn numbers are out-of-domain extrapolation records only.
2. **Two inputs.** The shape μ_std is an adopted axiom; equivalently it is one geometric postulate, Fisher angle = slope angle (the celerity). The scale a₀ is declared as cH₀/2π, and its 2π is open. Never write "zero free parameters".
3. **SPARC.** The fits evaluate the algebraic relation g·μ_std(g/a₀) = g_bar. Never say the pipeline solves an AQUAL PDE per galaxy.
4. **Dwarfs.**
   - The on-disk run is one toy Plummer sphere at four relative speeds.
   - Dwarf M/L ratios have not been computed from a covariant model.
   - The 42-dwarf comparison is algebraic.
5. **No ghost actions.**
   - ITT (Information Tension Theory) is the program's name. The code has no variational action L_IT, so never write δ(√−g L_IT)/δg as if it exists.
   - AeST, AQUAL, μ_std and ITT are not synonyms.
   - Do not invent fields (no Σ field), action subtractions, or third models attached to a bound.
6. **Tiers and physical-proof rule (R14).**
   - Every proof and claimed result must be mapped to physical ontology: identify what each material variable/object represents, its operational meaning, dimensions/units, regime, assumptions and boundary/initial conditions, governing physical laws, and the observable consequence or falsifier.
   - A Lean theorem, algebraic identity, symbolic calculation, or abstract existence result is mathematical support only; it does not by itself prove a physical claim.
   - [P] for a physical claim requires the physical bridge and derivation, not merely a named Lean module. Record the Lean module/theorem, with no `sorry` and only standard axioms, when formalization is relevant.
   - If the physical bridge is incomplete, retain the physical conclusion as [O] or [C], as appropriate. Empirical claims additionally require reproducible evidence and retain their proper evidence status.
   - [D] reproducible computation or data test. [A] adopted input. [O] open. [X] closed, with date and reason.
7. **Replace, don't layer.**
   - When a statement changes, rewrite the live text cleanly and move the old text to an archive or the changelog.
   - Never stack "correction to the correction" in a live document.
   - New mentions of a closed branch fail the dead-branch gate (`scripts/dead_branch_scan.py`).

## Brand

**Brand (canonical, R.W. Yett 2026-12-02):** every social post, publication, deck and site uses the RES NOVA kit — `research-os/00-shared/brand/BRAND_CANON.md` (Hood mirror `brand/`). Abyss #0B1110 ground, Aurum #C9AD6B signal only, Orbit #58717E, Lunar #E6E5DC, Patina #9CA5A0; Playfair Display / DM Sans / DM Mono, never more than two families per view. It replaces the codex and G.O.D. dark-void looks for new work.
