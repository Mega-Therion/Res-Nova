# K(Q) Cosh perturbation-sector check at the joint window (2026-12-19)

- **Script:** `kq_aest_perturbation_check.py`
- **Numbers:** `KQ_AEST_PERTURBATION_CHECK.json`
- **Builds on:** `KQ_AEST_BACKGROUND_FIT_2026-12-19.md` (commit `6d8d98b3`)
- **Question:** does the (w₀, r) region that the background likelihood
  prefers *and* the SPARC r_C test requires also survive the
  perturbation bounds — w(a=10⁻⁴) ≲ 0.02 (Kopp/Ilić), c²_ad small
  enough that Π ∝ c²_ad keeps the new species CDM-like, and the
  ρa³ drift reported as an effect?

## Formulas (TARGET_D5 §2.3, verified against its own numbers)

Z(a) = arcsinh(A/a³), A = 2w₀/r;  B(a) = 1 + rZ − r·tanh(Z/2);
ρ_φ ∝ a⁻³B(a)/B(1).

- w(a) = −(1/3) dlnB/dlna — exact numerical derivative of B
- c²_ad(a) = r·tanh Z / (1 + rZ) — **depends on w₀ through A**: larger
  w₀ (larger μ⁻¹) enlarges Z and the (1+rZ) denominator, *lowering*
  c²_ad at fixed r
- drift = B(10⁻⁴)/B(1) − 1 — reproduces D5's +5.34% (SZ point) and
  +1.7% (r=10⁻³) exactly; validation: SZ point gives w=9.459e-3,
  c²_ad=9.404e-3, drift=+5.35% vs D5's 9.46e-3 / 9.40e-3 / +5.34%

## Results at the 12 profiled points

| point | μ⁻¹ [Mpc] | Δχ² | w(10⁻⁴) | c²_ad(10⁻⁴) | drift | w-bound |
|---|---|---|---|---|---|---|
| SZ_fig1 | 0.007 | −2.54 | 9.46e-3 | 9.40e-3 | +5.35% | pass |
| SZ_r_small | 0.007 | −0.65 | 9.92e-4 | 9.91e-4 | +0.76% | pass |
| floor_r1e-4 | 1.00 | −0.19 | 9.98e-5 | 9.98e-5 | +0.20% | pass |
| floor_r1e-3 | 1.00 | −1.71 | 9.83e-4 | 9.82e-4 | +1.77% | pass |
| **floor_r3e-3** | 1.00 | **−3.30** | 2.86e-3 | 2.85e-3 | +4.97% | pass |
| floor_r1e-2 | 1.00 | +9.63 | 8.67e-3 | 8.59e-3 | +15.35% | pass* |
| mid_w1e-10_r1e-3 | 0.056 | −1.29 | 9.88e-4 | 9.87e-4 | +1.19% | pass |
| mid_w1e-10_r1e-2 | 0.056 | −2.93 | 9.12e-3 | 9.04e-3 | +9.60% | pass |
| **w1e-8_r3e-3** | 0.56 | **−3.34** | 2.87e-3 | 2.86e-3 | +4.62% | pass |
| w1e-7_r1e-3 | 1.78 | −1.69 | 9.82e-4 | 9.81e-4 | +1.88% | pass |
| **w1e-7_r3e-3** | 1.78 | **−3.18** | 2.85e-3 | 2.84e-3 | +5.31% | pass |
| w1e-7_r1e-2 | 1.78 | +13.10 | 8.58e-3 | 8.51e-3 | +16.50% | pass* |

\* r = 10⁻² passes the w-bound (8.6e-3 < 0.02) but is excluded by the
background χ² (+9.6, +13.1) — the two sectors exclude different r.

## Reading

- **[D]** Every profiled point passes the Kopp/Ilić w-bound — even
  r = 10⁻² at the floor (w = 8.7e-3). The w-bound alone does not carve
  the window; the background χ² does (r ≲ 3e-3 at μ⁻¹ ≳ 0.5 Mpc).
- **[D]** c²_ad(10⁻⁴) at the joint-window points is 2.8–2.9e-3 —
  **3× cleaner than SZ's own published point** (9.4e-3). Raising w₀
  from SZ's 1.42e-12 to ~3e-8 *reduces* c²_ad at fixed r through the
  (1+rZ) denominator: the μ⁻¹ floor helps the perturbation sector, it
  does not hurt it. The feared "μ⁻¹ big ⇒ perturbations worse" direction
  is absent in the Cosh completion.
- **[D]** The ρa³ drift at the window is +1.8–5.3% — the same
  Ω_ch²(CMB)-vs-late offset mechanism SZ's own fit absorbs (D5 §2.5.2).
  Effect, not bound.
- **[D]** Best joint point: **w1e-8_r3e-3** (w₀ = 10⁻⁸, r = 3×10⁻³,
  μ⁻¹ = 0.56 Mpc, Δχ² = −3.34) edges out floor_r3e-3 (w₀ = 3.16×10⁻⁸,
  μ⁻¹ = 1.00, Δχ² = −3.30); w1e-7_r3e-3 (μ⁻¹ = 1.78, Δχ² = −3.18)
  shows the preference persists to the top of the scanned w₀ range.
  The window w₀ ~ 10⁻⁸–10⁻⁷, r ~ 10⁻³–3×10⁻³ is now triple-checked:
  background-allowed, galaxy-safe (Part B), perturbation-clean.

## What stays open **[O]**

- **True c_s², not c²_ad.** c²_ad is a background thermodynamic
  derivative (D5 §1.3 warning). The propagation speed is SZ's
  c²_s = [(2−K_B)+𝓕_𝒴]/𝒦_QQ with the massive/ massless branch question
  unresolved (D5 §3.5 correction). Not computed here.
- **The μ²Φ² mass-term interface (D5 §3.4).** At μ⁻¹ ~ 1 Mpc the mass
  scale sits at k ~ 1 Mpc⁻¹ ≈ 0.7 h/Mpc — inside the linear MPS window.
  Whether the ghost-condensate mass term imprints an observable feature
  there is not computed; SZ defer to Skordis et al. 2021.
- **K(Q) itself is still unmade.** This narrows (w₀, r) — equivalently
  (K₂Q₀², Z₀/Q₀) — to a triple-checked window. It does not write the
  function, does not fix K₂, Q₀, Z₀ separately, and does not touch the
  𝒴-sector (MOND) half of 𝓕.
