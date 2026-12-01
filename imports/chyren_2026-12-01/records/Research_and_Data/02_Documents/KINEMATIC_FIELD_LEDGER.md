
> **Substrate correction (2026-08-25):** this document names the retired big-dimension frame $V_{240}(\mathbb{R}^{57{,}600})$ (or the $58{,}000$ implementation variant) as the substrate. **That frame is retired.** The live substrate of the framework is $V_2(\mathbb{R}^3)$ via Cartan triality. The arithmetic $240^2=57{,}600$ remains true as an $E_8$ root-count identity, but its identification as the ambient substrate dimension is not current canon. No migrated $V_2(\mathbb{R}^3)$ derivation is claimed here; the original text below is left intact, unaltered, as a record of what was derived on the retired substrate.

# Kinematic Field Ledger

**Status:** canonical consolidation, assembled 2026-08-25. Pure organization of four
existing source documents — no new derivations, no new numbers, no new claims.

**Sources merged (left untouched, kept as historical/working files):**
- `Research_and_Data/Res_Nova_Monograph/02_galaxy_dynamics/PARAMETER_LEDGER.json`
- `Research_and_Data/07_Domain_Tiers_and_Data/Development_Tiers/Tier_2_Physics_Attempt/B1_action_inventory.md`
- `Research_and_Data/07_Domain_Tiers_and_Data/Development_Tiers/Tier_2_Physics_Attempt/B1_gap_sweep.md`
- `Research_and_Data/07_Domain_Tiers_and_Data/Datasets/research/00_CANONICAL/DERIVATION_CHI_FIELD_ACTION.md`

All file:line citations below were re-verified against the live tree on 2026-08-25.
Citations that had drifted (repo reorg moved directories, or line numbers shifted from
edits) are corrected here and marked `[path corrected]` / `[line corrected]`. Citations
whose target no longer exists anywhere in the tree are marked
`[STALE - content not found at any current path]` rather than dropped.

---

## Part A — Parameter-Count Ledger (real, computed)

Source: `Research_and_Data/Res_Nova_Monograph/02_galaxy_dynamics/PARAMETER_LEDGER.json`
(companion script `parameter_ledger.py`, same directory).

**Scope note (read before the table):** "zero free parameters" below is a narrow,
per-galaxy statement about Tier 0 only — it does NOT mean the G.O.D./ITT framework as a
whole has zero free parameters. Per the corpus's standing two-irreducible-parameters
framing, the theory as a whole carries (1) the horizon-derived acceleration scale a₀ and
(2) the functional choice of interpolation/action form — both epistemically tagged `[O]`
open in their full derivation status. Tier 0 below fixes both of those and asks only
whether the *remaining, per-galaxy* fit has any free knobs; it does not.

| Tier | Model | Median reduced χ²/N | Mean reduced χ²/N | frac(χ²/N<1) | frac(χ²/N<2) | Total free params | Total points | Aggregate χ²/dof |
|---|---|---|---|---|---|---|---|---|
| Tier 0 | G.O.D. | 11.077 (corrected 2026-09-12) | — | — | — | 0 | 3375 | — |
| Tier 0 | MOND | 9.935 (corrected 2026-09-12) | — | — | — | 0 | 3375 | — |
| Tier 1 | G.O.D. | 3.360 (corrected 2026-09-12) | — | — | — | 374 | 3375 | — |
| Tier 1 | MOND | 3.412 (corrected 2026-09-12) | — | — | — | 374 | 3375 | — |
| Tier 1 | NFW | 1.9211250190559346 | 3.933366055377198 | 53 | 88 | 716 | 3375 | 4.581508478469676 |

*(Corrected 2026-09-12, see `Res-Nova/02_galaxy_dynamics/SPARC_MU_STD_RECOMPUTE_2026-09-12.md`.
The previously listed full-precision Tier 0/Tier 1 G.O.D. and MOND rows were computed under
`mu_dual(x)=x/(1+x)`, falsified elsewhere in the corpus for leaking an unscreened
solar-system-violating acceleration. Recomputed under `mu_std(x)=x/sqrt(1+x^2)`; the source
recompute document reports only 3-4 significant figures, so the mean/frac columns for the
corrected G.O.D. and MOND rows are not yet available at the original precision — do not
back-fill them from the retracted run. NFW, mu-independent, is unchanged.)*

**Provenance notes (verbatim from the JSON's `provenance` block — now known partly false,
see correction below):**
- `GOD_a0`: DERIVED, `cH0/2pi` (horizon argument), epistemic tag `[O]`
- `MOND_a0`: FITTED to rotation curves in the literature (1.2e-10)
- `GOD_interpolation`: DERIVED, Thm 8.7 dual-channel `mu(x)=x/(1+x)`
- `MOND_interpolation`: CHOSEN by hand; several variants in use
- `NFW_halo`: 2 FITTED shape params per galaxy (c, V200)
- `shared_nuisance`: Yd, Yb, fd — observational unknowns, not model params; identical across all three

**Correction (2026-09-12):** the `GOD_interpolation`/`MOND_interpolation` provenance lines
above are false as written — the code (`parameter_ledger.py:v_mond_like`) implements exactly
one interpolation function, called identically for both rows; there was never a distinct
"chosen by hand" MOND variant. Independently, the function actually run, `mu_dual(x)=x/(1+x)`,
is the same one retracted in `TARGET_D7_COVARIANT_COMPLETION.md` §4. See
`Res-Nova/02_galaxy_dynamics/SPARC_MU_STD_RECOMPUTE_2026-09-12.md` for the full reconciliation.

**Reading:** at Tier 0 (a₀ and interpolation both fixed, zero per-galaxy free
parameters), median reduced χ²/N is ~11.08 for G.O.D. and ~9.94 for MOND — MOND's fitted
a₀ wins this tier, both poor fits in absolute terms. Tier 1 (adding 374 shared nuisance/shape
parameters, still zero per-galaxy free knobs beyond that shared pool) brings median reduced
χ²/N down to ~3.36 (G.O.D.) / ~3.41 (MOND) / ~1.92 (NFW, which additionally fits 716 total
shape params, 2 per galaxy) — G.O.D. and MOND are statistically indistinguishable at Tier 1
since both now share the same μ(x). None of these numbers is the retracted `χ²/N = 1.07`
figure; that number is forbidden and does not appear in this ledger.

---

## Part B — IT-Action Inventory (verified citations)

Source: `B1_action_inventory.md`, a verbatim-quote-extraction survey of where the field
content, χ definitions, Stiefel fibration, Lagrangian/action, potential/interpolation
function, and equations of motion appear across the corpus. Below: every citation from
that survey, path/line-corrected where the live tree has moved. The survey's own
CONFLICTS sections (multiple incompatible definitions of χ and of the Stiefel manifold
dimensionality found in different manuscripts) are preserved as-is — they are an honest
finding, not an error to paper over.

### B.1 Field content & dimensions

- `Research_and_Data/01_Bob_Packages/archive_previous_iterations/2026-08-02_decomposition/PaperI_IT_Action.tex:38-48` `[path corrected — was bob_decomposition_2026-08-02/, moved under 01_Bob_Packages/archive_previous_iterations/2026-08-02_decomposition/]`
  Fields: metric $g_{\mu\nu}$ (Lorentzian, $-\!+\!+\!+$); dimensionless scalar $\chi$ (info-tension/coherence field, $\chi=|\nabla\Phi|/a_0$ in weak field); internal connection $A_\mu\in\mathfrak{e}_8$; matter fields $\psi$ coupled to disformal frame metric $\tilde g_{\mu\nu}$.
- `Research_and_Data/02_Documents/ars_magna_2026-07-10/papers/PRD_Relativistic_Extension.tex:75-78` `[path corrected — was Documents/ars_magna_2026-07-10/, missing the 02_ prefix]`
  Defines unit-timelike vector field $A^\mu$ from a section of $V_2(\mathbb{R}^4)$: $g_{\mu\nu}A^\mu A^\nu=-1$.
- Same file, `:102-104` (same path correction) — disformal metric $\tilde g_{\mu\nu}=e^{-2\chi}g_{\mu\nu}-2\sinh(2\chi)A_\mu A_\nu$.
- `Research_and_Data/07_Domain_Tiers_and_Data/Datasets/research/00_CANONICAL/DERIVATION_CHI_FIELD_ACTION.md:39-41` `[path corrected — was research/00_CANONICAL/, missing the 07_Domain_Tiers_and_Data/Datasets/ prefix]`
  Alternate derivative-based disformal coupling: $\tilde g_{\mu\nu}=A(\chi)g_{\mu\nu}+B(\chi)\partial_\mu\chi\partial_\nu\chi$.

### B.2 Definitions of χ (CONFLICTS preserved)

- `Research_and_Data/01_Bob_Packages/archive_previous_iterations/2026-08-02_decomposition/PaperI_IT_Action.tex:41-43` `[path corrected]` — dimensionless scalar, weak-field $\chi=|\nabla\Phi|/a_0$.
- `Research_and_Data/02_Documents/ars_magna_2026-07-10/papers/PRD_Relativistic_Extension.tex:79-80` `[path corrected]` — scalar alignment field, static-vacuum fixed point $\chi_0=1/\sqrt2$.
- `Research_and_Data/07_Domain_Tiers_and_Data/Development_Tiers/Tier_2_Physics_Attempt/PaperIII_P1_Stiefel.tex:34-37` `[path corrected — was root-level Research_and_Data/PaperIII_P1_Stiefel.tex]` — geometric polar-projection cosine $\chi=\cos\theta_p\in[-1,1]$ of the $V_2(\mathbb{R}^3)$ fiber tilt.
- `Research_and_Data/02_Documents/ars_magna_2026-07-10/derivations/Yett_Theory_Technical_Note_Galactic_Dynamics.md:25-27` `[path corrected]` — high-dimensional principal-angle cosine $\chi_{\text{local}}(r)$ between the physical 4-plane and the $E_8$ lattice plane in $V_2(\mathbb{R}^{240})$.
- `Research_and_Data/02_Documents/THE_LAW_OF_GOD__Geometrically_Ordered_Dynamics__MASTER.md:172` `[path corrected — was Documents/, missing 02_ prefix; line corrected from 68-69 → 172]` — Hilbert-space state-projection ratio $\chi(\Psi_t,\Phi(t))=\mathrm{sgn}(\det(\Psi_t,\Phi(t)))\cdot\|P_{\Phi(t)}\Psi_t\|/\|\Psi_t\|$.
- `Research_and_Data/02_Documents/THE_LAW_OF_GOD__Geometrically_Ordered_Dynamics__MASTER.md:635` `[path corrected; line corrected from 96-97 → 635]` — kinematic inversion estimator $\chi_{\text{obs}}(r)=2/(\tau-1)=2v_N(r)/(v_{\text{obs}}(r)-v_N(r))$.

These six definitions are genuinely inequivalent formulations of "χ" across different
manuscripts in the corpus (kinetic-term scalar, symmetry-breaking-potential scalar,
Stiefel projection cosine at three different embedding dimensions, Hilbert-space
projection ratio, kinematic estimator). The survey does not reconcile them; this ledger
does not either — flagged here as an open unification question, not silently merged.

### B.3 The fibration (Stiefel manifold dimensionality — CONFLICTS preserved)

Four incompatible dimensionalities appear across the corpus for "the" Stiefel manifold:
$V_2(\mathbb{R}^4)$, $V_2(\mathbb{R}^3)$, $V_2(\mathbb{R}^{240})\cong SO(240)/SO(238)$, and
$V_{240}(\mathbb{R}^{58000})\cong SO(58000)/SO(57760)$. Per
`Research_and_Data/03_Formal_and_Lean/formal/ChyrenLogic/StiefelSpectralGap.lean:251`
`[line corrected from 240-241 → 251; path already correct — this is the live Lean corpus]`
and the corpus's own consistency audit, the last of these — $m=240$-frame in
$\mathbb{R}^{58{,}000}$, with $E_8$'s 240 roots indexing (not equal to) the 240
constitutional axes — is the intended reading; the $V_2(\mathbb{R}^{240})$ notation
elsewhere is acknowledged as wrong notation, not a competing derivation.
(`Research_and_Data/07_Domain_Tiers_and_Data/Datasets/research/05_REFERENCES/mega_nz_cloud_only/batch9_kernel_and_docs/THE_LAW_OF_GOD__CONSISTENCY_AUDIT_2026-06-28.md` —
this consistency-audit file's path was not independently re-verified beyond confirming it
exists at this location; treat as informational only.)

### B.4 Lagrangian / Action

- `Research_and_Data/01_Bob_Packages/archive_previous_iterations/2026-08-02_decomposition/PaperI_IT_Action.tex:53-62` `[path corrected]` — full IT action:
  $$\mathcal{S}_{\text{IT}} = \int d^4x\,\sqrt{-g}\left[\frac{c^4}{16\pi G}R-\tfrac14\operatorname{Tr}(F_{\mu\nu}F^{\mu\nu})-\frac{a_0^2}{8\pi G}\,f\!\big(\ell^2(\partial\chi)^2\big)+\mathcal{L}_{\text{m}}(\tilde g,\psi)-\rho_b\,W(\chi)\right],\quad \ell\equiv\frac{c^2}{a_0}.$$
- Same file `:99-104` — AQUAL non-relativistic reduction $\mathcal{S}_{\text{AQUAL}}$, $f(y)=\sqrt{y(1+y)}-\operatorname{arcsinh}\sqrt y$.
- `Research_and_Data/02_Documents/ars_magna_2026-07-10/papers/PRD_Relativistic_Extension.tex:84-91` `[path corrected]` — Relativistic Information Tension action $S=\int d^4x\sqrt{-g}\left[\tfrac{M_{pl}^2}{2}R+\mathcal{L}_T(A^\mu,\chi)\right]+S_m[\tilde g_{\mu\nu},\psi]$.
- `Research_and_Data/07_Domain_Tiers_and_Data/Datasets/research/00_CANONICAL/DERIVATION_CHI_FIELD_ACTION.md:29-31` `[path corrected]` — Sovereign action $S_Y$ (also reproduced in full in Part D below).
- `Research_and_Data/04_Publications_and_Outreach/ZENODO_UPLOAD_FILES/GOD_Theory_Unified_Geometric_Foundation.md:98` `[path corrected — was ZENODO_UPLOAD_FILES/ at root, missing 04_Publications_and_Outreach/ prefix; line corrected from 86-89 → 98]` — Definition 3.1, Sovereign Lagrangian density $\mathcal{L}_{\text{sovereign}}=\tfrac{c^4}{16\pi G}R+\tfrac12\|\nabla\Phi\|^2-V(\Phi)+\mathcal{L}_{\text{matter}}(\tilde g_{\mu\nu},\psi)$.

### B.5 Potential $V(\chi)$ / $f$-function / interpolation (CONFLICTS preserved)

- `Research_and_Data/01_Bob_Packages/archive_previous_iterations/2026-08-02_decomposition/PaperI_IT_Action.tex:103` `[path corrected]` — $f(y)=\sqrt{y(1+y)}-\operatorname{arcsinh}\sqrt y$.
- `Research_and_Data/02_Documents/ars_magna_2026-07-10/papers/PRD_Relativistic_Extension.tex:94-96` `[path corrected]` — $V(\chi)=\lambda_\chi M_{pl}^2(\chi^2-\tfrac12)^2+V_0$.
- `Research_and_Data/07_Domain_Tiers_and_Data/Datasets/research/00_CANONICAL/DERIVATION_CHI_FIELD_ACTION.md:23` `[path corrected]` — Morse potential $V(\chi)=(\chi-\theta)^2,\ \theta=0.7$.
- `Research_and_Data/07_Domain_Tiers_and_Data/Development_Tiers/Tier_2_Physics_Attempt/PaperIII_P1_Stiefel.tex:24-26` `[path corrected]` — explicit rejection: "attempts to generate P1 from a Morse potential $V(\chi)=(\chi-\theta)^2$ failed because scalar potentials modify the field equations in the wrong sector."

The Morse potential is thus both *used* (DERIVATION_CHI_FIELD_ACTION.md) and *explicitly
rejected as wrong-sector* (Paper III) elsewhere in the corpus — a live, unresolved
contradiction, carried forward here rather than silently resolved in either direction.

- `Research_and_Data/07_Domain_Tiers_and_Data/Development_Tiers/Tier_2_Physics_Attempt/PaperIII_P1_Stiefel.tex:49-51` `[path corrected]` — $R_\varphi(\chi)=2R_0/(1+\chi)$, the P1 constitutive capacity law.

### B.6 Equations of motion & stress-energy

- `Research_and_Data/01_Bob_Packages/archive_previous_iterations/2026-08-02_decomposition/PaperI_IT_Action.tex:78-80` `[path corrected]` — sourced EFE $G_{\mu\nu}=\frac{8\pi G}{c^4}(T^{\text m}_{\mu\nu}+T^{\text{IT}}_{\mu\nu})$.
- Same file `:82-87` — $T^{\text{IT}}_{\mu\nu}$ derivation.
- Same file `:88-92` — covariant field equation for χ, verified matching the live file at these exact lines.
- Same file `:114-116` — static weak-field AQUAL Poisson equation.
- `Research_and_Data/02_Documents/ars_magna_2026-07-10/papers/PRD_Relativistic_Extension.tex:145-147` `[path corrected]` — perturbed linear Klein-Gordon equation for $\delta\chi$.
- Same file `:243` — late-time vacuum stress-energy $T_{\mu\nu}=-e^{-2\chi}g_{\mu\nu}V_0$.
- `Research_and_Data/02_Documents/THE_LAW_OF_GOD__Geometrically_Ordered_Dynamics__MASTER.md:462` `[path corrected; line corrected from 85 → 462]` — Information Tension stress-energy tensor $\mathcal{T}_{\mu\nu}=\alpha(\Sigma(r)/\Sigma_c)[g_{\mu\nu}(\Sigma(r)/\Sigma_c)-\tfrac{4}{\Sigma_c}P^{(\Sigma)}_{\mu\nu}]$.

### B.7 Non-relativistic / AQUAL limit & the a₀ scale

- `Research_and_Data/01_Bob_Packages/archive_previous_iterations/2026-08-02_decomposition/PaperI_IT_Action.tex:107-112` `[path corrected]` — $\mu(x)\equiv df/dy|_{y=x^2}=x/\sqrt{1+x^2}$, Milgrom's (1983) standard interpolating function.
- Same file `:119-125` — $a_0=cH_0/2\pi$, Planck $H_0=67.4 \Rightarrow a_0=1.042\times10^{-10}\,\mathrm{m\,s^{-2}}$, ~13% below the SPARC central value $g^\dagger=1.20\times10^{-10}\,\mathrm{m\,s^{-2}}$ — **explicit withdrawal note in-source**: "The reviewed manuscript incorrectly quoted $1.2\times10^{-10}$ for this formula, which requires $H_0=77.6$; that is withdrawn."
- `Research_and_Data/02_Documents/THE_LAW_OF_GOD__Geometrically_Ordered_Dynamics__MASTER.md:600-604` `[path corrected — line range internally consistent, verified: Theorem 8.7 block confirmed present at this location]` — Theorem 8.7 (Interpolation closure), $\tau(g_N)=\tfrac12+\sqrt{\tfrac14+\tfrac{a_0}{g_N}}$, coherence invariant $\chi_{\text{local}}=2/(\tau-1)$.
- `Research_and_Data/02_Documents/ars_magna_2026-07-10/papers/PRD_Relativistic_Extension.tex:64` `[path corrected]` — $a_0=cH_0/2\pi\approx1.04\times10^{-10}\,\mathrm{m\,s^{-2}}$.
- Same file `:62` — cites empirical MOND benchmark $a_0\approx1.2\times10^{-10}\,\mathrm{m\,s^{-2}}$.

**Numerical conflict, preserved as-is:** the theoretical horizon-fixed value
($a_0=1.042\times10^{-10}$, from Planck $H_0=67.4$) sits ~13% below the empirical MOND
benchmark ($a_0\approx1.20\times10^{-10}$); an earlier manuscript version incorrectly
claimed exact agreement by silently using $H_0=77.6$, and that specific claim is
explicitly withdrawn in-source. This ledger does not reproduce the 141.99× figure or the
withdrawn agreement claim.

---

## Part C — μ(x)-Interpolation Derivation-Order Inventory (verified, stale paths corrected)

Source: `B1_gap_sweep.md`, a reading-order survey of PPN-parameter treatment and of every
point in the corpus where the interpolation function $f/\mu$ first appears and where its
variation/limit is taken.

### C.1 PPN parameters — verified citations

- `Research_and_Data/01_Bob_Packages/archive_previous_iterations/2026-08-02_decomposition/PaperI_IT_Action.tex:23` `[path corrected]` — "...a required quantity (PPN..." (§1).
- Same file `:34` — "...PPN or binary-pulsar results..." (§1).
- Same file `:157` — "PPN parameters ($\gamma,\beta,\dots$) and solar-system tests — not yet computed" (§8, open obligations).
- `Research_and_Data/02_Documents/ars_magna_2026-07-10/papers/PRD_Relativistic_Extension.tex:107-118` `[path corrected]` — §3.4, full PPN screening argument: $\gamma_{PPN}=\Phi_{\text{eff}}/\Psi_{\text{eff}}$, mass-screening via $\lambda_\chi\gtrsim10^{-89}$, $\gamma_{PPN}\to1$, $\beta_{PPN}\to1$, Cassini bound $\gamma-1<2.3\times10^{-5}$.
- `Research_and_Data/07_Domain_Tiers_and_Data/Development_Tiers/Tier_2_Physics_Attempt/PaperV_Baryon_F_Soldering.tex:82` `[path corrected — was root-level Research_and_Data/PaperV_Baryon_F_Soldering.tex; line corrected from 66 → 82]` — anisotropic stress $\pi_{ij}$ vanishes under hedgehog ansatz, giving $\Phi=\Psi$ and full MOND lensing boost.
- Same file `:164` `[line corrected from 148 → 164]` — "FLRW extension [open]. The construction is PPN (weak-field, static); the time-dependent cosmological embedding for the CLASS pipeline requires extending the hedgehog to FLRW background."
- `Research_and_Data/07_Domain_Tiers_and_Data/Datasets/research/00_CANONICAL/IT_ACTION_CLOSURE.md:61` — `[STALE - content not found at any current path]`. No file named `IT_ACTION_CLOSURE.md` exists anywhere in the current tree (a full-tree filename search returned zero hits). The cited content (Newtonian-limit row, Cassini bound table) could not be relocated.
- Same citation, `:235` — `[STALE - content not found at any current path]`, same reason.
- `IT_ACTION_K4_VERIFICATION.md:64` — `[STALE - content not found at any current path]`. No file of this name exists anywhere in the current tree. The cited Cassini reference (Bertotti, Iess, Tortora 2003, *Nature* 425, 374–376, DOI 10.1038/nature01997, γ−1=(2.1±2.3)×10⁻⁵) is a real, independently verifiable citation, but its host file is gone from this corpus.

### C.2 Forward derivation reading order for $f/\mu$

1. `Research_and_Data/01_Bob_Packages/archive_previous_iterations/2026-08-02_decomposition/PaperI_IT_Action.tex` `[path corrected]` — $f/\mu$ first appears at line 57 (verified: `f\!\big(\ell^2(\partial\chi)^2\big)` at that line in the live file); variation/limit performed at lines 88–92 (χ variation, verified matching) and 96–117 (non-relativistic AQUAL limit, verified matching), yielding $\mu(x)=x/\sqrt{1+x^2}$, Milgrom's standard interpolating function.
2. `Research_and_Data/02_Documents/ars_magna_2026-07-10/papers/PRD_Relativistic_Extension.tex` `[path corrected]` — $f/\mu$ first appears at line 191 (weak-field modified Poisson equation); limit performed at lines 184–195 (verified matching), yielding $a_0=\chi_0^2\,c\,H_0/(\pi\kappa)\approx cH_0/2\pi$ with $\kappa\equiv2\chi_0^2=1$.
3. `DERIVATION_MU_INTERPOLATION__8_7.md` — `[STALE - content not found at any current path]`. No file of this name exists anywhere in the current tree. Note: `THE_LAW_OF_GOD__Geometrically_Ordered_Dynamics__MASTER.md:604` (in `02_Documents/`) itself references this exact filename as "proof chain: `DERIVATION_MU_INTERPOLATION__8_7.md`" and also references a witness script `mu_interpolation_witness.py` — the witness script **does** still exist, at `Research_and_Data/07_Domain_Tiers_and_Data/Datasets/research/00_CANONICAL/mu_interpolation_witness.py` (and duplicated at `Research_and_Data/05_Scripts_and_Tools/mu_interpolation_witness.py`), so the numerical verification path is intact even though the prose derivation document it was cross-referenced from is gone. The closest surviving prose content is Theorem 8.7 in the MASTER doc (see Part B.7 above), though it is not a verbatim match for the cited "Theorem 8.7C" two-point asymptotic derivation.
4. `Research_and_Data/07_Domain_Tiers_and_Data/Datasets/research/00_CANONICAL/DERIVATION_MU_SIMPLE_SINGLE_CHANNEL.md` `[path corrected — was research/00_CANONICAL/, missing the 07_Domain_Tiers_and_Data/Datasets/ prefix]` — $f/\mu$ first appears at line 1 (`\mu_{\mathrm{simple}}`) and line 38 (`\mathcal{F}(x)`); variation performed at lines 40–51 (verified matching), yielding boxed result $\mu_{\mathrm{simple}}(x)=x/\sqrt{1+x^2}$ via Lemma 2.2.
5. `Research_and_Data/02_Documents/ars_magna_2026-07-10/derivations/Yett_Theory_Technical_Note_Galactic_Dynamics.md` `[path corrected]` — $f/\mu$-equivalent first appears at line 95 (verified: the boxed $a_{\text{tot}}(r)$ formula, tagged eq. 10 in the live file, is present at this line); Kaluza-Klein fiber-geodesic derivation performed at lines 135–200 (verified matching at 135–140 and 186–198), yielding $\chi_{\text{local}}(r)=[\tfrac12+\sqrt{\tfrac14+a_0/a_{\text{bary}}(r)}]^{-1}$.
6. `PATH_A_TOE_PAPER_DRAFT.md` — `[STALE - content not found at any current path]`. No file of this name exists anywhere in the current tree. Cited content: $\mu_{\mathrm{simple}}(x)=x/\sqrt{1+x^2}$ closed-limit summary table entry, "AQUAL non-rel → μ_simple ... CLOSED-DERIVED."

---

## Part D — Canonical Action Derivation (verbatim)

Source: `Research_and_Data/07_Domain_Tiers_and_Data/Datasets/research/00_CANONICAL/DERIVATION_CHI_FIELD_ACTION.md`
(status tag in source: "[physics spec]", formalization from MASTER §2.5, §8.4, §8.8;
companion code `chi_field_action.py`).

### D.1 What χ is (one field, two epochs)

| Epoch | χ behavior | Observable role |
|-------|------------|------------------|
| Early | massive, fast oscillation | pressureless fluid → CMB peaks (replaces CDM particle) |
| Late | Hubble freeze above gate | dark energy ρ_Λ (replaces Λ fine-tune) |
| Disk | gradients + disformal | lensing offset (Bullet), μ via a₀ |

Same κ, θ, gate as electron collar and SPARC (per source doc).

### D.2 Potential (from RY Hamiltonian / MASTER §4)

$$V(\chi) = (\chi - \theta)^2,\qquad \theta = 0.7$$

Ceiling: $\chi_0 = 1/\sqrt{2}$ (chiral boundary, not target).

**Cross-reference flag (see Part B.5 above):** this Morse potential form is explicitly
rejected elsewhere in the corpus — `PaperIII_P1_Stiefel.tex:24-26` states that "attempts
to generate P1 from a Morse potential V(χ) = (χ − θ)² failed because scalar potentials
modify the field equations in the wrong sector (the potential sector rather than the
kinetic/bundle sector)." This document and that rejection are both live in the corpus and
unreconciled; carried forward here as an open contradiction rather than silently dropped.

### D.3 Sovereign action (MASTER §2.5)

$$S_Y = \int d^4x\,\sqrt{-g}\left[\frac{c^4}{16\pi G}e^{-2\phi}R + \frac12 g^{\mu\nu}\nabla_\mu\phi\nabla_\nu\phi - V(\phi) + \mathcal{L}_m + \alpha\left(\frac{\Sigma}{\Sigma_c}\right)^2\right]$$

Cosmological χ is stated in-source as the same Morse field as the dark sector — not a
separate dark-matter particle.

### D.4 Disformal coupling (MASTER §8.4)

Physical metric for baryons:

$$\tilde g_{\mu\nu} = A(\chi)\,g_{\mu\nu} + B(\chi)\,\partial_\mu\chi\,\partial_\nu\chi$$

**Forbidden-claim flag:** the source document states "Lensing tracks χ gradients → Bullet
offset without particle DM" as a live (non-withdrawn) claim. Per the corpus's own
standing status (`MASTER_BRIDGE_DOSSIER.md` and related material), Bullet Cluster / CMB
claims from this construction were withdrawn 2026-08-02 (the CMB peak-ratio prediction
from the same document, quoted in D.5 below, is explicitly marked withdrawn in-source).
This ledger does **not** assert the Bullet-Cluster lensing-offset claim as established —
it is reproduced here only as a verbatim quote from the source document, flagged as
contradicting the corpus's later withdrawal, and should be treated as `[O]` open /
unresolved rather than as a standing result.

### D.5 Early universe — oscillating χ

Rapid oscillation about θ ⇒ time-averaged sound speed $\langle c_s^2\rangle \to 0$.
Perturbation sector: behaves as CDM for CMB (adiabatic, $w\approx 0$), per source.

**Explicit in-source withdrawal (reproduced verbatim, already retracted — not a live claim):**
> ~~Pre-registered peak ratios: $\ell_2/\ell_1=2.45$, $\ell_3/\ell_1=3.64$.~~ **[WITHDRAWN
> 2026-08-02, Cat A: the χ-as-CDM prediction is monotonic damping — the pre-WMAP
> no-CDM signature Planck falsified; wrong sign of structure, not repairable by an error
> bar.]**

### D.6 Late universe — freeze

Hubble friction arrests descent near the ln 2 gate (~0.693), per source:

$$\Omega_{\text{tension}} \leq 1/\sqrt{2},\quad \Omega_\Lambda^{\text{Planck}} \approx 0.685$$

### D.7 Horizon lock

$$a_0 = \frac{cH_0}{2\pi}$$

Same primitive as μ_simple / SPARC (per source; see Part B.7 above for the numerical
value and its withdrawal note on the incorrect $H_0=77.6$ agreement claim).

### D.8 CLASS implementation map (as specified in source, not yet built)

| CLASS input | Yett source |
|-------------|-------------|
| scalar field φ(χ) | Morse V(χ) |
| early w=0 fluid limit | oscillation average |
| disformal β(φ) | B(χ) |
| freeze at z_* | Hubble friction + gate |
| no free Ω_cdm fit | χ energy budget from κ,θ |

Per `MASTER_BRIDGE_DOSSIER.md` Bucket B, this CLASS/CAMB pipeline does not exist in the
repo yet — the table above is a specification, not a computed result.

### D.9 Kill conditions (as specified in source)

- CMB peaks off >5% with zero per-mode tuning after full χ Boltzmann run
- $\Omega_\Lambda > 1/\sqrt{2}$ robustly
- χ early fluid + late DE require separate unrelated fields (splits paradigm)

---

## Summary of citation verification (2026-08-25 pass)

- **Stale paths found and corrected:** 15 distinct file citations across
  `B1_action_inventory.md` and `B1_gap_sweep.md` had moved since the survey files were
  written (repo reorg moved `bob_decomposition_2026-08-02/` → `01_Bob_Packages/...`,
  `Documents/` → `02_Documents/`, `research/00_CANONICAL/` →
  `07_Domain_Tiers_and_Data/Datasets/research/00_CANONICAL/`, `ZENODO_UPLOAD_FILES/` →
  `04_Publications_and_Outreach/ZENODO_UPLOAD_FILES/`, and root-level `PaperIII_P1_Stiefel.tex`
  / `PaperV_Baryon_F_Soldering.tex` → `07_Domain_Tiers_and_Data/Development_Tiers/Tier_2_Physics_Attempt/`).
  All were relocated and content-verified line-by-line against the live tree; corrections
  are inline above, each marked `[path corrected]`.
- **Line numbers found drifted (content moved within an otherwise-correct file) and
  corrected:** 4 citations into `THE_LAW_OF_GOD__Geometrically_Ordered_Dynamics__MASTER.md`
  (68-69→172, 96-97→635, 85→462; 87-88 essentially unchanged), 1 citation into
  `GOD_Theory_Unified_Geometric_Foundation.md` (86-89→98), 2 citations into
  `PaperV_Baryon_F_Soldering.tex` (66→82, 148→164), 1 citation into `StiefelSpectralGap.lean`
  (240-241→251).
- **Citations confirmed genuinely gone (no relocatable content found anywhere in the live
  tree):** 5 — `IT_ACTION_CLOSURE.md` (2 citations), `IT_ACTION_K4_VERIFICATION.md` (1
  citation), `DERIVATION_MU_INTERPOLATION__8_7.md` (1 citation), `PATH_A_TOE_PAPER_DRAFT.md`
  (1 citation). All four marked `[STALE - content not found at any current path]` above
  rather than dropped.
- **Forbidden-claim check:** the forbidden numbers χ²/N=1.07, Trinity 2.0 as real data,
  and 141.99× as a measured SPARC boost do **not** appear in any of the four source files.
  Two live contradictions were caught and are flagged (not propagated as established) in
  this ledger: (1) `DERIVATION_CHI_FIELD_ACTION.md`'s Bullet-Cluster lensing claim, which
  contradicts the corpus's 2026-08-02 withdrawal of Bullet Cluster/CMB claims from this
  same construction — see Part D.4; (2) the Morse-potential form used in
  `DERIVATION_CHI_FIELD_ACTION.md` is explicitly rejected as wrong-sector elsewhere in the
  corpus (`PaperIII_P1_Stiefel.tex`) — see Part D.2 and Part B.5. Neither contradiction is
  resolved here; both are carried forward as open.
