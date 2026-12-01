# Open-Ended Corpus Integrity Audit

**Author:** Manus AI  
**Audit date:** 2026-08-25  
**Corpus revision examined:** `b38fe9b8222472ae587fdef9ce135e6f35093421`  
**Scope:** An independent, targeted audit of authored canonical material outside the six prior batch deliverables. This is **not** a review of the entire 5,354-file tree and it does not assess the truth of the corpus’s overarching framework. It identifies specific, reproducible issues in source provenance, field-theory consistency, empirical-status labeling, and epistemic tags.

## Executive summary

The audit examined the unreviewed authored surface of the canonical corpus after excluding vendored environments. It found four material integrity issues and one clean comparison. First, `me_cross_path_falsifier.py` labels five hard-coded literals as **“CODATA 2022”**, but none exactly matches the NIST 2022 values; more importantly, the three advertised “paths” are not three independent measurements. They are a CODATA recommended value and two identities evaluated from constants produced by the same global least-squares adjustment. Second, the Baryon–F soldering document’s componentwise gradient ansatz does not generally imply isotropic stress and fails a Bianchi-identity counterexample when paired with its stated \(F_{ij}=0\). Third, `phase13_external_kills.py` marks a galaxy–galaxy lensing test **FIRED** even though its reported ratio is made identically one in code and its SPARC file is only row-counted. Fourth, the Baryon–F document’s “derived” and “closed keystone” labels are not proportionate to the missing field-theory conditions.

These are **auditability and evidentiary** findings, not claims that no future covariant completion or external test could succeed. The recommended repairs are deliberately non-destructive: preserve the original artifacts, add explicit status language, pin data releases, and require an actual connection, covariance treatment, and observational pipeline before making the disputed claims. As a clean comparison, the independent `DERIVATION_PENNING_LITERATURE_AUDIT.md` correctly reports the current CODATA-2022 electron-mass value and correctly concludes that published precision literature does **not** report a one-percent Penning systematic. [1] [2]

## Scope and method

The corpus-surface scan found **5,354 files** under `00_CANONICAL`, a total inflated by a vendored virtual environment. The authored-code and authored-document inventory was therefore used for selection. The audit sampled four separate targets: an electron-mass cross-path falsifier, a gauge-gravity soldering derivation, a lensing “external kill” framework, and the Baryon–F epistemic tags. The selection deliberately avoided repeating the six previously completed batches.

| Audit area | Target artifact | Test used | Outcome |
|---|---|---|---|
| Citation and provenance | `me_cross_path_falsifier.py` | Compare literals to NIST 2022; trace CODATA dependence | **Finding F-01** |
| Field-theory consistency | `DERIVATION_BARYON_F_SOLDERING.md` | Stress-tensor algebra and Bianchi counterexample | **Finding F-02** |
| Falsifier / prediction status | `phase13_external_kills.py` | AST/source trace plus unchanged runtime | **Finding F-03** |
| Epistemic tags | `DERIVATION_BARYON_F_SOLDERING.md` | Compare labels to F-02 checks | **Finding F-04** |
| Clean spot check | `DERIVATION_PENNING_LITERATURE_AUDIT.md` | NIST electron-mass value and uncertainty | **Clean C-01** |

The scripts in this bundle never alter the audited canonical source. Original runtime outputs are copied to the audit directory. No data were fit to a target and no experimental output was simulated as evidence.

## Findings

### F-01 — “Three independent paths” are a correlated CODATA reconstruction, and its CODATA-2022 label is numerically wrong

**Affected artifacts:** `me_cross_path_falsifier.py` lines 25–33, 65–73, and 146–150; `penning_mass_correction.py` line 24; `t1_trap_experiment_spec.py` lines 25–27.

The cross-path script calls its first quantity “CODATA 2022 recommended \(m_e\),” then constructs a Rydberg expression and an ion-mass-ratio expression. The original run shows that the three pre-correction values differ by less than \(5\times10^{-12}\) relatively, and the script then applies the **same** correction to each. This small spread is not evidence of three independent instruments converging on a geometric prediction; it is expected when recommended constants and identities from a common adjustment are algebraically recombined.

> CODATA 2022 is a least-squares adjustment of **133 input data** and **79 adjusted constants**. NIST also exposes pairwise correlation coefficients among recommended constants. [1] [2]

The Rydberg constant, fine-structure constant, electron relative atomic mass, atomic mass constant, and recommended electron mass used in the script are all part of that adjustment ecosystem. The CODATA source specifically describes hydrogen/deuterium spectroscopy as determining \(R_\infty\), frequency-ratio data as contributing to \(A_r(e)\), and atom-recoil observations as linking \(\alpha\), \(A_r(e)\), and \(R_\infty\). [1] The code’s descriptions therefore do not establish measurement independence or a covariance-controlled test.

The script’s numerical metadata also fails its own release label: five literals described as “CODATA 2022” differ from the NIST 2022 values. The effects are tiny compared with the script’s \(\sim10^{-4}\) geometric tolerance, but the provenance label is still false and creates a cross-file discrepancy: authored files contain both \(9.1093837015\times10^{-31}\) kg and \(9.1093837139\times10^{-31}\) kg under the name `M_E_CODATA`.

| Literal | Corpus value | NIST CODATA 2022 | Relative difference | Result |
|---|---:|---:|---:|---|
| \(m_e\) (kg) | \(9.1093837015\times10^{-31}\) | \(9.1093837139\times10^{-31}\) | \(-1.361\times10^{-9}\) | mismatch |
| \(R_\infty\) (m\(^{-1}\)) | 10,973,731.568160 | 10,973,731.568157 | \(2.733\times10^{-13}\) | mismatch |
| \(\alpha\) | 0.0072973525693 | 0.0072973525643 | \(6.852\times10^{-10}\) | mismatch |
| \(A_r(e)\) | 0.000548579909065 | 0.0005485799090441 | \(3.810\times10^{-11}\) | mismatch |
| \(m_u\) (kg) | \(1.66053906660\times10^{-27}\) | \(1.66053906892\times10^{-27}\) | \(-1.397\times10^{-9}\) | mismatch |

**Severity:** High for empirical-status and provenance wording; low for the cited calculation’s coarse numerical result.

**Proposed repair:** Keep the original script. Add a non-destructive successor or an adjacent erratum stating: “This is a correlated CODATA consistency reconstruction, not an independent three-measurement falsifier.” Either update all values simultaneously to a cited release or name and cite the exact release actually used. A true cross-path test would need raw, separately sourced measurement inputs, a documented covariance matrix, and a predeclared error model.

### F-02 — The Baryon–F map does not establish generic zero anisotropic stress, and its stated field strength lacks a generic Bianchi-consistent realization

**Affected artifact:** `DERIVATION_BARYON_F_SOLDERING.md` §§1a, 3, and 7.

The document first gives

\[
F_{0i}^{\;a}=K\,(\partial_i\Phi_N)\,\delta_i^{\;a},\qquad F_{ij}^{\;a}=0,
\]

then later substitutes a separate specialization \(F_{0i}^{a}=f(r)\delta_i^a\) and concludes that the spatial stress is isotropic “for any gauge-invariant action.” Those are not equivalent statements. Under the displayed componentwise-gradient map,

\[
\sum_aF_{0i}^aF_{0j}^a=K^2\operatorname{diag}(g_x^2,g_y^2,g_z^2),
\quad g_i=\partial_i\Phi_N.
\]

Its traceless part vanishes only when \(g_x^2=g_y^2=g_z^2\). An \(x\)-only gradient yields the nonzero traceless diagonal tensor

\[
\frac{K^2g_x^2}{3}\operatorname{diag}(2,-1,-1).
\]

Therefore the document’s later equal-component \(f\delta_i^a\) calculation is an **additional isotropic specialization**, not a consequence of the general baryon-gradient ansatz. This distinction matters because a baryon-sourced Newtonian potential generally has position-dependent gradient components. Literature on homogeneous/isotropic SU(2) cosmology likewise uses a single time-dependent amplitude \(E_i^a=\dot f\,\delta_i^a\), rather than the componentwise spatial gradient written in the corpus. [3]

The claimed field strength also lacks a generic curvature construction. A gauge curvature must satisfy \(D_{[\mu}F_{\nu\rho]}=0\). With the document’s \(F_{ij}=0\), a local spatial gauge with \(A_i=0\) requires \(\partial_iF_{0j}^a=\partial_jF_{0i}^a\). For the smooth test potential \(\Phi(x,y,z)=xy\), the displayed ansatz gives \(F_{01}^1=Ky\), \(F_{02}^2=Kx\), and \(F_{02}^1=0\). The color-1 \(0,1,2\) Bianchi component is then \(\partial_yF_{01}^1-\partial_xF_{02}^1=K\neq0\). The corpus does not provide an \(A_\mu^a\), a covariant completion, or a calculation resolving this counterexample.

**Severity:** Critical for the document’s claimed zero-slip/lensing consequence. This does **not** prove that no viable gauge model exists; it shows that the provided derivation does not establish the announced universal result.

**Proposed repair:** Replace the universal conclusion with a conditional statement. Supply an explicit connection \(A_\mu^a\), calculate \(F=dA+A\wedge A\), verify Bianchi identities and gauge constraints, then derive the full stress tensor and cosmological/galactic perturbations. Until then, describe the field as a proposed ansatz and keep zero slip conditional on a demonstrated isotropic configuration or averaging prescription. A review of gauge-field energy–momentum constructions is available in [4].

### F-03 — Phase 13 calls a synthetic identity an externally “FIRED” lensing test

**Affected artifact:** `phase13_external_kills.py` lines 45–80 and 123–147.

The program’s docstring correctly says it does not claim catalogue verification without data files. Nevertheless, its galaxy–galaxy component sets `M_lens_pred = M_dyn`, then computes `ratio = M_lens_pred / M_dyn`, yielding 1 identically. The original unchanged run reports `n_synth: 50`, `pred_M_lens_over_M_dyn: 1.0`, `status: "FIRED"`, and `FIRED: true`.

The only `SPARC_175_mu_simple_primary.csv` operation is `sum(1 for _ in open(sparc)) - 1`: it counts 175 rows but does not extract a baryonic mass, rotation velocity, lensing shear, or any observational residual. The runtime output itself says, “Need galaxy \(M_{\rm bary}\) or \(V_{\rm flat}\) columns for per-object pred; current SPARC csv is chi2-only — load Rotmod for full fire.” This is incompatible with the simultaneous `FIRED` label.

**Severity:** High for empirical-test labeling; no conclusion about the underlying model follows from this finding.

**Proposed repair:** Preserve this script as a **synthetic model-construction check**, change the GG record to `status: "READY_TO_FIRE"` and `FIRED: false`, and remove the phrase “ratio = 1.0000” as an empirical outcome. A fired external test must include a saved observational catalogue or public URL, column mappings, selection criteria, a source/covariance model, and the code that calculates the actual lensing observable and its residual or likelihood.

### F-04 — Baryon–F epistemic tags overstate what the supplied derivation establishes

**Affected artifact:** `DERIVATION_BARYON_F_SOLDERING.md` lines 4, 38–42, 156–157, 176–183, and 227.

The document is labeled `[derived]`, labels the “combination = soldering map” as `[derived, this work]`, asserts a universal zero-slip consequence, and declares the central open keystone closed. Those labels are disproportionate to F-02: the source lacks both a Bianchi-consistent field-strength construction and a demonstration of generic zero anisotropic stress. The document itself separately calls stability and relativistic completion open, which is appropriate but does not cure the prerequisite gap.

**Severity:** Critical for status/tiering, because the disputed lensing conclusion is used to support closure.

**Proposed repair:** Retag the construction as **“conjectural ansatz / covariant completion open.”** Label zero slip **conditional**, label the lensing conclusion **not established by the present derivation**, and restore the keystone to open pending an explicit connection, Bianchi check, field equations, stability analysis, and a cosmological perturbation closure.

### C-01 — Clean comparison: the Penning literature audit’s negative external conclusion is correctly scoped

`DERIVATION_PENNING_LITERATURE_AUDIT.md` reports the current CODATA-2022 electron mass \(9.1093837139(28)\times10^{-31}\) kg and relative standard uncertainty \(3.1\times10^{-10}\), both matching NIST. [2] Its conclusion is expressly negative: published precision literature does not report a one-percent Penning systematic. That is consistent with the source checked here. The document does **not** establish the corpus’s structural delta; it correctly says a designed external experiment would be required. This clean result is important because the audit did not select findings opportunistically.

## Non-destructive remediation package

The audit does **not** alter canonical evidence. The attached `proposed_remediation.md` supplies concise, copy-ready changes. The recommended order is:

1. **Correct status labels immediately.** Change Phase 13’s GG item to `READY_TO_FIRE`, and narrow the cross-path item to a correlated CODATA reconstruction.
2. **Pin constant provenance.** Establish a single constants module with release, URL, retrieval date, unit, and uncertainty; import it rather than duplicate literals.
3. **Freeze the Baryon–F closure claim.** Replace “closed” language with a conditional/open label until an explicit connection and full field-theory checks exist.
4. **Create an empirical-test manifest.** Every `FIRED` result should have immutable input data, a data dictionary, selection rule, code hash, uncertainty/covariance handling, and a residual/likelihood output.

## Reproduction

From the audit directory, run:

```bash
python3 audit_me_cross_path_provenance.py --corpus /home/ubuntu/Chyren/Research_and_Data/07_Domain_Tiers_and_Data/Datasets/research/00_CANONICAL --out me_cross_path_provenance_audit.json
python3 audit_baryon_f_soldering_isotropy.py --out baryon_f_soldering_isotropy_audit.json
python3 audit_baryon_f_soldering_bianchi.py --out baryon_f_soldering_bianchi_audit.json
python3 audit_phase13_lensing_status.py --source /home/ubuntu/Chyren/Research_and_Data/07_Domain_Tiers_and_Data/Datasets/research/00_CANONICAL/phase13_external_kills.py --runtime-output phase13_external_kills_output.json --out phase13_lensing_status_audit.json
python3 audit_baryon_f_epistemic_tags.py --document /home/ubuntu/Chyren/Research_and_Data/07_Domain_Tiers_and_Data/Datasets/research/00_CANONICAL/DERIVATION_BARYON_F_SOLDERING.md --isotropy-audit baryon_f_soldering_isotropy_audit.json --bianchi-audit baryon_f_soldering_bianchi_audit.json --out baryon_f_epistemic_tag_audit.json
python3 verify_open_integrity_audit.py --audit-dir /home/ubuntu/open_integrity_audit --corpus /home/ubuntu/Chyren/Research_and_Data/07_Domain_Tiers_and_Data/Datasets/research/00_CANONICAL --out open_integrity_audit_verification.json
```

The final verifier records **12/12** independent checks passing. Its success validates the limited audit assertions, not the corpus’s scientific claims.

## References

[1]: https://doi.org/10.1103/RevModPhys.97.025002 "Mohr et al. (2025), CODATA Recommended Values of the Fundamental Physical Constants: 2022"
[2]: https://physics.nist.gov/cuu/Constants/ "NIST Reference on Constants, Units and Uncertainty — CODATA 2022"
[3]: https://arxiv.org/html/1012.2861v1 "Gal’tsov & Davydov, Cosmological Models with Gauge Fields"
[4]: https://doi.org/10.1016/j.nuclphysb.2016.07.001 "Blaschke et al. (2016), The Energy-Momentum Tensor(s) in Classical Gauge Theories"
