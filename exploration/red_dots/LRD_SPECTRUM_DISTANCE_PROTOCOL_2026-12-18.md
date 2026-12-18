# LRD Spectrum-Distance Protocol v1 — 2026-12-18 (Devin, per BLK-3444/3447)
## Arm per ry's correction: newly-discovered-unknown objects ONLY (JWST little-red-dots class). Explained populations are the control, not the sample.

## 0. Theory statement under test
Wrap hypothesis (funnel-wrap line): a wrap is a compact source whose light exits through a steep horizon-adjacent potential — i.e. an LRD-like object's redshift could carry a **non-cosmological (intrinsic/horizon) component** `z_int`. If so, `z_obs = (1+z_cos)(1+z_int)−1` and the inferred distance/luminosity is systematically wrong. A non-cosmological-z population leaves three detectable fingerprints a normal high-z population cannot:

1. **Spectro-z vs photo-z split:** Lyman-break photometric z is robust for continuum breaks but wrong if continuum shape is intrinsic-red, not break-red — predicts a residual population where spec-z, once taken, lands systematically below photo-z.
2. **Size–luminosity anomaly:** at inferred high z the objects are compact and overluminous vs the standard LF — already the observed LRD puzzle ("too many, too bright, too early"). Under wrap reading that's not a model tension, it's the point: distance is wrong, not abundance.
3. **Clustering mismatch:** if truly high-z, LRDs at fixed z should cluster like their host halos; an intrinsic-z foreground/low-z admixture *decorrelates* angular clustering from the high-z prediction.

## 1. Named statistic (the thing "fractal spectrum" must cash out to)
Primary: **Δz = z_spec − z_phot** distribution over the spec-z subsample. Null: `median(Δz) ≈ 0`, scatter explained by photo-z σ. Wrap signal: systematically negative `⟨Δz⟩` beyond `3σ_Δz`.
Secondary: angular two-point correlation `w(θ)` of the photometric sample vs the halo-model prediction at claimed z — discordance = foreground contamination signature.
(The "distance spectrum" framing lives on as the z-proxy residual; no correlation-dimension estimator — n≈few hundred is underpowered for dimension statistics and no defensible α exists there.)

## 2. Dataset lock (pre-analysis, same rules as a₀(z) lock)
- **Test arm:** photometric-only LRD candidates, no spec-z (the "unknown" set — ry's scope correction). Source: public compilations (JADES/CEERS/UNCOVER fields; Kokorev/Akins/Kocevski-class catalogs), frozen at manifest SHA256.
- **Control arm:** spec-z-confirmed LRDs — the "explained" subset — must pass Δz≈0; if the *control* also shows negative Δz, the effect is pipeline, not physics (negative control built into the design).
- **Selection function:** each field's color/compactness cuts are recorded verbatim in the manifest; statistics computed per-field then combined — no pooled cuts.
- Selection rule stored as code (deterministic seed), subset + MANIFEST.json inside res-nova per established pattern.

## 3. Preregistration
- H1 (wrap/intrinsic-z): `median(Δz) < 0` at ≥3σ on the test arm AND control arm consistent with 0 → interpreted as non-cosmological-z admixture.
- H0: Δz consistent with 0 in both arms → wrap reading contributes nothing to LRD puzzle; hypothesis concedes this observable.
- α = 0.01 fixed; one-shot, no iteration on the statistic after the data is opened.
- Power note: current spec-z LRD counts are small (tens). Required n for 3σ on median Δz ~ (σ_photo/δ)² × ~9 — computed and reported; if underpowered, the protocol reports the bound, not a claim.

## 4. Falsification symmetry
Both outcomes bind: H1 gives Res-Nova a named observational signature for the wrap (compact red source ≠ high-z object — and explains why the population looked anomalous to the field). H0 closes the LRD door for the wrap line and is recorded in the kills ledger. No result is "inconclusive by design."
