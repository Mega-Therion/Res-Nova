# O9 μ-discriminator scope: which observable splits μ_std / μ_simple / μ_rar on the cosh-Z mesh — retention_1mpc, via the scalar-channel constitutive only

*Scoping receipt for Chyren's second ask (2026-12-20): name the diagnostic on the proven O9 cosh-Z mesh that discriminates the three μ prescriptions near t ≈ 300 Mpc, so the μ ruling becomes a measurement rather than a judgment call. Candidate observables she named: wave-energy budget, drift spectrum, overshoot statistics.*

*Instrument: `o9_mu_discriminator_scope.py`. Receipt: `O9_MU_DISCRIMINATOR_SCOPE.json` (62 runs: 2 amplitudes × {reference, 3 a0-bands × 5 prescriptions lapse-channel, 3 s_scales × 5 prescriptions constitutive-channel}) + a dt-refinement study on the discriminating cell.*

## Where μ can enter this instrument at all

The O9 mesh evolves the temporal condensate sector — cosh-K(Z) k-essence on a frozen lapse. μ is a *spatial* quasi-static object: the total force law `x·μ(x) = y` (and the scalar channel `J'(Y) g_φ = ĝ` beneath it, per `aest_total_scalar_correspondence.py`). Two physically sensible injection channels exist, both tested:

- **(a) Frozen lapse** `N_μ(r)`: hold the toy cluster's baryon field `g_N(r) = depth·r/(1+r²)^{3/2}` fixed, build `g_μ(r) = a0·x_μ(g_N/a0)` per prescription (same monotone inverse as the SPARC stack), integrate to `Φ_μ`, edge-anchored. The μ's genuinely disagree: force profiles at 1 Mpc differ 10–25%, well depths 13%.
- **(b) Scalar-channel constitutive** `κ(s)`: replace the mesh's linear strain response `α·s` with `α·s·κ(|s|/s_scale)`, where `κ(s) = J'(s)/λ_s` is the scalar-channel law each candidate total μ implies through the corpus correspondence (`s = x(1−ημ)`, `J' = ημ/(1−ημ)`, `η = λ_s/(1+λ_s)`). Energy bookkeeping uses the consistent density `e_s = ∫α·s·κ ds`. `s_scale` — the s_eff ↔ g_φ/a0 calibration the instrument does not fix — is swept over two decades.

## Result 1 — the lapse channel is a hard null

Across all amplitudes, all a0 bands, all five prescriptions (μ_std, μ_simple, μ_rar, μ_exp, (1,1.75)):

    max |retention_μi − retention_μj| = 1.2e-5   vs   drift floor 4.3e-3   →  spread/drift ≈ 0.003

The lapse differences are real (well depth −0.00327 vs −0.00369) but produce nothing measurable. This is exactly what the retention-floor autopsy predicts: transport on this mesh is driven by the *constitutive* sound speed `c_u = √(α/4K₂)`, and the lapse enters only as an O(1e-3) multiplicative modulation of the flux. A 15% change in a 1e-3 effect is a ~1e-4 perturbation — unreachable. **Frozen-lapse μ discrimination on this instrument is ruled out, not merely weak.**

## Result 2 — the constitutive channel splits the prescriptions; retention_1mpc is the observable

κ(s) differs materially mid-transition — κ ≈ {0.33, 0.46, 0.55} for {μ_simple, μ_rar-family, μ_std} — a ~65% stiffness spread injected where the wave physics actually listens. Constitutive-channel results at amp_Z = 2.5 (nonlinear packet), t_end = 306.6 Mpc:

| s_scale | dt | retention μ_std | μ_simple | μ_rar | spread | max drift | spread/drift |
|---|---|---|---|---|---|---|---|
| 1e-2 | 1 | 0.115 | 0.122 | 0.126 | 0.011 | 8.8e-3 | 1.3 |
| 1e-2 | /16 | 0.126 | 0.128 | 0.126 | 0.002 | 9.3e-3 | 0.2 |
| 1e-3 | 1 | 0.145 | 0.127 | 0.124 | 0.022 | 3.0e-2 | 0.7 |
| 1e-3 | /4 | 0.153 | 0.131 | 0.119 | 0.035 | 1.5e-2 | 2.3 |
| 1e-3 | /16 | **0.166** | **0.123** | **0.119** | **0.047** | 1.5e-2 | **3.1 ↑** |
| 1e-4 | 1 | 0.157 | 0.124 | 0.119 | 0.038 | 6.7e-2 | 0.6 |
| 1e-4 | /16 | 0.133 | 0.127 | 0.125 | 0.008 | 9.8e-2 | 0.1 |

- **s_scale = 1e-3 is the discriminating band** — the packet's strain range samples the middle of the κ transition. The μ_std ↔ {μ_simple, μ_rar} retention split is ~4–5 percentage points, *grows* under dt refinement, and already stands ~3× above the conservative drift bound at dt/16. Direction: μ_std's stiffer channel retains ~35% more interior energy than either rival — exactly the A/B split the ruling memo debates.
- **s_scale = 1e-2** barely samples the transition; its raw spread was integrator noise and refines away.
- **s_scale = 1e-4** drives the strain into the degenerate-stiffness regime (κ ∝ s near s→0); drift stays ~1e-1 at accessible dt — needs a semi-implicit constitutive step or a variational energy audit before it can be read.
- The other two candidate observables — drift spectrum (t_half, t_quarter, late slope) and overshoot statistics — carry no signal in either channel.

## The answer

**Retention_1mpc (the wave-energy budget) is the discriminator, through the scalar-channel constitutive law only.** Chyren's first-named candidate is the right one; the drift spectrum and overshoot statistics are silent on μ.

## What the ruling-level measurement still needs

1. **First-principles s_scale.** The discrimination exists at s_scale ≈ 1e-3 and vanishes at 1e-2 — the s_eff ↔ g_φ/a0 map must be derived from the packet amplitude normalization rather than swept. Until it is, the sign and size of the split are demonstrated, not fixed.
2. **Drift closure.** At s_scale = 1e-3 the conservative drift bound plateaus ~1.5e-2 independent of dt — either the shadow-energy offset of the nonlinear leapfrog or an energy term the bookkeeping misses. A semi-implicit constitutive step (or variational audit of e_s) must push it ≥1 decade below the 4.7-point signal before the number is quotable.
3. **Then the ruling run**: the same instrument, three prescriptions, one line in the ledger — `retention_1mpc(μ_std) − retention_1mpc(μ_rar)` at t = 306.6 Mpc — converting MU_STD_VS_SIMPLE_RULING_MEMO_2026-12-20 from judgment to measurement.

## Conventions

Tags `[D]` per the ledger ledger convention (all numbers derived in this instrument's run; nothing measured against external data). Mesh, cosh gate, leapfrog skeleton identical to `o9_nonlinear_cosh_1gyr.py`; only the lapse profile (channel a) or the strain constitutive (channel b) is prescription-dependent. The ruling memo itself is untouched — it still awaits R.W. Yett signature per RULINGS.md R8; this scope supplies the measurement path for whichever option is chosen.
