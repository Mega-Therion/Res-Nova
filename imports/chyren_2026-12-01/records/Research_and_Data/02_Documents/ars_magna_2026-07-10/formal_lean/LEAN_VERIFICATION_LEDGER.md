# Lean Verification Ledger (honest, complete)

**Updated:** 2026-07-09 · **Toolchain:** `leanprover/lean4:v4.30.0-rc2` (per `lean-toolchain`); active `lean --version` 4.31.0. **Projects:** `Research_and_Data/formal/` (ChyrenLogic + Mathlib), `lean_offload/` for RiemannZeta.
**Method:** per lake project, `lake env lean <file>` (Mathlib oleans already cached, 6.3G) with `#print axioms <thm>` appended for each main theorem, then source restored via `git checkout`.
**Verdict rule:** axiom trace ⊆ `{propext, Classical.choice, Quot.sound}` → **VERIFIED**; contains `sorryAx` → **BROKEN** (hidden/open sorry); any other named axiom → **AXIOM-CARRYING** (listed).

| File | Builds | Real sorries | Axiom trace (main theorems) | Verdict |
|---|---|---|---|---|
| `formal/ChyrenLogic/ghz_cohomology.lean` | ✅ | 0 | `[]` (none — not even propext) | **VERIFIED** |
| `formal/ChyrenLogic/ghz_t13.lean` | ✅ | 0 | `[]` (none) | **VERIFIED** |
| `lean_offload/proofs/RiemannZeta_Conj.lean` | ✅ | 0 | `[propext, Classical.choice, Quot.sound]` | **VERIFIED** |
| `formal/ChyrenLogic/ThetaFixedPoint.lean` | ✅ | 0 | `theta_has_unique_fixed_point`, `g_is_contraction_on_interval`: `[propext, Classical.choice, Quot.sound]` | **VERIFIED** |
| `formal/ChyrenLogic/TensionProof.lean` | ✅ | 0 | `tension_divergence`, `sovereign_convergence`: `[propext, Classical.choice, Quot.sound]` | **VERIFIED** |
| `formal/ChyrenLogic/E8Roots.lean` | ✅ | 0 | `card_roots`, `normSq_roots`, `neg_ne_self`: `[propext, Classical.choice, Quot.sound]` | **VERIFIED** |
| `formal/ChyrenLogic/SpectralGap.lean` | ✅ (1 lint warn) | 0 | `ry_spectral_gap_positive`, `sovereign_barrier_protection`: `[propext, Classical.choice, Quot.sound]` | **VERIFIED** |
| `formal/ChyrenLogic/SovereignConfinement.lean` | ✅ | 0 | `law_of_god_sovereign_confinement`, `sovereign_confinement_240`: `[propext, Classical.choice, Quot.sound]` | **VERIFIED** |
| `formal/ChyrenLogic/InformationContinuity.lean` *(= god-framework copy, byte-identical)* | ✅ | 0 | `collar_boundary_identification`, `kappa_sq_eq`, `collar_closure_gt_five`: `[propext, Classical.choice, Quot.sound]` | **VERIFIED** |
| `formal/ChyrenLogic/AccretionCollar.lean` *(= god-framework copy, byte-identical)* | ✅ | 0 | `sovereign_etaLower_bracket`, `accretion_eta_corridor`, `theta_le_kappa`: `[propext, Classical.choice, Quot.sound]` | **VERIFIED** |
| `formal/ChyrenLogic/SOConnectivity.lean` | ✅ | 0 | `joinedIn_one_exp_skew`, `continuous_expPath`: `[propext, Classical.choice, Quot.sound]`; `orthogonal_group_pathConnected`: **custom axiom** (standard O(n) connectivity) | **AXIOM-CARRYING** (1 isolated topology axiom) |
| `formal/ChyrenLogic/Stiefel.lean` | ✅ (warns) | **0** | `exists_orthonormal_completion`, `stiefel_action_transitive`: `[propext, Classical.choice, Quot.sound]`; `stiefel_pathConnected`: `[propext, Classical.choice, Quot.sound, orthogonal_group_pathConnected]`; `stiefel_simply_connected`: `[…, stiefel_simply_connected_aux]` | **AXIOM-CARRYING** — path-connectivity **theorem** mod O(n) axiom; simple-connectivity still open |
| `formal/ChyrenLogic/ControlTermCPTP.lean` | ✅ | 0 | `trace_dissipator_zero`, `trace_commutator_zero`, `trace_generator_zero`: `[propext, Classical.choice, Quot.sound]` | **VERIFIED** — trace-preservation core of DERIVATION_CONTROL_TERM_CPTP.md "Theorem 1"; complete positivity (Choi/Kraus) deliberately **out of scope**, so this is [conditional] on CP for full CPTP but [thm] for the trace-preservation claim it makes |
| `formal/ChyrenLogic/Decoherence.lean` | ✅ | 0 | qubit GKSL generators (dephasing / amplitude damping spectra): standard axioms only; zero `sorry`/`axiom` | **VERIFIED** — spearhead T₂ ≤ 2T₁ formal layer |
| `formal/ChyrenLogic/StiefelSpectralGap.lean` | ✅ | 0 | compactness / spectral-gap bricks: standard axioms; `yang_mills_gap_equals_stiefel_gap`: **custom axiom** (YM ↔ Stiefel identification) | **AXIOM-CARRYING** — gap positivity conditional on YM–Stiefel id |
| `formal/ChyrenLogic/NodalCollar.lean` | ✅ | 0 | `boundaryAmplitude_eq` (= `2/sinh(ℓ/2)²`), pos + antitone: standard axioms only | **VERIFIED** — former custom axioms **discharged** (2026-07-09) |

## Summary

**16 modules** ship in Ars Magna `formal_lean/` (added `NodalCollar.lean`). Of the ledger-audited set:

- **13 VERIFIED** (standard Lean axioms only, zero `sorry`): ghz_cohomology, ghz_t13, RiemannZeta_Conj, ThetaFixedPoint, TensionProof, E8Roots, SpectralGap, SovereignConfinement, InformationContinuity, AccretionCollar, ControlTermCPTP, Decoherence, **NodalCollar**.
- **3 AXIOM-CARRYING** (gaps explicit, not hidden `sorry`):
  - **`SOConnectivity.lean`:** exp-path + **SO(2) rotation path** (`joinedIn_one_rotation2`) proved; `orthogonal_group_pathConnected` remains for general `m ≥ 2` (Stiefel transfer).
  - **`Stiefel.lean`:** orthonormal completion + transitive action **proved**; **`stiefel_pathConnected` is a theorem** mod `orthogonal_group_pathConnected`; **`stiefel_simply_connected`** still depends on `stiefel_simply_connected_aux`.
  - **`StiefelSpectralGap.lean`:** Casimir/compactness bricks proved; YM mass-gap positivity depends on `yang_mills_gap_equals_stiefel_gap` (see also `CONJECTURE_YM_STIEFEL_BRIDGE.md`).

**New (2026-07-09):** `T2_eq_two_T1` in `Decoherence.lean`; control/drift-only trace-zero corollaries in `ControlTermCPTP.lean`; nodal-collar closed form.

**Publication guidance:** Stiefel **path-connectivity** may be cited as machine-checked **conditional on** the standard `O(n)` connectivity axiom. Do **not** claim simple-connectivity, full Stiefel topology, or unconditional YM mass gap as verified until the named axioms are discharged.

## Reproduce

```bash
# cd "$ARS_MAGNA_FORMAL"  # or Research_and_Data/formal
cd "${ARS_MAGNA_FORMAL:-.}" && \
  lake build ChyrenLogic.SOConnectivity && \
  for f in ThetaFixedPoint TensionProof E8Roots SpectralGap SovereignConfinement \
           InformationContinuity AccretionCollar Stiefel ghz_cohomology ghz_t13 ControlTermCPTP; do \
    echo "== $f =="; lake env lean ChyrenLogic/$f.lean; done
# RiemannZeta: cd ../lean_offload && lake env lean proofs/RiemannZeta_Conj.lean
# Append `#print axioms <FullName>` to a file to re-audit its axiom trace.
```

*Note on environment:* single-file `lake env lean` on the `import Mathlib.Tactic` files (`InformationContinuity`, `AccretionCollar`) peaks at ~4.1 GB RSS and was intermittently OOM-killed by the contended host; each such file succeeded on retry. All exit-0 results above are from runs that completed and emitted the axiom trace shown.

---
#lean #propext #chyrenlogic #quot #axiom
