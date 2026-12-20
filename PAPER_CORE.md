# PAPER_CORE — Res Nova canonical referee entry point
**Date:** 2026-12-20 · supersedes all dated audits as the entry document · archaeology deliberately excluded — every number below links a frozen receipt

**Epistemic tags:** [P] machine-proved/formal · [D] derived in-repo with frozen receipt · [C] cited classical input · [O] open · [X] killed/retired

---

## 1. Action and field content

Skordis–Złośnik AeST (arXiv:2007.00082 eq. 5) [C], verbatim candidate:

```
S = ∫ d⁴x √(-g)/(16πG̃) [ R − (K_B/2) F_μνF^μν + 2(2−K_B) J^μ∇_μφ
    − (2−K_B)𝒴 − ℱ(𝒴,𝒬) − λ(A^μA_μ + 1) ] + S_m[g_μν, ψ]
```

Fields: g_μν (metric, (−,+,+,+)), A^μ (aether vector, unit-timelike via λ), φ (shift-symmetric real scalar), matter minimally coupled to g_μν only — no disformal coupling anywhere. The single free function is ℱ(𝒴,𝒬) with 𝒴 = q^μν∇_μφ∇_νφ (spatial gradient squared), 𝒬 = A^μ∇_μφ (aether-frame time derivative). An explicit member ℱ ∈ 𝔽* exists in-repo (`exploration/F_STAR_EXPLICIT_CONSTRUCTION_2026-12-18.md`) — the theory's freedom is no longer a promise but a construction.

Retired [X]: generalized-Einstein-aether/disformal branch (RN-GEA-RETIRED-001) — c₁,c₂,c₃ do not exist in this theory; the vector sector carries only K_B.

Full specification: `COMMON_ACTION_SPEC_2026-12-17.md` (Phase-B contract, BLK-3376).

## 2. Exact parameter inventory

| Parameter | Value / status | Class | Source |
|---|---|---|---|
| ℱ(𝒴,𝒬) | free function of two scalars; explicit 𝔽* member constructed | constitutive input | F* construction |
| K_B | aether coupling; c_T=c + PPN α₁=−2K_B ⇒ \|K_B\| ≲ 5×10⁻⁵ | constrained [P bound cited] | D8 tensor-speed chain |
| λ_s | scalar-tracking slope, galactic normalization | model parameter [C] | cluster/BVP machinery |
| **a₀** | **1.1803×10⁻¹⁰ m/s²** baseline T1, 68% [1.081–1.254] — **empirical input, not derived** | [INPUT] | `02_galaxy_dynamics/A0_DISTANCE_CORRECTED_2026-11-19.json` |
| μ_std(x) = x/√(1+x²) | galaxy interpolation — **adopted constitutive input**; NOT preferred by SPARC shapes under algebraic inversion (see §3, row G2) | [INPUT] | `02_galaxy_dynamics/SPARC_MU_SHAPE_SWEEP.json` |
| ã₀ = (1+λ_s)a₀ | tracking scale | derived [D] | action spec |
| G̃ = (1−K_B/2)Ĝ | bare vs quasistatic Newton constant | derived [D] | action spec |
| a₀ = cH₀/(2π) | numerical coincidence live, NOT a derivation — KMS cancellation returned a = cH; R′-1/R′-2 derivation routes all dead (O1 wall) | [O] exactly one axiom deep | named-opens ledger |

**Methodological ruling (2026-12-19, zig/zag correction):** μ_std and a₀ are effective-theory inputs. No further derivation attempts from substrate geometry unless the single named boost-invariance axiom itself is attacked.

## 3. Complete evidence table

| # | Dataset | Result | Tag | Frozen receipt |
|---|---|---|---|---|
| G1 | SPARC 175 RAR | a₀ = 1.1803e-10 [1.081–1.254] baseline T1 | [D] | A0_DISTANCE_CORRECTED_2026-11-19.json |
| G2 | SPARC rotation shapes | **μ_std NOT preferred**: χ²(mu_std)=248557 vs mu_simple 191898, mu_exp 215620; ODE grid best (p,κ)=(1.0,1.75), Δχ²=−60049; χ²_red~57–80 ⇒ systematics-dominated, relative values only | [D] | SPARC_MU_SHAPE_SWEEP.json (PR #531) |
| C1 | CMB+BAO+SN compressed | ln² background fit run complete; Planck validation R=1.7496, l_A=301.55, χ²_cmb=1.16 | [D] | O3_LN2_CMB_BAO_SN_2026-11-25.json |
| C2 | AeST background fit | joint-allowed window: w₀ ~ 3×10⁻⁸–10⁻⁷, μ⁻¹ ~ 1–1.8 Mpc, r ~ 10⁻³–3×10⁻³; scalar occupies CDM slot | [D] | KQ_AEST_BACKGROUND_FIT_2026-12-19.md |
| H1 | RC100 high-z a₀(z) | **CONFOUNDED** — χ²_const=85.4 vs χ²_horizon=17.8, Δχ²=67.6 (8.2σ), shape test rejects mechanical reading | [D] | O4_HIGHZ_RESULT.json |
| H2 | JWST/NIRSpec a₀(z) | run completed — verdict in receipt; 2-bin shape statistic consistent with both readings | [D] | O4_JWST_A0Z_RESULT.json |
| L1 | KiDS/GAMA weak lensing | protocol active, data arm pending (POM1V2 blind receipt historical) | [O] | protocol PR #529 |
| L2 | Euclid DR1 dipole | **protocol unfiled — no live test**; the 12.34% forecast number is WITHHELD pending exact mask/area-weighting/estimator in-repo | [O] | PENDING_MUSE |
| B1 | Bullet Cluster | baryon-only sector fails algebraically (structure, not artifact); sole in-action carrier = oscillating condensate IF it survives clustered; survival undecided — merger sim unlicensed | [O] | BULLET_RHO_X_DECISION.md (PRs #530, #533) |
| N1 | #214 BVP diagnostic | convergence gate not frozen | [O] | PENDING_MUSE |
| X1 | #184 / #186 / #187 | external data arms | [O] | PENDING_MUSE |
| Q1 | K(Q) nonlinear stability | condensate perturbations: saturation boundary k_sat ∈ (0.3, 0.35) Mpc⁻¹, k_sat/μ ≈ 1.2–1.4; high-k escape-from-oscillation; envelope decay confirmed at k=0.3 (10.65→5.53→0.57→0.18) | [D] | PR #528 |
| Q2 | FLRW scalar dispersion | no expansion renormalization at a>0.1 (merged) | [D] | #517 |
| F1 | Lean 4 formalization | SZ standard-embedding slice, weak-field condensate, vector-shell coincidence — machine-checked | [P] | lean CI gate (verify_all_proofs.sh) |

Aggregate view: `UNIFIED_SCORECARD.md` — generated from frozen receipts only, no refitting (PR #532).

## 4. What the evidence table means, honestly read

**Disk and cluster follow-up [D], 2026-12-20.** G2 is algebraic. In the
isolated QUMOND reconstruction (`02_galaxy_dynamics/DISK_SHAPE.md`),
simple beats standard in pooled χ² (173923 vs 253066), but in only
85/171 contributing galaxies. The galaxy bootstrap spans zero. B1 stays
open: fixed-aether wave energy disperses, and external periodic driving
can excite a resonance even with positive kinetic coefficient
(`02_galaxy_dynamics/CLUSTER_CURRENT.md`). Neither tests survival of a
self-consistent oscillating dust state. Q1 is a separate FLRW mean-field
calculation; its threshold is not a measured cluster boundary.

**The empirical core that survives contact with frozen data:**
- The RAR exists and a₀ is measured (G1) — but this is a MOND-family statistic, not a discriminant for AeST over MOND.
- The CMB/BAO/SN background fits with the scalar in the CDM slot (C1, C2) — necessary, not sufficient.
- Machine-checked formal backbone (F1, Q2) — the covariant candidate is internally consistent at the level proved.

**The two active empirical tensions:**
- G2: the interpolation shape the O1 selector uniquely pins (μ_std) is not the one SPARC shapes prefer under algebraic inversion. This sharpens the O1/O3 wall — it does not close it (algebraic inversion ≠ QUMOND PDE; systematics dominate χ²_red~57–80).
- B1: colliding clusters are the theory's live existential risk, and the question is now isolated to condensate survival with pre-registered kill criteria.

## 5. Active protocols and parked scope

**Active (in flight):**
- O5 (Harmonic Egg selection): EP-1 crossover criterion — pure crossover kills the template; action-first per zig/zag correction
- O13 (Euclid magnification bias): protocol PR #529, DR1 data pending Muse
- #214 (BVP convergence diagnostic): gate instrumented, not frozen

**Parked / retired by ruling:**
- O6: parked
- O7 / O14 spinᶜ generation count: **halted at the 3+10 surplus** — unremoved extra families are an instant kill criterion; no further machinery until a removal mechanism exists
- O10: parked
- Euclid 12.34% number: withheld until in-repo mask/estimator exist

## 6. The five pure derivation opens (the whole remaining program)

| Open | Statement | Kill/closure condition |
|---|---|---|
| O1/O3 wall | constitutive boost-invariance: four derivation routes dead, residual = one named symmetry axiom; does finite-λs dual-channel regulate lim_{𝒴→0} ℱ_𝒴𝒴=∞ while preserving μ_std in the galactic band | axiom either proved or accepted as the theory's one input |
| O4 | does S_m uniquely select SM Higgs (crossover caveat) or require singlet-extended BSM scalar for sharp first-order transition | potential/transition order derived from action first |
| O9 | condensate survival in deep wells (Instrument A, PR #533) | pre-registered KILL/SURVIVE criteria |
| O11 | covariant completion of tidal screen; C=0.579125 or C_P/C_F/1/√3 from symmetry | derivation, not fit |
| O14 | halted pending 3+10 removal mechanism | removal mechanism or scope-down |

Everything else is closed, rescoped, parked, protocol-filed, or dispatched externally.

## 7. Non-claims

The conditional singlet benchmark (`exploration/DOME_PORTAL.md`) realizes
the signed mass and mixing as inputs, not predictions. The aligned-shell
stress obstruction (`exploration/SEAM_BALANCE.md`) is conditional on
one-sided junction data. Neither extension is part of the baseline.

- Nothing here is a claim of correctness over ΛCDM or MOND. The scorecard rows compare against frozen receipts; several rows are PENDING.
- a₀ and μ_std are inputs. The RAR is reproduced by construction of the constitutive choice; the discriminative content of the theory lives in rows C1–B1, most of which are open or confounded.
- No archaeology: for the historical audit trail see the dated documents; this file is the entry point and the whole entry point.
