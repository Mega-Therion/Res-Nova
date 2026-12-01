# Postulate C as a temperature band: the Unruh = de Sitter test (2026-12-01)

**Physical reading of Postulate C.** μ_std = T_Unruh / T_dS, with:
- T_U = ħa / (2π c k_B);
- T_dS = ħH / (2π k_B), the Gibbons–Hawking temperature.

**Test 1: put the transition exactly where the two temperatures are equal.** Then the 2π factors cancel, and the transition lands at a = cH₀.

| H₀ (km/s/Mpc) | cH₀ (m/s²) | cH₀ / a₀ |
|---|---|---|
| 67.4 (Planck) | 6.55e-10 | 5.64 |
| 70.0 | 6.80e-10 | 5.86 |
| 73.0 (SH0ES) | 7.09e-10 | 6.11 |

Here a₀ = 1.1607e-10 m/s² (corpus value).

**Result:** the observed transition sits at a₀ ≈ cH₀/(5.6–6.1), close to cH₀/2π. Simple temperature equality therefore misses by about 2π, and Gap 1 is not closed by equality alone [O]. A transition where the Unruh *frequency* (the temperature without its 2π) meets the de Sitter temperature reproduces the 2π, but that needs a reason.

**Test 2: if a₀ = cH₀/2π exactly, then H₀ = 2π a₀ / c = 75.1 km/s/Mpc.** That is above Planck (67.4) and close to SH0ES (73.0). Galaxy dynamics would then sit on the local, high side of the H₀ tension [O].

**Prediction from the temperature-band picture:** a₀ tracks the cooling universe, a₀(z) = cH(z)/2π. In flat ΛCDM with Ω_m = 0.315:

| z | H(z)/H₀ | a₀(z) (m/s²) |
|---|---|---|
| 0 | 1.00 | 1.16e-10 |
| 1 | 1.79 | 2.08e-10 |
| 2 | 3.03 | 3.52e-10 |
| 3 | 4.57 | 5.30e-10 |

So high-redshift disc galaxies should show the MOND-like transition at larger accelerations, which means less apparent dark matter inside a fixed radius. This is testable against z ≈ 1–2 rotation-curve samples, such as Genzel et al. 2017 and Nestor Shachar et al. 2023.

## High-redshift test, run (RC100: Nestor Shachar et al. 2023, 100 galaxies, z = 0.6–2.5)
**Method.** For each galaxy, solve for the a₀ that reproduces its g_obs under ν_std. Then fit ln a₀ = c + n ln E(z), with and without a turbulence term ln(σ₀/V_c). The temperature-band prediction is n = +1 (a₀ ∝ H(z)).

| Baryon-mass method | N | median a₀/a₀(SPARC) | n (redshift only) | n (plus turbulence) |
|---|---|---|---|---|
| gbar_a | 100 | 1.04 | −0.49 ± 0.36 | −0.43 ± 0.43 |
| gbar_b | 87 | 1.85 | −0.36 ± 0.40 | −0.35 ± 0.46 |

**Result.**
- Inside this sample, a₀ does not grow with H(z). The full-tracking prediction n = 1 is disfavored at 2.9–4.1σ, while a constant a₀ (n = 0) sits within 1.4σ [D].
- The overall high-z level relative to SPARC depends on the baryon-mass method (1.04× or 1.85×), as the corpus's earlier audits found. A partial evolution (0 < n < 1), or a one-time step between z ≈ 0 and z ≈ 1, is still open.
- Turbulence (σ/V) does not rescue n = 1.
- This agrees with the corpus's earlier runs: the 2026-09-17 shape test favoured constancy; the 2026-11-19 run was inconclusive.

**Script:** an inline fit on `02_galaxy_dynamics/highz_a0_method.load_rc100()`, recorded here.
