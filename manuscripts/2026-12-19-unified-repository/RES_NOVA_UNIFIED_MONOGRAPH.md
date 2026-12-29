# Res Nova: unified monograph of the live repository

**Draft date:** 2026-12-28.
**Source tree:** `/home/mega/Chyren/res-nova`, branch `devin/flagship-unification-20261228`, based at `73107a85f5c1811b4a78a0474023b94e9cd1ce38`; the status updates below are uncommitted working-tree changes.
**Author of the research:** R. W. Yett, ORCID 0009-0001-1303-7190. This draft is a synthesis of files in that tree. It is not a new derivation, not a Lean run, and not a Zenodo deposit.
**Governing rule used here.** `res_nova_manuscript.tex` says that where it and `CURRENT_STATE_READ_THIS_FIRST.md` disagree, the ledger governs. `docs/EPISTEMIC_TIER_LEGEND.md` says that where any local legend disagrees, the legend wins. Both rules are applied below. Conflicts that this draft actually met are listed in the last section rather than smoothed over.

---

## Current unification status

- **Galaxy law (R16):** \(\mu_{\mathrm{std}}\) is superseded as the adopted galaxy law; the adopted-law slot is **VACANT**. No successor is promoted.
- **O15:** `02_galaxy_dynamics/O15_RELAXATION_QUMOND.json` is the capacity-relaxation QUMOND receipt at canonical \(a_0\); it records the tested relaxation kernels without filling the adopted-law slot.
- **Gate 3:** the original \(1.2\times10^{-10}\,\mathrm{m\,s^{-2}}\) receipt remains paired with the canonical \(1.1607\times10^{-10}\,\mathrm{m\,s^{-2}}\) follow-up. The latter records \(x_{\rm Sat}=561380.3525157076\), an \(n=1\) ephemeris failure factor \(178.132347439434\times\), and an \(n=2\) pass margin \(6.302958003818\times10^3\).
- **A6 dressing:** `05_lean_formalization/DressedKernelExt.lean` (PRs #570, #573, and the 2026-12-28 extension) machine-checks the A6 dressing-target identities, \(O(\varepsilon_*^4)\) bounds, Born–Infeld / \(\mu_{\mathrm{std}}\) sign-obstruction No-Go theorems, the general convex-dressing No-Go (every \(c_4 \le 0\) dressing of the form \(1 - \varepsilon^2/2 - c_4\varepsilon^4\) overshoots the target), and the exact rational concave-dressing closure \(D(\varepsilon) = 1 - \varepsilon^2/(2(1-\alpha\varepsilon^2))\) at \(\alpha_{\rm req} \in (0.89, 0.90)\) \([P]\); deriving \(A_{\mathrm{req}}\), \(\varepsilon_*\), or \(\alpha\) from an action remains \([O]\). The corridor-facing synthesis is recorded in `02_galaxy_dynamics/O11_O15_CONCAVE_DRESSING_CORRIDOR_BRIDGE_2026-12-28.md`.

---

## 1. Epistemic tiers

Tags mark claims, not documents. A Lean certificate and a physical conclusion are different axes (ruling R14, 2026-12-12).

| Tag | Meaning | What has to be named |
| --- | --- | --- |
| `[P]` | The encoded mathematical statement is machine-checked in Lean, with no `sorry`, on approved axioms. | The module and the theorem. A physical use also needs a complete R14 row. `[P]` alone proves no physical conclusion. |
| `[D]` | Derived in this corpus by an explicit argument a reader can check. Not machine-checked. | The derivation. |
| `[C]` | Taken from the published literature. | The DOI or arXiv id. |
| `[A]` | Assumed, not derived. | Why it is assumed. |
| `[O]` | No result either way. | What is missing. |
| `[X]` | Falsified, retracted, or superseded. | The date and the reason. |

The same legend also defines `[E]` (a measurement or a comparison against a named dataset), `[conj]`, `[D*]` (derived given one named empirical input not yet confirmed at source), `[P/O]` (a pointer that must be decomposed), and `[arith]` (a Lean module that quantifies over `ℝ`; the kernel certifies the encoded arithmetic only). The manuscript’s epistemic section folds empirical results into `[D]` and does not print `[E]`. This draft follows the legend: a SPARC extraction is `[E]` when the file is a measurement, and `[D]` when the file is a derivation or a computed comparison. Older IO–OI tags (`[thm]`, `[emp]`, `[cond]`, `[cited]`, `[note]`) are retained only inside `IO_OI_ACADEMIC.tex` and its derivatives.

---

## 2. Live baseline

### 2.1 The galaxy-law status and the two irreducible inputs

The former live galactic interpolant,

\[
\mu_{\mathrm{std}}(x)=\frac{x}{\sqrt{1+x^2}},\qquad x=\frac{|\nabla\Phi|}{a_0}.
\]

is superseded as the adopted galaxy law under R16; the adopted-law slot is vacant, and no successor is promoted. The O15 capacity-relaxation QUMOND comparison is recorded in `02_galaxy_dynamics/O15_RELAXATION_QUMOND.json`. The action does not force \(\mu_{\mathrm{std}}\): `02_galaxy_dynamics/q3_action_forces_mu.json` closed that route on 2026-10-31. The acceleration scale remains an empirical input; no interpolation shape is currently selected.

The constitutive primitive recorded in the current-state correction of 2026-09-30 is

\[
F_{\mathrm{std}}(x)=\int_0^x s\,\mu_{\mathrm{std}}(s)\,ds=\tfrac12\bigl[x\sqrt{1+x^2}-\operatorname{arsinh} x\bigr],
\]

with \(F'=x\mu_{\mathrm{std}}\) and \(F''>0\) `[P]` (`MuStdFoundations`, `MuStdUniqueness.theorem_A_constitutive`). The 2026-12-19 two-input note writes the same shape as a function of \(Y\), \(F_{\mathrm{std}}(Y)=\sqrt{Y(1+Y)}-\operatorname{arsinh}\sqrt{Y}\), whose \(Y\)-derivative equals \(\mu_{\mathrm{std}}(\sqrt{Y})\). That is the \(\lambda_s=1\) member of the normalization family below, not a second law.

High acceleration — the solar system, intra-galactic interiors, and local vacuum light cones — is ordinary Newton and Einstein gravity (`OUTSIDE_GALAXIES.md`, Block 2). The galaxy law is not promoted into that regime. Ruling R12 (2026-12-11): a host acceleration that is constant across a system is free fall and is not an argument of \(\mu_{\mathrm{std}}\); separations feel the tide. The Cassini external-field quadrupole is a solar-system measurement. Under the scope ruling of 2026-11-21 (`02_galaxy_dynamics/GALAXY_LAW_SCOPE_2026-11-21.md`, Erratum E-16) it is not a gate on \(\mu_{\mathrm{std}}\), on \(a_0\), or on SPARC. Saturn numbers computed by extrapolating \(\mu_{\mathrm{std}}\) stay in their files as measurements of that extrapolation.

### 2.2 The measured scale

Treatment T1 in `02_galaxy_dynamics/A0_DISTANCE_CORRECTED_2026-09-16.json` (`mu` field: `std (x/sqrt(1+x^2), the live row)`):

| Quantity | Recorded value |
| --- | --- |
| Galaxies / points | 175 / 3,391 |
| \(a_0\) best | \(1.1606685226039266\times 10^{-10}\,\mathrm{m\,s^{-2}}\) |
| Bootstrap 68% | \([1.0593998420372922,\,1.2324466224914157]\times 10^{-10}\) |
| Bootstrap 95% | \([9.724621934913163\times 10^{-11},\,1.294964290868034\times 10^{-10}]\) |
| \(H_0\) inverted from the best \(a_0\) | \(75.06161722147148\,\mathrm{km\,s^{-1}\,Mpc^{-1}}\) |
| Inverted 95% interval | \([62.89012195009516,\,83.74666153480277]\) |

The manuscript prints the rounded pair \(1.1607\times 10^{-10}\) and 95% \([0.972,\,1.295]\times 10^{-10}\) `[D]` as Eq. (a0_measured). `README.md` prints the same rounding and the 68% interval \([1.059,\,1.232]\times 10^{-10}\).

Same file, other treatments, same \(\mu_{\mathrm{std}}\):

- T3, 78 non-flow galaxies, 1,406 points: \(a_0=1.1630564344814754\times 10^{-10}\). `README.md` rounds this to \(1.1631\times 10^{-10}\).
- T2, Hubble-flow distances rescaled to Planck \(H_0=67.4\): \(a_0=1.0975443048182621\times 10^{-10}\). The manuscript rounds the rescaled extraction to \(1.098\times 10^{-10}\).

The JSON header sets `"legacy_buggy_fd": true` and its purpose string records a Layer-1b distance-scaling fix dated 2026-11-19. This draft did not re-run the extractor. A later diagnostic, recorded in the current-state entry of 2026-12-03 for `sparc_a0_reextract_std.py`, gives \(1.1807\times 10^{-10}\) on published distances (ratio 1.133 to the horizon anchor) and \(1.0796\times 10^{-10}\) with 68% \([0.994,\,1.155]\times 10^{-10}\) after rescaling the 97 Hubble-flow distances to \(H_0=67.4\). That entry’s pre-registered verdict is SUPPORTS for a mixed-distance-scale reading of most of the gap, and it states that the canon card \(a_0=1.1607\) `[E]` is unchanged as the published-distance value. The \(2\pi\) factor stays `[O]`.

`OPEN_PROBLEMS_AND_TESTS.md` records, from the same T1 ledger, \(cH_0/(2\pi)=1.0421152108506952\times 10^{-10}\) and the measured ratio \(\xi_{a_0}=a_0/(cH_0)=0.177\) with bootstrap 68% \([0.162,\,0.188]\). The ratio is arithmetic `[D]`. It is not a coupling, and the O2 closure of 2026-12-13 says the search for an identity that would make it one has stopped.

### 2.3 What the horizon identity is

`HorizonScale.kms_cancellation_equilibrium` proves that matching the Unruh temperature to the Gibbons–Hawking temperature leaves \(a=cH\), with the two factors of \(2\pi\) cancelling `[P]`. `HorizonScale.two_pi_divisor_not_derived` says that equilibrium is not \(cH/(2\pi)\). The anchor \(a_0=cH_0/(2\pi)\) is a declared input `[A]`. The factor is `[O]`.

`OPEN_PROBLEMS_AND_TESTS.md` records the numerical exclusions already tried, using the same T1 \(a_0\) and the same horizon value:

- Replacing the denominator by \(4\pi\) puts the horizon value at \(5.211\times 10^{-11}\), below the SPARC bootstrap floor \(0.972\times 10^{-10}\).
- Removing an inserted \(\pi\) from the written fraction in `PRD_Relativistic_Extension.tex` leaves \(cH_0/2=3.274\times 10^{-10}\), above the bootstrap ceiling \(1.295\times 10^{-10}\).
- The thermal value \(a=cH=6.548\times 10^{-10}\) lies further above that ceiling.

The 2026-12-19 note `manuscripts/2026-12-19-twopi-winding/twopi_winding_note.tex` records a narrower `[D]` reading of the 2026-09-16 audit: among covariant candidates, the Euclidean closure of the boost orbit is the one \(2\pi\) that composes with the boost sector (winding number \(n=1\)); a spatial-rim reading and the spinor double cover are `[X]` as homes for this factor. The note states that what stays open is why \(\xi_{a_0}=0.177\) sits 11% off \(1/(2\pi)=0.159\). That sentence does not close O1. The current-state and open-problems files still carry the anchor as `[A]` with the factor `[O]`.

### 2.4 \(\mu_{\mathrm{dual}}\) is closed

\[
\mu_{\mathrm{dual}}(x)=\frac{x}{1+x}
\]

is `[X]`, falsified 2026-09-12. The current-state file states the reason: extended into the solar system it produces an \(r\)-independent anomalous acceleration, \(\sim 5.7\times 10^{5}\) over the Cassini bound, and no viable fix was found inside a \(c_T=c\) theory (`TARGET_D7_COVARIANT_COMPLETION.md` §§4 and 11). The kinetic potential \(F_{\mathrm{dual}}=\tfrac12 x^2-x+\ln(1+x)\) belongs to that retired branch. The 171-galaxy fit \(a_0=(1.116\pm 0.128_{\mathrm{stat}}\pm 0.097_{\mathrm{syst}})\times 10^{-10}\) under the inverse of this \(\mu\) (`A0_MEASUREMENT.json`) is superseded and is not the live scale. Conditional-uniqueness, odds-ratio, and Fisher routes that force \(\mu_{\mathrm{dual}}\) are retired `[X]` (manuscript; 2026-11-18). The substrate \(V_{240}(\mathbb{R}^{N})\) was retired 2026-08-25. The live substrate named in the current-state file is \(V_2(\mathbb{R}^3)\) via Cartan triality. The arithmetic \(240^2=57600\) remains an E8 root-count identity and is not an ambient physical dimension.

Algebra that survives on the live branch, and is not new physics: \(\mu_{\mathrm{std}}(1/x)^2+\mu_{\mathrm{std}}(x)^2=1\), machine-checked in `MuStdDuality.lean` (eight theorems). Reading \(x\) as a celerity is Postulate R and stays `[O]`.

---

## 3. Foundational action and the covariant completion

### 3.1 The live candidate

`COMMON_ACTION_SPEC_2026-12-17.md` files the live covariant candidate and says, in its own claim boundary, that filing the specification does not close W11. \(\mu_{\mathrm{std}}\) and \(a_0\) are adopted inputs. The action is cited from Skordis and Złośnik, arXiv:2007.00082, equation (5) `[C]`:

\[
\begin{aligned}
S=\int d^4x\,\frac{\sqrt{-g}}{16\pi\tilde G}\Big[&R-\frac{K_B}{2}F_{\mu\nu}F^{\mu\nu}+2(2-K_B)J^\mu\nabla_\mu\phi\\
&-(2-K_B)\mathcal{Y}-\mathcal{F}(\mathcal{Y},\mathcal{Q})-\lambda(A^\mu A_\mu+1)\Big]+S_m[g_{\mu\nu},\psi].
\end{aligned}
\]

Conventions stated in that specification: signature \((-,+,+,+)\); \(F_{\mu\nu}=2\nabla_{[\mu}A_{\nu]}\); \(J_\mu=A^\alpha\nabla_\alpha A_\mu\); \(q_{\mu\nu}=g_{\mu\nu}+A_\mu A_\nu\); \(\mathcal{Y}=q^{\mu\nu}\nabla_\mu\phi\nabla_\nu\phi\); \(\mathcal{Q}=A^\mu\nabla_\mu\phi\); \(\lambda\) enforces \(A^\mu A_\mu=-1\); matter couples minimally to \(g_{\mu\nu}\). The generalized Einstein–aether / disformal ansatz is the retired branch `[X]` (`RN-GEA-RETIRED-001`). The vector sector of the live candidate carries the single parameter \(K_B\), not the Einstein–aether set \((c_1,c_2,c_3,c_4)\).

The manuscript’s displayed RMOND action (its equation `eq:rmond`), with free function \(\mathcal{F}(\mathcal{K})=\tfrac12\mathcal{K}-\sqrt{\mathcal{K}}+\ln(1+\sqrt{\mathcal{K}})\) and a disformal matter metric, is marked `[X]` in that manuscript (void since 2026-09-12; banner 2026-12-02). It is not the action of this section.

### 3.2 Embedding of \(\mu_{\mathrm{std}}\)

On the quasistatic slice the specification sets \(\mathcal{J}(\mathcal{Y})\equiv\mathcal{F}(\mathcal{Y},\mathcal{Q}_0)/(2-K_B)\). The proved embedding in the current-state D9 row is `SZStdEmbedding.lean`: \(\mathcal{J}_{\mathrm{std}}=F_{\mathrm{std}}(\sqrt{\mathcal{Y}})\) gives \(2\mathcal{J}'=\mu_{\mathrm{std}}\) with \(\mathcal{J}'>0\) `[P]`. \(\lambda_s\) is the family’s overall scale: the D6 closure of 2026-09-27 records one family \(J=2\lambda_s\tilde a_0^2 F\), so \(J'=\lambda_s\mu\), and the three quoted normalizations are that family at particular \(\lambda_s\).

The 2026-12-19 two-input note states a proved window in which a finite scalar coupling keeps the total law exact,

\[
\lambda_s<\frac{27+12\sqrt{6}}{5}\approx 11.28,
\]

`[P]` as printed there. The current-state D9 line prints the correspondence bound \(\lambda_s<11.2788\) `[D]` for the total-law function in `AEST_TOTAL_SCALAR_CORRESPONDENCE_2026-10-14.md`, and says that replacing D9’s scalar-channel function with that total-law function is `[O]` (it sits on D7). This draft does not identify the two printed bounds as one recomputed number.

Hold-out, from the same two-input note, file `02_galaxy_dynamics/d9_sparc_profile_2026-12-01.json`: 171 galaxies, 3,375 points, seed 20261201, 134 train, 37 held out. Training at the anchor that produces the tier-1 median 3.360 selects \(\lambda_s=2.51\), inside the window. On the held-out galaxies with per-galaxy mass-to-light nuisance the median is 2.025 at \(\lambda_s=0\) and 2.278 at 2.51. The fixed mass-to-light held-out median moves from 9.42 to 10.65. The full-sample nuisance median falls from 3.360 to 2.864 and reuses the training galaxies, so the note does not use it as the decision. Under that hold-out rule the scored law stays \(\lambda_s=0\). Couplings below the window remain allowed by the exact-law theorem. The data, on this split, do not pick one of them `[D]`.

### 3.3 Tensor speed, scalar speed, Minkowski fronts

**Tensor.** The current-state D8 row, relabelled 2026-10-09 under the rule that `[P]` is used only where a named Lean theorem proves the claim: \(c_T=c\) is a structural derivation `[D]` (`TARGET_D8_TENSOR_SPEED.md`: no transverse-traceless piece in \(\delta A\) under minimal AeST coupling). `TensorSpeed.lean` does not prove that structural statement. Its theorems evaluate the Einstein–aether formula \(c_T^2=1/(1-c_{13})\) at \(c_{13}=0\), model the superseded disformal coupling, and evaluate Foster–Jacobson \(\alpha_1\). The current-state row tags that module `[arith]` and says the theory must not cite Foster–Jacobson \(\alpha_1\) because the live locus is \(c_{123}=0\). The manuscript’s covariant section still prints \(c_T=c_\gamma=c\) identically `[P]` for minimal coupling. This draft follows the ledger: the structural result is `[D]`; the disformal speed ratio \(c_T/c_\gamma=e^{-2\phi}\) is the retired completion, falsified against the GW170817 bound \(|c_T/c_\gamma-1|\le 10^{-15}\) `[P]` inside `TensorSpeed.lean` as an evaluation of that retired model.

**Minkowski mode fronts, live AeST, as closed on 2026-09-27 and algebraically sealed 2026-12-15.** From the D6 banner and `AeSTScalarSubluminality.lean`, formulas transcribed from Skordis–Złośnik arXiv:2109.13287 and from Jacobson–Mattingly `[C]`, inequality algebra `[P]`:

- Spin 2: \(s^2=1/(1-c_{13})=1\).
- Spin 1: front velocity equals \(c\) at the AeST vector couplings \(c_1=-c_3=K_B\), \(c_2=c_4=0\). The \(\mathcal{Y}\) term masses these modes, so the group velocity lies below the front.
- The aether spin-0 mode is the non-propagating zero mode (\(c_{123}=0\)).
- Scalar: \(c_s^2=(2-K_B)\bigl(1+\tfrac12 K_B\lambda_s\bigr)/(\mathcal{K}_2 K_B)\). Subluminality \(c_s^2<1\) is equivalent to \(\mathcal{K}_2>(2-K_B)\bigl(1+\tfrac12 K_B\lambda_s\bigr)/K_B\). At the Skordis–Złośnik point the threshold is exactly \(15/4\). At \(\mathcal{K}_2=75\), \(c_s^2=1/20\); at \(\mathcal{K}_2=7.5\times 10^5\), \(c_s^2=1/200000\). The D6 banner prints the corresponding speeds 67,000 km/s and 670 km/s.

The current-state D6 row after the 2026-10-09 relabel is `[D]` for these closures and `[O]` for the covariant screening profile, which sits on the open D7 branch. The 2026-09-27 banner’s sentence “D6 → `[P]`” is earlier than that relabel. The inequality algebra upgraded on 2026-12-15 is `[P]`; the mode-speed formulas remain `[C]`.

**Pure P(X) / RAQUAL along the gradient is a different completion and is superluminal.** The current-state correction of 2026-09-30: the ratio of spatial stiffnesses is the reciprocal of the characteristic speed. For the live \(F_{\mathrm{std}}\),

\[
c_\parallel^2=\frac{x F''}{F'}=\frac{x^2+2}{x^2+1}\in(1,2],
\]

proved from `deriv F_std` (`c_long_sq_superluminal`) `[P]`. AeST’s own scalar speed is the D6 result and is not this ratio. The manuscript abstract states the same live formula. The manuscript body’s displayed line \(c_\parallel^2=1+1/(1+x)\) is the retired branch’s algebra; this draft does not use it as the live speed.

**Preferred frame.** The common-action specification prints \(\alpha_1=-2K_B\), hence \(|K_B|\lesssim 5\times 10^{-5}\) from \(|\alpha_1|\lesssim 10^{-4}\), as a cited bound. The manuscript states the same bound as `[P]/[D]` and adds that on the dragged branch \(\alpha_1=\alpha_2=0\) in linear theory `[D]`, conditional on D7 branch selection `[O]`. `AeSTC2LiftAlphaBound.lean` (2026-12-15) proves a different, transcribed exclusion for the \(c_2(\nabla\cdot A)^2\) lift: at \(K_B=1/2\), \(|\alpha_1|\ge 2=20000\times 10^{-4}\) against LLR’s \(10^{-4}\). The PPN extraction itself is not re-derived in that module. `AeSTPPNExtraction.lean` (2026-12-16) carries the Will–Nordtvedt inversion algebra `[P]`; the pipeline variation that produces \(A/u_0\), and branch selection, stay outside the theorem.

**What is not a stability verdict.** At the published point \(K_B=1/2\), \(\mathcal{K}_2=75\), `docs/T8_9_HH_CUBIC_STRUCTURE.md` computes the effective gradient coefficient \(\tilde\gamma=2b/K_B-K_2(b/K_B)^2=6-675=-669<0\) (`gamma_tilde_neg_at_SZ`). The note says this is the \(\varphi\)-channel’s contribution to a naive energy budget, not a verdict that the constraint-reduced Hamiltonian is unbounded. The Minkowski front speeds above and this quadratic-lattice coefficient are different objects.

D7 branch selection stays `[O]`. A proposed no-go from the exploratory nonlinear solver in `exploration/d7_stage2/` is recorded as not adopted.

---

## 4. Galaxy dynamics

### 4.1 SPARC

The live \(a_0\) extraction is the 175-galaxy, 3,391-point T1 row in §2.2 `[E]`. The matched parameter ledger used for tier comparisons is the 171-galaxy, 3,375-point sample (`README.md`, `docs/COUNTS.md`). `README.md` records, under the same \(\mu_{\mathrm{std}}\), tier-0 median reduced \(\chi^2\) of 11.08 for the horizon anchor and 9.93 for the literature value \(1.2\times 10^{-10}\,\mathrm{m\,s^{-2}}\) (`PARAMETER_LEDGER.json`). At tier 1, with 374 shared nuisances free, the medians are 3.36 and 3.41 (`SPARC_TIER1_ANCHOR_COMPARISON.md`). The anchor fits worse at tier 0, is not distinguished once the nuisances are free, and is not ruled out. The 2026-12-19 two-input note prints the same tier-0 and tier-1 medians for the recorded comparison, against 3.41 for the MOND control and 5.62 for the cosmological NFW prior `[D]`.

The superseded in-sample headline \(\chi^2/N_g=2.92\) with \(a_0=(9.433\pm 0.050)\times 10^{-11}\) treated 3,391 radial points as independent and leaked a global \(a_0\) into every test fold. It is not current (`README.md`).

`docs/COUNTS.md` (last measured 2026-09-29) is right about the sample split that is still in the JSON: 97 of the 175 galaxies carry Hubble-flow distances assuming \(H_0=73\), and 78 do not. Its Lean census (30 manuscript modules, 65 gate targets) is not the live census. See §7.

### 4.2 High redshift: \(a_0(z)\) is unseparated `[O]`

The pre-registered 20-point high-\(z\) table was withdrawn on 2026-09-27 as untraceable `[X]`. Every numerical claim that table carried, including any “constant \(a_0\) excluded at \(13\sigma\)” sentence, is void. `a0_z_analysis.png` is on the dead-branch scan. The manuscript section that still describes a 20-galaxy MUSE-DARK / HUDF test under \(\mu(x)=x/(1+x)\) is that withdrawn protocol.

What the later runs record, without promoting either shape:

- RC100, executed 2026-11-01 `[D]` (`04_cosmology/O4_HIGHZ_RESULT.json`): \(N=100\), \(0.61\le z\le 2.52\). Mechanical \(\Delta\chi^2=+67.62\) against a fixed \(z=0\) SPARC anchor, and a normalization-free shape \(\Delta\chi^2_{\mathrm{shape}}=-16.56\). Verdict `CONFOUNDED`: a flat \(\sim 2.5\times\) offset, not an established \(H(z)\) track.
- JWST/NIRSpec extension, executed 2026-11-26 `[D]` (`O4_JWST_A0Z_RESULT.json`): shape \(\Delta\chi^2=-4.82\), exponent \(n=+0.15\) with interval \([-0.31,+0.50]\), compatible with a constant. Verdict `CONFOUNDED`. The exploratory de Graaff+2024 bin stays quarantined `[O]`.
- Same-route \(z\approx 0\) MaNGA DynPop anchor, executed 2026-12-03 `[D]`: the \(f_{\mathrm{DM}}\) route returns \(\hat a_0\) at 4.41 times the local value on stellar-population masses (primary), 6.49 times on SED masses, and 1.76 times on the JAM dark-halo decomposition, against 2.38 times for RC100 on the same distance scale. The elevated high-\(z\) normalization is a property of the route. The within-survey shape is what O4 can use. A residual question at \(z\approx 0\) stays `[O]`.
- Redshift run of 2026-12-13 `[O]` (`OPEN_PROBLEMS_AND_TESTS.md`): full \(z>1.5\) RC100 subset \(N=51\), median \(z=2.18\), \(\Delta\chi^2=6.083\) (2.47\(\sigma\)), slope \(n=-0.745\) with 95% \([-2.253,\,0.923]\). Inclination-verified subset \(N=18\), \(\Delta\chi^2=-0.467\). Both intervals contain \(n=0\) and \(n=1\).

`MONOGRAPH_NAMED_OPENS_2026-12-17.md` O12 states the confound in one sentence: the flat \(\sim 2.5\times\) elevation on RC100 admits an \(H(z)\) reading that the shape test kills, and formation-freeze and EFE-weakening readings that survive; MUSE-DARK III is recorded there as measuring a rising \(a_0\) (\(\gamma=0.78\pm 0.15\), \(\gamma=0\) excluded at \(5.3\sigma\)), contradicting RC100 flatness. No current protocol separates the surviving readings. High-\(z\) \(a_0(z)\) stays `[O]`.

### 4.3 NGC 4550

A search of the live tree for `NGC 4550`, `NGC4550`, and `counter-rotat` / `counter rotating` returned no galaxy bound and no counter-rotating-disk result. SPARC filenames and `data/sparc` do not name NGC 4550. This draft records no NGC 4550 counter-rotating-disk bound, because the repository does not record one.

### 4.4 Other galactic rows that stay at their recorded tier

The Bullet toy in named-open O9: on a \(96^3\) grid, QUMOND phantom density from \(\mu_{\mathrm{std}}\) with the gas heavier than the galaxies puts the projected lensing peak on the gas at separations 200 and 250 kpc. Omitting gas shifts the peak only one 31 kpc cell at lighter masses and leaves it on the gas at \(2\times 10^{14}\,M_\odot\). Status in that file: `[D]` fails as written; the offset question stays open. It is not promoted here.

Denser galaxies in the RC100 sample get less boost at fixed acceleration, at \(-3.2\sigma\) on that sample `[D]` (two-input note). The MaNGA dispersion-split entries of 2026-12-03 and 2026-12-11 are adjacent ledger rows. The 2026-12-11 virial-residual entry says the registered same-sign split does not survive the virial mass the route already uses, and that whether the route’s offset from SPARC is stellar modelling or a departure from \(\mu_{\mathrm{std}}\) stays open. They are not a second SPARC \(a_0\).

---

## 5. Cosmology

### 5.1 The \(Q^4\) tracker and the Planck / DESI fit

On FLRW, \(\mathcal{Y}\equiv 0\), so the \(\mathcal{J}\) sector is silent `[P]` for the homogeneous decoupling \(\hat\nabla_\mu\phi=0\Rightarrow\rho_\phi=0\). Cosmology sits in the \(\mathcal{Q}\) sector.

Gate 1 (`audits/2026-11-21/`, summarized in the manuscript §cosmo-live and in the current-state entry of 2026-11-21):

- The Cosh tracker is `[X]`. At \(k=0.2\,\mathrm{Mpc^{-1}}\) its acoustic Jeans oscillations take the potential to \(\Phi/\Phi_{\Lambda\mathrm{CDM}}=0.57\) at \(3\,a_{\mathrm{eq}}\).
- The \(Q^4\) radiation tracker with covariant running \(\lambda_s(\mathcal{Q})\) is the survivor `[D]`. The audit note `Q4_BOLTZMANN_CMB_PK_FIT.md` specifies the branch `Q4_PR226_running_lam_with_CDM`: \(U(\bar Q)=c\bar Q^4\), \(\lambda_s(\bar Q)=\lambda_{s,0}+\frac{2\alpha c}{2-K_B}\bar Q^2\), \(\bar Q(a)=C/a\), \(\rho_\phi=\tfrac32 c\bar Q^4\propto a^{-4}\). On the tested range, \(\min M_{\mathrm{gap}}^2/H^2=0.4091>0\) and \(\max c_{s,\mathrm{UV}}^2=0.9616<1\).

Part A of that audit, 24 Radau trajectories, \(k\in[0.005,\,0.30]\,\mathrm{Mpc^{-1}}\): maximum relative Bianchi residuals `max_rel_E00 = 2.213e-10`, `max_rel_E0x = 2.597e-10`. Because \(E_{h_T}^{(\mathrm{AeST})}\equiv 0\) and \(c_{s,\mathrm{IR}}^2=1/3\) for \(Q^4\), the coupled system differs from an uncoupled \(w=1/3\), \(c_s^2=1/3\) fluid by at most 1.2803% in \(\Phi(3\,a_{\mathrm{eq}})\) and 1.0866% in \(\delta_m(10\,a_{\mathrm{eq}})\).

Part B, CLASS v3.3.4 plus an AeST transfer dressing, against Planck 2018 `plik_lite_v22_TTTEEE` (613 bins) and DESI DR2 Gaussian BAO (13 points), 626 bins total. From the audit’s joint-fit table:

| Model | \(\Delta N_{\mathrm{eff}}\) | \(\chi^2_{\mathrm{total}}\) | \(\Delta\chi^2\) vs refit \(\Lambda\)CDM | \(H_0\) | \(S_8\) |
| --- | --- | --- | --- | --- | --- |
| `M0_LCDM_joint_fit` | 0 | 562.48 | 0 | 68.47 | 0.8006 |
| `M2` \(Q^4\), \(\Delta N_{\mathrm{eff}}=0.270\) | 0.270 | 564.30 | +1.82 (1.35\(\sigma\)) | 70.04 | 0.8032 |
| `M3` \(Q^4\), \(\epsilon_Q=0.0390\) | 0.291 | 564.46 | +1.98 (1.41\(\sigma\)) | 70.17 | 0.8030 |

The fit is slightly worse than the refitted \(\Lambda\)CDM point. The manuscript rounds this to \(\Delta\chi^2=+1.8\) and \(S_8=0.803\). The transfer dressing carries much of the fit: the manuscript records \(\chi^2_{\mathrm{plik}}\approx 662\) for the same \(Q^4\) points without it. A native Boltzmann implementation of the AeST perturbations is not this fit. AeST’s published CMB figures remain reported-not-verified: the current-state note of 2026-09-24 says Skordis & Złośnik, PRL 127, 161302, Figs. 1–2 rest on adiabatic initial conditions whose only citation was a 2021 paper “in preparation” that INSPIRE showed as unpublished. The in-house initial conditions derived that day do not replace their Boltzmann run. A \(k\)-independent vector-sector growing mode found on 2026-10-21 is `[O]` as to whether it is physical.

The separate conjecture \(\Omega_\Lambda=\ln 2\) was tested on CHW 2019 Planck distance priors + DESI DR2 + Pantheon+ at \(\Delta\chi^2=1.73\), and at 1.44 with DES-Dovekie (`04_cosmology/O3_LN2_CMB_BAO_SN_2026-11-25.md`). Both are CONSISTENT `[D]`. The conjecture stays `[O]`. Consistency of a definition with a likelihood is not a derivation of the density.

### 5.2 \(K(Q)\) dispersion, as of the tip commit

These 2026-12-19 notes are a different object from the Gate 1 \(Q^4\) Planck fit. They do not reopen the Cosh tracker that Gate 1 killed, and they do not replace the `plik_lite` \(\Delta\chi^2\).

`04_cosmology/KQ_CANDIDATE_SPEC_2026-12-19.md` writes a Cosh candidate

\[
\mathcal{K}(\mathcal{Q})=-2\Lambda+2\mathcal{K}_2\mathcal{Z}_0^2\left[\cosh\frac{\mathcal{Q}-\mathcal{Q}_0}{\mathcal{Z}_0}-1\right]
\]

at \(K_B=0.5\), \(Q_0=0.1\,\mathrm{Mpc^{-1}}\), with a window \(K_2\in[11.8,\,118]\) and \(\mathcal{Z}_0\in[10^{-4},\,3\times 10^{-4}]\,\mathrm{Mpc^{-1}}\). \(\Lambda\) in that spec is fixed by an \(\Omega_\Lambda=\ln 2\) background match. That identification remains the `[O]` conjecture of §5.1; the spec uses it as a background constraint, not as a derivation. The note’s own status on the map from this \(K(Q)\) onto the quadratic coefficient is `[D]` for the map and `[O]` for the Floquet rerun. \(K(Q)\) does not determine the dome potential \(V(\chi)\).

`KQ_K2_INTERVAL_V2_2026-12-19.md` retracts an earlier identification of the scalar mass gap with \(\mu\). The Minkowski formulae it transcribes from Skordis & Złośnik, PRD 106, 104041 (2022), arXiv:2109.13287, eqs. 22, 29, 30, at \(K_B=1/2\), \(\lambda_s=1\), \(Q_0=0.1\,\mathrm{Mpc^{-1}}\), give \(\mathcal{M}=0.2449\,\mathrm{Mpc^{-1}}\) independent of \(K_2\), and \(c_s^2=3.75/K_2\). Subluminality \(c_s^2\le 1\) requires \(K_2\ge 3.75\); \(c_s^2\le 0.1\) requires \(K_2\ge 37.5\). The SZ observational sentence that \(\mu^{-1}\) must exceed about 1 Mpc is recorded as an order-of-magnitude argument, inherited as a soft upper edge \(K_2\le 75\). The note’s own comfortable region is roughly \(K_2\sim 40\)–\(75\). Its profiled \(\Delta\chi^2\) column is the background-scan column of `KQ_WINDOW_REFINE_2026-12-19.md`, not the `plik_lite` table.

That window refinement evaluates the compressed likelihood named in `kq_aest_background_fit.py`: CHW Planck distance priors + DESI DR2 BAO + Pantheon+, on top of the \(\ln 2\) best-fit background \((h,\omega_m,\omega_b)=(0.68021,\,0.30676,\,0.0224513)\). Every one of 525 fixed-\(\ln 2\)-background points has \(\Delta\chi^2\ge +6.2\). Profiled \(\Delta\chi^2\) against profiled \(\Lambda\)CDM (profiled \(\Lambda\)CDM \(\chi^2=1421.000\)) at \(r=3\times 10^{-3}\) runs from \(-3.343\) at \(w_0=10^{-8}\) to \(-1.010\) at \(w_0=3\times 10^{-5}\). The script’s own header says a \(\chi^2\)-consistent \((w_0,r)\) is necessary and that the perturbation sector is not evaluated there. These \(\Delta\chi^2\) values are not a Planck acoustic-peak confirmation and are not a promotion of \(\Omega_\Lambda=\ln 2\).

`KQ_FLRW_DISPERSION_2026-12-19.md` computes the Letter’s FLRW linear system (arXiv:2007.00082, eqs. 9–14, the \(\gamma\)-corrected vendored copy). Its Minkowski limit reproduces the Letter’s \(\lambda_s=0\) dispersion

\[
\omega^2=\frac{2-K_B}{K_2 K_B}k^2+\frac{(2-K_B)Q_0^2}{K_B}
\]

and does not carry the \(\lambda_s=1\) mass. For \(a\gtrsim 0.1\), fitted \(c_s^2\) and \(M\) are \(a\)-independent to four digits and \(k\)-independent (fit rms \(\sim 10^{-9}\)–\(10^{-12}\)). Agreement with the Letter’s \(\lambda_s=0\) values is \(\le 0.7\%\) at \(a=1\). The \(\lambda_s=1\) corpus values are not what this system carries: the observed \(c_s^2\) is \(0.8\) times the \(\lambda_s=1\) Minkowski value because \(1/(1+K_B\lambda_s/2)=0.8\) at \(\lambda_s=1\), which the note identifies as an \(F_Y\) truncation rather than an expansion effect. Real eigenvalues are \(\sigma\sim\pm H\) at the window parameters \(K_B=0.5\); the note reports no runaway in that window. Honest boundary, tagged `[O]` in the note: the \(\lambda_s=1\) FLRW dispersion with \(F_Y\) retained is not this run; \(a<0.03\) is not computed; the closure is a single-species Poisson toy.

`KQ_FLRW_EARLY_TWOSPECIES_2026-12-19.md` is the tip commit’s subject. It re-runs the finite-time propagator on the corpus two-species system (matter + radiation, dynamical \(\Phi\), 7 degrees of freedom, \(\lambda_s=1\)). The early-time instability is not removed. At \(k=10\), window \(a\in[10^{-3},\,3\times 10^{-3}]\), the dominant exponent is \(g=+25.45\) per e-fold with phase \(\nu=2.86\), matching the 4-dof toy to \(<0.1\%\). Radiation suppresses the peak by about 7% relative to a matter-only control (\(25.45\) versus \(27.47\)). Integrated amplification from \(3\times 10^{-4}\) to \(0.1\) at \(k=10\) is \(\ln\mathrm{-amp}\approx 59.8\), still \(\sim 10^{26}\). By \(a\sim 0.03\) the growth has fallen to \(g\lesssim 1\). The note’s interpretation tag is `[O]`: linear theory, one vertex, no baryon/photon species, no nonlinear saturation. Late-time linear formulae are formally untouched inside linear theory; the amplification means linearity itself fails earlier. This is not a kill of the \(Q^4\) Planck row, and it is not a proof that the early universe is healthy.

The characteristic equation recorded in the current-state entry that closes `audits/2026-11-18/coupled_quadratic_stability.py`, around a general \(\mathcal{K}(\mathcal{Q})\), is

\[
\omega^4-\bigl(M_{\mathrm{gap}}^2+c_{s,\mathrm{UV}}^2 k^2\bigr)\omega^2+M_{\mathrm{gap}}^2 c_{s,\mathrm{IR}}^2 k^2=0,
\]

with \(c_{s,\mathrm{IR}}^2=K_1/(K_2^{\mathrm{eff}}\bar Q)\) and \(c_{s,\mathrm{UV}}^2=4(2-K_B)\bigl(1+\tfrac12 K_B\lambda_s\bigr)/(K_2^{\mathrm{eff}} K_B)\). Whenever \(M_{\mathrm{gap}}^2<0\) and \(c_{s,\mathrm{IR}}^2>0\), the product of the two \(\omega^2\) roots is negative for every \(k>0\). That is a dispersion constraint on the free function, `[P]`/`[D]` as that entry splits the algebra from the transcription. It is not a fit to Planck.

### 5.3 X-COP clusters `[X]` for the unscreened hydrostatic route

Manuscript open item O5, tested on X-COP with measured gas profiles to \(R_{200}\), pre-registered: the unscreened single-metric hydrostatic AeST route reproduces the mass at \(R_{500}\) (median ratio \(0.81\)–\(0.85\), 12/12) and overshoots at \(R_{200}\) in every measured configuration (median \(0.61\)–\(0.66\), at most 3 of 12 in band). That route is `[X]` (`exploration/d10_xcop/GATE2_XCOP_MEASURED_ICM.md`).

The current-state Gate 2 paragraph gives the configuration-level ratios behind that summary: \(R_{500}\) passes at \(0.814\)–\(0.851\) (12/12, and 11/11 on the direct-\(R_{200}\) subset). At \(R_{200}\), M1 stacked is 0.608 (1/12), M2 CC/NCC Vikhlinin is 0.610 (1/12), and M3 per-cluster is 0.621 (1/12). An exploratory tidal-AeST screen whose pre-registrations were not committed before its runs fails X-COP at the pre-registered setting, closes X-COP only at a post-hoc setting, and, frozen there, fails the independent Li et al. (2024) eROSITA sample at \(R_{200}\): 13 of 21 clusters in \([0.7,\,1.4]\), median 0.745 (manuscript O5). Cluster outskirts, cluster lensing, and the Bullet Cluster remain `[O]`.

The directional tidal boundary-value problem and every monotonic potential-depth gate \(\Xi(|\Phi|/c^2)\) are separately `[X]` (`audits/2026-11-21/D7_TIDAL_DEPTH_BVP.json`): any nondecreasing gate that is on for a galaxy is on for an X-COP cluster.

---

## 6. Dirac constraint reduction

The ladder that exists on disk is T7.6 \(\to\) T8.8 \(\to\) T8.9. There is no `docs/T8_10_H3P2_GAUGE_FIXED_HAMILTONIAN.md`. H3-P2 is named, in `docs/T8_9_HH_CUBIC_STRUCTURE.md` and in `docs/H3_BRIDGE001D_DIRAC_SLICE.md`, as the nonlinear-stability obligation that the gauge-fixed reduction has not discharged.

**T7.6** (`docs/T7_6_LIVE_QUADRATIC_HAMILTONIAN.md`, 2026-12-12). Regulated live quadratic, \(\lambda_2=0\), gravity coupled. Coefficient inventory: \(\bar\Pi^{ij}\bar\Pi_{ij}\) at 2; trace \(\hat\Pi^2\) at \(-1\); \(|\bar\Pi|^2\) at \(1/(2K_B)\); \(\bar\Pi^2\) at \(1/(4K_2)\); \(\bar\Pi\cdot(\nabla\phi+Q_0\alpha)\) at \(-b/K_B\); \(|\bar B|^2\) at \(K_B\); \(|\nabla\phi+Q_0\alpha|^2\) at \(2b/K_B\) with \(b=2-K_B\); \(J_{\mathrm{std}}\) at quadratic order is 0. Constraints: shift \(\nabla^j\bar\Pi_{ij}=0\), and the lapse constraint

\[
C_\Psi=Q_0\bar\Pi+\nabla_i\bar\Pi^i+\frac{1}{16\pi\tilde G}(\nabla^2 h-\nabla^i\nabla^j h_{ij})=0.
\]

Deconstrained scalar determinant \(\det M_3=-b Q_0^2/(32 K_B k^2)<0\) for all \(k>0\). The note’s non-claim: no global stability verdict. Lean module named there: `AeSTLiveQuadraticHamiltonian.lean`. Checker named there: `scripts/verify_t76_live_quadratic_hamiltonian.py`. This draft did not re-run it.

**T8.8** (`docs/T8_8_LIVE_QUADRATIC_BRACKETS.md`, 2026-12-19). At quadratic order every live constraint is linear, so the smeared brackets reduce to a symplectic pairing. \(\{C_\Psi[N],C_\Psi[M]\}=0\); \(\{D[\xi],D[\eta]\}=0\) because \(D\) is linear in the momenta and \(D[[\xi,\eta]]\) is quadratic order; \(\{D[\xi],C_\Psi[N]\}\) is nonzero only through the metric channel. The linearized hypersurface-deformation pattern is reproduced by these coefficients. The full \(\{H,H\}=D[\cdots]\) right-hand side is cubic and is absent at this truncation, as in linearized general relativity. Non-claims printed in the note: not the nonlinear functional Dirac expansion; no runaway verdict; the computed check is a 1D lattice stencil. Lean: `AeSTLiveQuadraticBrackets.lean`.

**T8.9** (`docs/T8_9_HH_CUBIC_STRUCTURE.md`). The cubic charge was computed on a 1D periodic lattice, 5 sites, three canonical pairs, from the T7.6 quadratic density. Checker named in the note: `scripts/verify_t89_hh_cubic_structure.py`, exit 0 as recorded there. Continuum \(\varphi\)-sector `[D]`: for \(h=\alpha\tilde\Pi^2+\tilde\gamma X^2\),

\[
\{H[N],H[M]\}=4\alpha\tilde\gamma\int\tilde\Pi\,X\,(M\partial N-N\partial M)\,dx,
\]

with weight \(w=4\alpha\tilde\gamma=4\alpha\gamma-\beta^2\). Sector weights: \(w_A=2\), \(w_h=4 c_h c_g\), and a closed form for \(w_\varphi\) that vanishes at \(K_B=2\). The algebra is hypersurface-deformation type with field-dependent structure functions. Adding a cubic \(\kappa(\partial\phi+Q_0\alpha_0)^3\) does not create a new block type. Lean `AeSTHHCubicStructure.lean` seals the coefficient identities (`completing_square`, `charge_weight`, the three sector weights) `[P]`. The note says this module is Dirac-program bookkeeping and is not a manuscript physics claim; the 152-module cited inventory is untouched by that sentence.

**H3-P2 precursor, same note, tag `[computed]`.** Imposing the linear constraint \(C_\Psi=0\) and eliminating \(\bar\Pi_\phi\) makes the reduced kinetic block \(K\) positive definite in every one of 8 scenarios (minimum eigenvalue 1.0 at the SZ point). The Schur complement \(S\) has negative directions at the SZ point: a staggered \(k=\pi\) mode at \(-11.53\) (99.98% \(\varphi\)-polarized) and a \(k=\pm 2\pi/3\) doublet at \(-2.05\). The depth saturates near \(-12\) as \(K_2\to\infty\) and is absent at \(K_2=1\). Every negative mode, reconstructed at the stationary momentum, violates the diffeomorphism density, with \(\max|D|\) from 4.4 to 42.9 across the scenarios. At \(Q_0=3\) the note reports no negative modes. The note’s own limit on that evidence: \(D\) was evaluated after the fact, not imposed inside the reduction; the metric variable is one scalar, not \(q_{ij}\); the \(\sigma\) channel and the cubic \(J_{\mathrm{std}}\) terms are absent. The decisive next step printed there is the reduction with \(D\) imposed — the gauge-fixed physical Hamiltonian — and that step is not a file in `docs/`.

`docs/H3_BRIDGE001D_DIRAC_SLICE.md` states the two remaining mathematical obligations: P1, closure of the full functional Dirac/Poisson algebra of the reduced ADM constraints; P2, nonlinear stability or a no-go discharging \((\mathrm{obl}_1\wedge\mathrm{obl}_2\wedge\mathrm{obl}_3)\vee\mathrm{obl}_4\). The slice proves endpoint Hessian identities and records that the Bridge 001D gate is still open. It does not evaluate functional Poisson brackets.

---

## 7. Formal verification and the R14 grounding split

### 7.1 What a green gate would mean

`RULINGS.md` R14 (R. W. Yett, 2026-12-12): a proof is not complete for Res Nova because a derivation or a Lean artifact is internally valid. A physical claim has to name the system, the operational meaning, the dimensions and units, the regime and boundary conditions, the governing law, the derivation to the consequence, and an observable test or falsifier. If the bridge is missing, the physical conclusion stays `[O]` or `[C]`. A result with no intended physical referent is `PURE-MATH` and is not physical evidence.

`docs/audits/R14_GOVERNING_DOC_RECONCILIATION_2026-12-13.md` records the state of the ontology audit it actually performed: 502 named theorem or lemma declarations in 57 Lean modules, of which 274 are `PARTIAL`, 139 `PURE-MATH`, 57 `DEFINITION-ONLY`, and 32 `QUARANTINED`, with no `MAPPED` rows in that table. The audit says it does not cover the whole gated repository. A separate 32-module count in the same note is a different snapshot and is not added to these figures here.

### 7.2 What was counted in this draft, on the tree at the SHA above

These counts were read off the files. `lake build` was not run. `verify_all_proofs.sh` was not run. A green gate is not claimed for this SHA.

| Object | Count | How it was read |
| --- | --- | --- |
| `LEAN_RECEIPT.txt` field `targets-verified` | 391 | The field, and 391 `target:` lines, the same set |
| Top-level `*.lean` excluding `lakefile.lean` | 369 | Directory listing |
| Receipt targets that live under `ChyrenLogic/` | 22 | All 22 paths exist on disk |
| `verify_all_proofs.sh` `TARGETS=(...)` entries | 391 entries, 375 unique names | 16 names appear twice: `Basic`, `Decoherence`, `Fidelity_Theta_Proof`, `HedgehogSoldering`, `HolonomyCasimirCode`, `MuSimpleIdentities`, `Ordering`, `Phase`, `QeffDimension`, `SecondOrderTorsionEntropy`, `SpectralGap`, `StiefelProjector`, `T14Constructor`, `ThetaStar`, `Threshold`, `TorsionfulModularHamiltonian` |
| `ADJACENT_MODULES.txt` `*.lean` tokens | 223 entries, 217 unique | Six names repeated: `E8Roots.lean`, `AeSTParameterizedNormalization.lean`, `ChiralCrackSketch.lean`, `FiniteSU2Envelope.lean`, `SU2MatrixEnvelope.lean`, `SU2FiniteFaithfulness.lean` |
| `docs/grounding_ledger.yaml` module entries | 230 | 182 `tier: ARITH`, 48 `tier: STRUCT` |
| Mathlib pin in `lakefile.lean` and in the receipt | `5eec30bc56ed5a23be2e27c544a949ba0bceddeb` | Lean toolchain in the receipt: `leanprover/lean4:v4.33.0-rc1` |

The manuscript §lean still says 152 modules in its table, 215 names in `ADJACENT_MODULES.txt`, 388 roots, and `targets-verified: 388`, and it says a fresh inventory check on 2026-12-19 reported `RESULT: PASS` on the 152-module table. The receipt file now records 391. `docs/COUNTS.md` (2026-09-29) records 30 and 65. Those three censuses are different dates and different scopes. This draft uses the 391-line receipt as the receipt’s own number and does not rewrite the manuscript’s 152.

`docs/grounding_ledger.yaml` defines the two grounding tiers in its header: `STRUCT` means the module quantifies over a mathematical structure; `ARITH` means it quantifies over \(\mathbb{R}\). An `ARITH` module may not be cited in a manuscript as physical evidence, however green the kernel is. The three judgement fields `denotes`, `observable`, and `falsifier` are written, not computed; `"none"` is a legitimate answer and means the module is mathematics. On the 230 entries present, 182/230 = 0.791 are `ARITH`. `docs/NOTATION_COLLISION_LEDGER.md` (2026-12-19) says “70% of all theorems are ARITH.” That sentence is about theorems, and it is not the module count just stated. Both are left as written. The ledger’s header rule is the one that governs citation: an `ARITH` certificate is mathematical support until an R14 row exists.

The notation ledger’s high collisions, which the manuscript’s `publication/notation_table.tex` already trains, are: \(K_B\) (AeST kinetic combination; \(K_B=1/2\) at the Skordis–Złośnik point) against Boltzmann \(k_B\); \(\kappa\) (chiral-band edge \(\sqrt{0.91}\approx 0.9539\), ruling R3) against \(8\pi G/c^4\) and horizon surface gravity; \(\xi\) (measured \(a_0/(cH_0)=0.177\)) against a nonminimal coupling, to be written \(\xi_{a_0}\); \(Q,Q_0\) (AeST auxiliary and its background) against charge and the deceleration parameter. The table in `notation_table.tex` is the manuscript’s trained list. Square-bracket tier tags are not citations.

Adjacent modules are gated and are not Table 2 of the MOND manuscript. `ADJACENT_MODULES.txt` says so in its header. Adding a name there is a scoping statement. It is not an exemption from the build, and it is not permission to skip R14 if a physical claim is later hung on the module.

---

## 8. Open problems and explicit non-claims

### 8.1 Open, as the files leave them

- The factor \(1/(2\pi)\) in the declared anchor `[O]`. Thermal matching gives \(a=cH\) `[P]`.
- \(a_0(z)\): neither a constant nor a horizon-tied law is established `[O]`. The executed campaigns are `CONFOUNDED` `[D]`.
- D7 AeST branch selection `[O]`. The exploratory no-go is not adopted. Hold-out does not choose a finite \(\lambda_s\).
- H3-P1’s nonlinear functional bracket, and H3-P2’s gauge-fixed physical Hamiltonian `[O]`. T8.9’s lattice probe is evidence that the negative quadratic directions found there are constraint-variant. It is not the imposed-\(D\) reduction.
- Cluster outskirts, cluster lensing, the Bullet offset, and nonlinear structure formation in the live AeST formulation `[O]`. The manuscript records that the Thomas et al. N-body calculation has not been run.
- \(\Omega_\Lambda=\ln 2\) `[O]`. The likelihood tests are `[D]` and consistent on the pre-registered rule. The fixed-\(\ln 2\) \(K(Q)\) surface is worse, not better.
- The \(\lambda_s=1\) FLRW dispersion with \(F_Y\) retained, and the nonlinear fate of the early-time growing mode `[O]`.
- Named opens O1 (constitutive boost invariance as the residual selector of \(\mu_{\mathrm{std}}\)), O3 (an explicit \(\mathcal{F}\) in the class \(\mathbb{F}^*\)), O4–O7 (Egg and the fermion spectrum), O8 and O13 (Euclid dipole forecast and its magnification protocol), O11 (relativistic completion of the tidal screen; the working constant \(C=0.579125\) is adopted), and O14 (Spin\(^c\) generation count) stay open on the terms written in `MONOGRAPH_NAMED_OPENS_2026-12-17.md`. The 12.34% dipole and \(123.9\sigma\) figures in O8 are a provisional forecast with the disclosure that file prints: three hand-chosen constants, a 19,438 deg\(^2\) mask rather than Euclid’s \(\sim 14{,}000\) deg\(^2\), and 96% of the forecast signal in modes a shear survey cannot see. They are not quoted here as predictions.
- AeST CMB as published by Skordis & Złośnik: reported, not verified `[O]` on the initial-condition paper and on the vector growing mode.

### 8.2 Closed, and not to be cited as support

- \(\mu_{\mathrm{dual}}=x/(1+x)\) and \(F_{\mathrm{dual}}\) `[X]`, 2026-09-12.
- The 20-point high-\(z\) table `[X]`, 2026-09-27.
- Lepton and quark mass “predictions” from Lean modules that fit measured masses `[X]` as predictions, corrected 2026-10-03.
- The agent-written joint Cassini \(\times\) SPARC gate `[X]` as a gate on the galaxy law, Erratum E-16, 2026-11-21.
- Disformal matter coupling against GW170817 `[X]`.
- The RMOND completion with \(\mathcal{F}(\mathcal{K})\), its 0.23% linear growth figure, and the stability list written for \(F_{\mathrm{dual}}\) `[X]`.
- The Gate 1 Cosh tracker at matter–radiation equality `[X]`.
- The unscreened hydrostatic AeST dust route on X-COP at \(R_{200}\) `[X]`.
- The directional tidal boundary-value problem and monotonic depth gates `[X]`.
- \(V_{240}\) as the physical substrate `[X]`, 2026-08-25.
- A derivation of \(a_0\) from KMS equilibrium `[X]` as a derivation. The search recorded in the O1 closure of 2026-12-13 stopped. The empirical scale remains.

### 8.3 What this theory is not, in the repository’s own words

`README.md`: it is not a claim to have overturned general relativity or \(\Lambda\)CDM. It is not parameter-free. `FRONT.md`: the null-seam yield does not select the galaxy axiom and does not set a neutrino mass. The imported Standard Model is `[C]`; `derived_from_geometry` is false on that control. The two-input note: the first rung (a trit, binary entropy, a free-energy price \(k_B T\ln 2\,\tau(p)\)) does not produce a field equation, does not fix \(T\), and does not set \(a_0\). Egg, the E8 mass spectrum, and the Euclid forecast are outside that note’s walk. Warp / TTEY and a geometric information-tension curvature are `[O]` in `manuscripts/EQUATION_TO_EVIDENCE_LEDGER.md` and are not galaxy-sector results.

---

## 9. Recent manuscripts, and conflicts this draft did not dissolve

Directories under `manuscripts/` at the tip:

| Directory | What it is |
| --- | --- |
| `2026-10-16-oort-c0`, `2026-10-16-working-c`, `2026-10-18-screen-papers` | Screen and Oort notes. The equation-to-evidence ledger records the preregistered \(C=0\) tidal screen as `[X]` on the Oort criterion, and a working \(C\approx 0.579125\) as adopted, not derived. |
| `2026-12-02-itt-evidence` | ITT evidence manuscript. The ledger’s ITT curvature row is `[O]`. |
| `2026-12-03-first-rung-monograph` | The logical floor under the two inputs. It does not derive \(\mu_{\mathrm{std}}\) or \(a_0\). |
| `2026-12-04-balanced-arithmetic` | Balanced-arithmetic note. The grounding-ledger entries for those modules denote bookkeeping, with `observable: none`. |
| `2026-12-19-two-input-monograph` | The two-input working paper used in §§2–4. |
| `2026-12-19-twopi-winding` | The winding note used in §2.3. It narrows the home of the factor and leaves the 11% open. |
| `EQUATION_TO_EVIDENCE_LEDGER.md` | Publication gate. Its header says the initial rows were assembled from the current-state record as of 2026-10-21 and are not an independent reproduction. |

Conflicts left visible:

1. Manuscript §lean says 388 targets and 215 adjacent names. The receipt says 391 targets. `ADJACENT_MODULES.txt` currently has 223 `*.lean` tokens, 217 unique. `COUNTS.md` says 30 and 65.
2. Manuscript body prints \(c_\parallel^2=1+1/(1+x)\). The current-state correction and the manuscript abstract print \((x^2+2)/(x^2+1)\) for live \(F_{\mathrm{std}}\).
3. The D6 banner of 2026-09-27 says the target moved to `[P]`. The current-state table after 2026-10-09 says `[D]`, with the 2026-12-15 inequality algebra `[P]` and the speed formulae `[C]`.
4. The manuscript prints structural \(c_T=c\) as `[P]`. The current-state D8 row prints it as `[D]`, and tags `TensorSpeed.lean` `[arith]` on a superseded coupling.
5. The notation ledger’s “70% of theorems” and the grounding file’s 182/230 module tiers are different denominators.
6. The manuscript still contains a section describing the withdrawn 20-point high-\(z\) protocol under \(\mu_{\mathrm{dual}}\). The ledger’s withdrawal stands.
7. `A0_DISTANCE_CORRECTED_2026-09-16.json` is the canon card the README and the manuscript cite, and its header still says `legacy_buggy_fd: true`. The 2026-12-03 re-extract prints different point values and says the canon card is unchanged. This draft did not re-fit either.

No number in this draft was produced by a new fit, a new Lean build, or a rounding that the source file does not already contain.

---

## 10. Addendum filed with this pull request

This section was written after the draft above, against `origin/main` at `03ccc871e169d9e099396a0c7972ed18b9e09503`. It does not replace the conflicts in §9. It records three facts that the draft, read against `82830817`, could not yet file.

### 10.1 The 388 / 391 count

On `03ccc871` the first `roots` block, the `TARGETS` array, the receipt header `targets-verified`, and the receipt's `target:` lines are all **391**. The manuscript sentences that said 388, including the sentence that quoted the receipt as `targets-verified: 388`, are corrected in this same pull request. No Lean gate was re-run for that correction. The draft's conflict 1 remains the description of the tree the draft read.

Open pull request [Mega-Therion/Res-Nova#520](https://github.com/Mega-Therion/Res-Nova/pull/520) (`feat/h3p2-gauge-fixed-dirac-and-calibration`) adds one name, `AeSTH3P2GaugeFixedPositivity.lean`, so that branch's `TARGETS` list has 392 entries. The receipt header on that branch still says 391. This pull request does not copy that module and does not bump the receipt.

### 10.2 T8.10, cited from the open pull request, not merged here

`docs/T8_10_H3P2_GAUGE_FIXED_HAMILTONIAN.md` is on #520 and is absent from `03ccc871`. This monograph does not treat it as merged canon. What that note claims, and what this addendum does not re-check:

- The Lean file named on #520 is missing from this commit. The note there claims zero `sorry` and the axiom set `{propext, Classical.choice, Quot.sound}`. That compile was not repeated here, and this monograph does not adopt a machine-checked tag for it.
- The checker named there is `scripts/verify_t89_h3p2_diffeo_reduced_hamiltonian.py`. It was not re-run here.
- The note's stated physical lesson is that the negative Schur directions in T8.9b sit on the unfixed time-reparametrization gauge orbit, and that T8.10 pairs `C_Ψ = 0` with the unitary khronon gauge `φ_s = 0` and pairs `D_lin = 0` with the longitudinal gauge `h_s = h̄` on `k ≠ 0`. Read the note on #520 for the algebra. Nothing in this paragraph promotes a cosmological or galactic conclusion.

### 10.3 NGC 4550 counter-rotating disks

Source: The-Hood commit `c864600f232531eac81ef8f00351c15eb11f15b7`, folder `artifacts/2026-12-19__antigravity_cli__ngc4550-bg-falsifier-and-dome-92-74-gev-potentia/`. The result file `ngc4550_bg_falsifier_results.json` has sha256 `42ddcdce3bcb995b1bba9b8045f9b3c332a4d604453c253e471a8d8340dd65fc`.

Re-run on 2026-12-19 of `verify_ngc4550_bg_falsifier.py` from that folder, exit 0. Printed lines:

- Exact identities pass: `v_+ - v_- = r|B_g|`, `v_+ v_- = r g_even`, `f_Bg = 1 - v_-/v_+`.
- Raw streams, `k_AD = 0`: `f_Bg = +0.1748 ± 0.0690`. `f_Bg ≥ 0.50` excluded at 4.71 sigma. Pure `B_g` excluded at 14.75 sigma.
- Jeans correction `k_AD = 2.0 ± 0.5`: `v_{c,+} = 151.79 ± 7.19` km/s, `v_{c,-} = 152.22 ± 11.17` km/s, `f_Bg = -0.0028 ± 0.0791`, 95% CL upper bound `f_Bg < 0.1523`, `|B_g| < 2.497×10^{-16}` s^{-1}. `f_Bg ≥ 0.50` excluded at 6.35 sigma.

The script's inputs are the published kinematics it cites: Rubin, Graham & Kenney (1992), Rix, Franx, Fisher & Illingworth (1992), and Johnston et al. (2013) at about 3 kpc. The verdict filed with the artifact is `[X]` for a time-reversal-odd Lorentz acceleration as a *dominant* dark-matter or MOND replacement. It does not falsify `μ_std`. It says the galactic phenomenology has to come from a time-reversal-even acceleration, with `B_g` at most a sub-15% odd correction on this measurement (`f_Bg < 0.1523` at 95% CL). This addendum did not refit SPARC and did not change `a_0`.
