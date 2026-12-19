# K(Q) Cosh background vs CMB + BAO + SN, and r_C vs SPARC (2026-12-19)

> **CORRECTION (same day, `KQ_CANDIDATE_SPEC` commit):** `mu_inv_mpc`
> dropped a factor 2 — the D5 §1.3 box is w₀ = 3H₀²Ω₀/[2μ²(2−K_B)], so
> μ⁻¹ = √(2w₀(2−K_B)/3H₀²Ω₀). Every μ⁻¹ in this doc and its JSON is low
> by √2: "μ⁻¹ ≈ 1 Mpc" rows are actually **1.41 Mpc**; SZ's point is
> 9.5 kpc (their stated 10 kpc — the correction is validated by it).
> All χ² values, Δχ², w(10⁻⁴), c²_ad, r_C fractions, and every
> qualitative conclusion are **unchanged** — the window simply sits at
> μ⁻¹ ~ 0.8–2.5 Mpc rather than 0.5–1.8. JSONs patched in place.

- **Script:** `kq_aest_background_fit.py`
- **Numbers:** `KQ_AEST_BACKGROUND_FIT.json`
- **Motivation:** `TARGET_D7_COVARIANT_COMPLETION.md` §3 leaves
  K(Q) = −F(0,Q)/2 "a separate, still-unmade modelling decision".
  `TARGET_D5_COSMOLOGICAL_SECTOR.md` §2 adopts SZ's Cosh completion
  K(Q) = −2Λ + 2K₂Z₀²[cosh Z − 1], Z = (Q−Q₀)/Z₀, with exact background
  Z(a) = arcsinh(A/a³), A = 2w₀/r, r = Z₀/Q₀ — and §2.5 item 3 names the
  open tension: SZ's published cosmological fit (w₀ = 1.42×10⁻¹²,
  μ⁻¹ ≈ 10 kpc) and their stated quasistatic requirement
  (μ⁻¹ ≳ 1 Mpc) are not evaluated at the same point. This run evaluates
  both sides of that tension quantitatively.

## What was computed

The φ component occupies the CDM slot of the corpus ln 2 background
(h = 0.68021, Ω_m = 0.30676, ω_b = 0.0224513, Ω_Λ = ln 2 fixed), with
ρ_φ(a) ∝ a⁻³ B(a)/B(1),
B(a) = 1 + rZ − r·tanh(Z/2), Z = arcsinh(2w₀/(r a³)).
Same compressed likelihoods as O3: Planck distance priors +
DESI DR2 BAO + Pantheon+. μ⁻¹ derived from
w₀ = 3H₀²Ω_m / [2μ²(2−K_B)] at K_B = 0.5, Q₀ = 0.1 Mpc⁻¹.

## Part A — background likelihood

Profiled ΛCDM reference (h, Ω_m, ω_b free): χ² = **1421.000** at
h = 0.6840, Ω_m = 0.3018.

Fixed-background grid is nearly flat (|Δχ²| ≲ 0.8 at best-r per w₀ —
the r → small limit kills the deformation). The informative comparison
is **profiled**: letting (h, Ω_m, ω_b) absorb the drift, several AeST
points beat ΛCDM:

| point | w₀ | r | μ⁻¹ [Mpc] | χ² | Δχ² vs ΛCDM |
|---|---|---|---|---|---|
| SZ_fig1 (SZ's own run) | 1.42e-12 | 1e-2 | 0.0067 | 1418.46 | **−2.54** |
| floor_r1e-4 | 3.16e-8 | 1e-4 | 1.00 | 1420.81 | −0.19 |
| floor_r1e-3 | 3.16e-8 | 1e-3 | 1.00 | 1419.29 | −1.71 |
| **floor_r3e-3** | 3.16e-8 | 3e-3 | 1.00 | **1417.70** | **−3.30** |
| floor_r1e-2 | 3.16e-8 | 1e-2 | 1.00 | 1430.63 | **+9.63** |
| mid_w1e-10_r1e-2 | 1e-10 | 1e-2 | 0.056 | 1418.07 | −2.93 |

**The μ⁻¹ ≈ 1 Mpc strip is not excluded — it is mildly preferred.**
At w₀ ≈ 3×10⁻⁸ the allowed band is r ≈ 10⁻³–3×10⁻³; r ≳ 10⁻² at the
floor is excluded (+9.6). The best AeST point (floor_r3e-3) is the
best fit in the entire scan.

## Part B — r_C ~ (r_M μ⁻²)^{1/3} vs R_last, 175 SPARC galaxies

| μ⁻¹ | frac(r_C < R_last) | median r_C/R_last |
|---|---|---|
| 10 kpc (SZ point) | **0.89** | 0.46 |
| 100 kpc | 0.11 | ~2.2 |
| 1 Mpc (corpus floor) | **0.00** | ~10 |

At SZ's published point the oscillatory regime reaches inside the
outermost measured radius of ~89% of the SPARC sample — the quasistatic
MOND solution would be oscillatory across most of the data the fits
use. At μ⁻¹ ≈ 1 Mpc, zero galaxies are affected.

## Reading

- **[D]** The background data and the galaxy-dynamics requirement point
  the same way once both are evaluated: the joint-allowed region is
  w₀ ~ 3×10⁻⁸–10⁻⁷ (μ⁻¹ ~ 1–1.8 Mpc) with r ~ 10⁻³–3×10⁻³. This is the
  first point in (w₀, r) space that is simultaneously background-allowed
  and galaxy-safe — SZ's own Fig-1 point is background-favoured but
  galaxy-hostile, exactly the §2.5 item-3 tension, now quantified.
- **[D]** r ≲ few×10⁻³ at the floor is an upper bound from background
  alone; combined with Part B it becomes the working window for K(Q).
- **[O]** Δχ² ≈ −3.3 for 2 extra shape parameters is suggestive, not
  decisive (~1.8σ). The Cosh deformation is not *required* by these
  data — but nothing in them blocks the region the galaxy side needs.
- **Honesty boundary:** this fixes (w₀, r) phenomenologically. It does
  NOT derive K₂, Q₀, Z₀ separately, does not touch the perturbation
  sector (c_s², M_gap², running λ_s(Q)), and a χ²-consistent (w₀, r) is
  necessary, not sufficient, for K(Q). The dome potential V ∝ −log χ
  and the j_signs Q(t) extension remain gated on the same unmade
  function — this narrows where K(Q)'s minimum-curvature parameters
  can sit, it does not write K(Q).
