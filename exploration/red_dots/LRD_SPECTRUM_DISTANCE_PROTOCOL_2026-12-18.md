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

## 5. First run — result (2026-12-18, exploratory pass on the control arm)

**Dataset:** lrd-zoo merged compilation @ `15c43b02` (6631 unique objects, 10,429 paper-rows, z_type flagged). Crossmatch 0.5″; 193 objects carry both spec-z and phot-z. Manifest + subset frozen in `MANIFEST.json` / `dz_pairs.json`.

**Control arm fired:** `median(Δz) = −0.170 ± 0.080` (2.1σ), 68.9% negative, n=193. Per §3 protocol logic a nonzero control arm = pipeline systematic, not physics — and −0.17 is exactly the direction and magnitude of the *known* LRD photo-z bias (V-shaped SEDs push photometric z high vs spectroscopic). The statistic is contaminated by the very systematic it was meant to expose.

**Protocol flaw found by running it (this is why you run the control):** Δz requires spec-z — but the test arm is phot-only *by scope*. The primary statistic can never be evaluated on the objects it was designed to test. v1's primary leg was structurally dead; the control arm did its job by revealing it cheaply.

**v2 revision (filed, not yet executed):**
- Primary statistic becomes **N(z) shape discordance** — phot-only arm's z_phot distribution vs the spec-confirmed arm's, both propagated through each field's selection function; plus the clustering leg (unchanged, spec-free).
- Secondary: recompute Δz on spec-confirmed objects *per field/per photo-z method* to map the systematic — a bias model is required before any residual can be attributed anywhere.
- Honest bound for the record: LRD Δz data constrain the wrap-z interpretation *weakly at best* via this statistic; wrap is neither confirmed nor excluded. This outcome is logged as a bound per §4's power clause, not a claim.

## 6. v2 execution — N(z) arm result (2026-12-18)

LRD-filtered sample (paper `sample_is_lrd` or row `lrd` flag): 4,371 phot-only / 140 spec-confirmed objects.

- Full-sample KS(confirmed vs phot-only z_phot): D=0.781, p≈1e-73 — dominated by spectroscopic targeting bias (spectroscopy preferentially confirms bright high-z candidates); not interpretable as physics.
- **z≥4 subsample (selection-matched): n_conf=134, n_po=803; KS D=0.310, p=2.9e-10; medians 5.66 (confirmed) vs 7.24 (phot-only).**
- Direction: the unknown arm sits at *higher* apparent z — opposite the wrap/intrinsic-z prediction of a foreground (lower-z) admixture. The excess is internally consistent with the control-arm Δz<0 finding: unconfirmed high-z candidates are enriched in photo-z catastrophes, the same systematic from the other side.
- Clustering leg: not executed — raw pair counts without per-field random catalogs and footprint masks are uninterpretable (fields are disjoint patches). Deferred until a proper randoms build; recorded, not faked.
- **Verdict:** no support for a wrap-z admixture; phot-only population reads as genuinely distant. Bound: any intrinsic-z component cannot dominate the phot-only sample (would pull the z≥4 median *down*, observed up). Wrap LRD interpretation weakened; logged as bound toward kill unless a spec-free fingerprint survives.

## 7. Clustering leg — executed crudely, qualitative bound only

Per-field angular `w(θ)` vs bounding-box randoms (KD-tree, 10× randoms, seed frozen). Interpretable fields (UDS, EGS, COSMOS, EDF-*, GOODS-S, CEERS): `w ≈ 0.5–10` at small scales — **LRDs cluster like a distant population; no field shows the near-zero clustering a foreground/wrap admixture would imprint on its dominant component.** Garbage bins on wide-field rows (SDSS, perger2025, baccus2026 — multi-patch pointings make bounding-box randoms meaningless) discarded.
Caveat stands: bounding-box randoms ignore real footprint masks/depth — qualitative bound only. Combined with §6: **wrap-z is now bound on both arms; the LRD channel is effectively closed for the funnel-wrap line** pending a spec-free fingerprint nobody has named.

## 8. External literature check (2026-12-18, two independent reviews via NSN digests)
- **Pacucci & Cappellari — DCBH scenario**: simulated direct-collapse-BH SED + ordinary dust reproduces the LRD V-shape without starlight; dense gas explains the X-ray null. Explains LRD properties *within standard physics*.
- **Cook/Kokorev — BH* (dense cocoon) spectrum (GLIMPSE 17775)**: five independent dense-gas signatures in one 40-feature NIRSpec spectrum — scattered broad-line wings, strong He, O fluorescence, Fe pattern, blue drop-off. Community direction is converging on LRDs = distant growing SMBHs in cocoons.
- **Bearing:** both results agree with our §6/§7 bound — LRDs are genuinely distant objects. The field's open question is now *growth speed*, not distance; wrap-z is doubly disfavored (data direction + Occam: standard models explain the anomalies). LRD channel recorded CLOSED for the wrap line.
