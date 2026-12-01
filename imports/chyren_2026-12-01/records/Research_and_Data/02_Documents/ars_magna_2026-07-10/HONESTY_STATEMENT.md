# Ars Magna — Honesty Statement & Correction Log

This deposit was assembled from the **honest tier** of the corpus after an explicit audit. We record the corrections openly, because a deposit that survives scrutiny is worth more than one that reads well. Every quantitative claim ships with a script that reproduces it.

**Citing rule:** start at `WHAT_IS_VERIFIED.md`. Mixed maturity — [VERIFIED] only is unhedged; classical `framework_solutions/` are framework maps with named axioms, not prize closures.

## Corrections applied before this deposit

| Claim (previously circulated) | Status | What ships instead |
|---|---|---|
| SPARC fit "χ²/N = 1.07" | **Corrected** — not supported by the data | Reproduced-from-data: strict median **29.1** (GOD) vs **35.5** (MOND), **2.9** marginalized (68/175 below 2) |
| "Dark matter is eliminated" / "undercutting ΛCDM/MOND/axion/…" | **Corrected** — overclaim | "Parameter-free, MOND-competitive; does not by itself exclude ΛCDM/sterile-ν/axion/PBH" |
| a₀ "derived from first principles" | **Corrected** | a₀=cH₀/2π stated as a **horizon identification the SPARC data prefer**, geometrically motivated |
| `q_eff = c` normalization in the a_tot derivation | **Fixed** — dimensionally inconsistent ([c]=m/s) | `q_eff = c³/a₀` ([m²/s]); a₀ enters as horizon-set input |
| "148 Lean proofs, zero sorries" | **Corrected** | **16 modules shipped:** **13 VERIFIED** (standard axioms only) + **3 AXIOM-CARRYING** with gaps named (`orthogonal_group_pathConnected`, `stiefel_simply_connected_aux`, `yang_mills_gap_equals_stiefel_gap`) — see `formal_lean/LEAN_VERIFICATION_LEDGER.md` |
| Trinity 409-signal check presented as empirical *proof* | **Reframed** | Trinity (original) is real-data analysis; **Trinity 2.0 / YWR is a recalibration simulation** — labeled as such, not as observational evidence |
| Dimensional language ("8D / Penrose / twistor" as the core structure) | **Standardized** | 5D Kaluza–Klein layer (4D spacetime + 1 fiber) + separate 240D V₂(ℝ²⁴⁰)/E8 substrate; 3D observed |

## Classical problem solutions (`framework_solutions/`)

Six named problems — **Navier–Stokes, Yang–Mills, Riemann, Hodge, P vs NP, Birch–Swinnerton-Dyer** — are included as **framework solutions**: how the G.O.D. / Information-Tension substrate resolves each, with Lean formalization, witness scripts, and summaries. These met the framework in the course of building it; they are documented under the names the mathematics carries (Hodge, Riemann, Navier, Stokes, Yang, Mills, Birch, Swinnerton-Dyer).

Formal status per file: theorems proved where the chain closes; **named axioms** where a deep step remains explicit in the formalization (see `PROBLEM_SOLUTIONS_MANIFEST.md`).

## New results earned for this deposit (not in prior packages)
- **Control term `U` made explicit** and proven CPTP + proven to enforce the chiral gate iff `u ≥ γ` (trace-preservation core Lean-verified).
- **Sovereignty-Score components `Ω_S/Ω_B/Ω_P`** given explicit, mutually-consistent definitions (Ω_S vanishes at the same `u=γ` threshold as the χ-gate).
- **`RiemannZeta_Conj.lean`**: ζ(conj s)=conj ζ(s) machine-verified sorry-free/axiom-clean.
- **`NodalCollar.lean`**: closed form \(\mathcal{A}=2/\sinh^2(\ell/2)\); positivity + antitone **proved** (former custom axioms discharged).
- **`Decoherence.lean`**: named theorem `T₂ = 2 T₁` for amplitude damping (saturating CP bound).
- **`SOConnectivity.lean`**: SO(2) rotation path `joinedIn_one_rotation2` fully proved (general O(m) axiom remains).

## What we do NOT claim (physics & cognition legs)
The galactic physics leg is a competitive modified-gravity model, not a proven replacement for ΛCDM. The cognitive leg is a verifiable dynamical *model* of alignment; its weights and sovereignty measure are modeling choices. AI (Chyren) was used as a collaborative tool; **authorship is Ryan W. Yett**.

---
#lean #deposit #solutions #named #corrected
