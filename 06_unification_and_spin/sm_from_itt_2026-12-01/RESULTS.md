# SM-from-ITT program: nine items, first pass (2026-12-01)

Scope: the roadmap in the external deep-research report (RY, 2026-12-01), worked by Claude Code CLI.
Tiers: **[P]** = kernel-checked Lean, **[D]** = reproducible computation in this folder, **[O]** = open,
**[X]** = tested and failed. Nothing here promotes a manuscript claim.

| # | Item | Result | Tier | Evidence |
|---|---|---|---|---|
| 1 | Gauge algebra | SU(5) with the Z2 Wilson line diag(1,1,1,−1,−1) leaves a commutant of dimension 12 = su(3)⊕su(2)⊕u(1), the same blocks as 6Y = diag(−2,−2,−2,3,3). The 5̄⊕10 carry exactly the SM hypercharges. All four anomalies cancel per generation. (e^{2πi/3},−1,e^{2πiY}) acts trivially on every field, so the group is (SU3×SU2×U1)/Z6. | [P] | `05_lean_formalization/SMGaugeFromSU5.lean` |
| 2 | Generation count | AGLP: Σ(k_a)³ = −36, so the index is −6 on the cover and −3 after the free Z2 quotient: 3 families. 10s come from L₂ (4) and L₅ (2); 5̄s from L₂⊗L₄ (4) and L₄⊗L₅ (2); every other channel has χ = 0. CP²: χ(O(k)) = (k+1)(k+2)/2, which is 3 at k = 1. | [P] (arithmetic of HRR, not HRR itself) | `AGLPIndex.lean`, `ITTProgramLemmas.lean`, `aglp_spectrum.py` |
| 3 | Two-channel κ² = θ(2−θ) | Exactly the independence assumption: P(L∨R) = θ+θ−θ² = 1−(1−θ)². The report's "P(L∧R) = (1−θ)²" is a typo; under independence it is θ². | [P] | `ITTProgramLemmas.lean` |
| 4 | Trit → Born | No-go proved: the states (1,1,1) and (1,ω,ω²) have identical computational-basis statistics but different Fourier amplitudes (3 vs 0). Closing the bridge needs extra measurement contexts as an axiom; full qutrit tomography needs 4 bases (8 = 4·2 real parameters). The res-extensa Trit→Born module's `trit_complexification` proves only `True`; that module is not in Res-Nova. | [P] no-go; bridge [O] | `ITTProgramLemmas.lean` |
| 5 | Koide phase δ = 2/9 | Not protected by S3: an invariant potential is Σ a_k cos(3kδ), whose protected stationary points sit at 3δ ∈ πZ. One harmonic cannot reach 2/9. Two harmonics reach it only with the tuned ratio a₁/a₂ = −4cos(2/3) = −3.14355 (a minimum if a₂ > 0). The near-match to −π was **tested and fails**: −π would predict δ = 0.222486 and m_τ = 1807.7 MeV, 338σ away; 2/9 itself fits at 0.66σ. | [D] / −π lead [X] | `koide_phase.py`, `koide_pi_test.py` |
| 6 | Yukawas | S(U(1)⁵) charge selection admits only H_d in the (1,3) channel and H_u in (2,5). Both textures have the form [[0,0,x],[0,0,y],[z,w,0]], rank 2: the lightest generation is massless perturbatively, and its mass must come from non-perturbative or singlet-VEV effects. Magnitudes need the Kähler metrics and are not computed. | [D] texture; values [O] | `aglp_spectrum.py`, `AGLP_SPECTRUM.json` |
| 7 | μ_std | μ_std = sin(arctan x). The Bernoulli–Fisher angle of the chirality is arcsin μ, so μ_std is exactly "Fisher angle = slope angle arctan x", with line element dx/(1+x²). This restates the selection as one geometric postulate, which replaces Postulate R. It is not a derivation from something deeper. | [P] identity; principle [O] | `ITTProgramLemmas.lean` |
| 8 | Model selection | AGLP database: 2,113 entries. Filters fixed in advance: SM, no massless U(1), one Higgs pair, perturbative top Yukawa, no dimension-4 and no dimension-5 proton operators. **88 survive.** All 88 carry a bare μ-term and zero perturbative down-type Yukawa, so these are class-wide problems. 14 also have no R-parity violation. CICY 6777 is the most common survivor (32). The corpus has no formal ITT selection rule yet, so selection is still phenomenological. | [D] | `aglp_selection.py`, `AGLP_SELECTION.json` |
| 9 | Couplings | With these models' MSSM spectrum, two-loop unification predicts α_s(m_Z) = 0.1176 at M_S = 3 TeV (measured 0.1180). Results by M_S: 0.1302 at m_Z, 0.1212 at 1 TeV, 0.1138 at 10 TeV. M_GUT ≈ 1×10¹⁶ GeV. One extra light Higgs pair destroys unification. This is the standard SUSY-GUT result: it depends on M_S, and the heterotic thresholds and moduli are not computed. | [D] | `coupling_unification.py`, `COUPLINGS.json` |

## What this says about "deriving the SM from ITT"
- The gauge group, the hypercharges, the Z6 quotient and 3 families follow from one heterotic choice: the AGLP bundle plus a Z2 Wilson line. That chain is now machine-checked.
- What is not derived is the choice itself. Items 5, 7 and 8 each come down to one selection postulate that ITT would have to supply:
  - which bundle;
  - why the Koide potential's harmonic ratio is −4cos(2/3);
  - why "Fisher angle = slope angle".
- Those three postulates are the precise targets for ITT.
- Item 6's rank-2 textures and item 9's α_s are real, model-level predictions to test further.

**Follow-up (same day):** the three postulates were attacked in `RESULTS_POSTULATES.md`. C turned out to be the same postulate as R. B is lepton-only (the quark test fails at 5.4σ and 40.8σ). A is still open, and the lead is a μ-term symmetry. With anomaly universality the minimal one is Z4^R; Z3^R is anomalous (second pass).

Data provenance: AGLP database `sms202.m` (www-thphys.physics.ox.ac.uk/projects/CalabiYau/linebundlemodels), parsed by `parse_aglp.py` into `aglp_models.json`. Lepton masses and couplings are from PDG 2024.
