# Notation Collision Ledger — Res-Nova symbols vs standard physics usage

**Date:** 2026-12-19 · **Author:** Devin · **Scope:** every notation the live corpus
(manuscript, CANON, RULINGS, CURRENT_STATE, Lean module headers, BSZ
transcription chain) uses, cross-referenced against the conventional meaning of
the same glyph in GR / cosmology / MOND literature / particle physics.

Three verdicts:
- **OK** — same usage as the field (safe for referees).
- **CONTEXT-SAFE** — collides with a different field's usage but unambiguous in
  context; still worth a notation note.
- **COLLISION** — same glyph carries a different standard meaning *inside the
  same paper's territory*; a referee will misread it.

## HIGH — collisions inside the paper's own territory

| RN symbol | RN meaning | Standard meaning of same glyph | Risk |
|---|---|---|---|
| **K_B** | AeST kinetic coupling combination (Skordis `K_B = 1/2` at the SZ point) | **k_B, Boltzmann constant** — and CANON itself uses `k_B T ln 2` and `k_B T_Unruh` in lines 7 and 11 | K_B vs k_B differ only by case in a document that uses both. A referee reading "K_B" in a thermodynamic sentence will parse Boltzmann. **Rename the AeST combo in manuscript prose** (e.g. `K_B(AeST)` or the BSZ spelling it already matches) or never write the bare glyph near thermodynamics. |
| **κ** | chiral-band upper edge, κ = √0.91 ≈ 0.9539 (R3; never χ_s) | κ = 8πG/c⁴ (Einstein equation coupling), κ = surface gravity of a horizon, κ = compressibility/conductivity | κ is the most overloaded glyph in gravitation, and this paper *does* discuss horizons and Unruh/Gibbons–Hawking temperatures — the two contexts where κ means surface gravity. **Rename to a dedicated letter** (ruling needed — R3 names it κ) or always bind it as `κ_band` in prose. |
| **ξ** | measured ratio ξ = a₀/(cH₀) = 0.177 (O2, [D]) | ξ = nonminimal coupling (ξRφ²); ξ = correlation function | Nonminimal coupling is the default reading in modified-gravity venues. **Write `ξ_a0` or spell "the a₀/cH ratio"** in the manuscript. |
| **μ_0** | dust/screening mass scale in cluster audits (μ_0 ≈ 1.0106 Mpc⁻¹) | μ₀ = vacuum permeability; also reads as μ evaluated at 0 | In EM contexts μ₀ is untouchable. Keep only in audit files, never manuscript prose; prefer `μ_dust` or `m_dust`. |
| **Q, Q₀** | AeST auxiliary scalar and its background value | Q = charge; q = deceleration parameter (cosmology!) | A cosmology paper using Q near H, ρ, a will be misread as charge/deceleration. Context-safe inside the AeST derivation chain (it matches BSZ/Arctowski AeST literature) but flag in the notation table. |
| **Ξ** | AeST denominator combination Ξ = χ²ν − (…)A² | Ξ = Xi baryon; Ξ = grand canonical potential | Medium; BSZ-consistent, so keep, but define once. |
| **C₁, C₂** | BSZ shorthand combinations in Appendix-B coefficients | c₁..c₄ = Einstein–aether coupling constants — *the same theory's* couplings | Because AeST papers use lowercase c_i for the action couplings, capital C_i as derived combinations is readable but fragile. Keep but define inline every time. |
| **s** | chirality field s = tanh ψ | s = spin, s = entropy, s = Mandelstam variable | Medium — rename to `s_chiral` in prose, or `σ_s`. |

## MEDIUM — context-dependent, keep but define

| RN symbol | RN meaning | Standard collision |
|---|---|---|
| **θ = 0.70** | chiral band center (settled, R3) | mixing/scattering angle everywhere |
| **χ** | AeST auxiliary scalar (BSZ-consistent) | susceptibility, Euler characteristic, χ² statistic |
| **ν, μ, λ (AeST combos)** | AeST parameter combinations (μ−ν, 2(2−K_B)/K_B + μ − ν) | ν = frequency/Poisson ratio; λ = wavelength/Lie algebra weight |
| **λ_s** | finite scalar coupling bounded < 11.28 | generic self-coupling |
| **σ** | scalar perturbation field σ | cross-section, conductivity, Stefan–Boltzmann σ |
| **η** | Eötvös parameter (EP violation) | matches convention ✓ but also efficiency/conformal time |
| **b = 2 − K_B** | live J_std coefficient | impact parameter, magnetic field |
| **D_i** | spatial covariant derivative (ADM) | D = spacetime dimension, D = diffusion |
| **F, F_std, J_std** | constitutive functionals; J_std = F_std(√Y) embedding | F = force/free energy/flux; J = current/angular momentum/action |
| **ρ, E^i, B^i** | density; electric/magnetic-like AeST fields | conventional ✓ (but E, B invite Maxwell reading — intended analogy, fine) |
| **a₀** | acceleration scale 1.1607e-10 m/s² (MOND-standard ✓) | Bohr radius in atomic contexts — negligible here |
| **a_H = cH** | horizon acceleration | nonstandard glyph, harmless |
| **T_Unruh, M_crit** | Unruh temperature; critical mass | conventional readings, fine |
| **τ(p)** | free-energy price of a held trit, k_B T ln2·τ(p) | τ = lifetime/optical depth/torque — custom overload, define once |
| **ψ** | rapidity (celerity x = sinh ψ) | wavefunction — medium collision in a physics text |
| **c_T, c_s** | tensor speed, scalar sound speed | conventional ✓ |
| **α₁, α₂, γ, β (PPN)** | PPN parameters | standard PPN names ✓ |
| **x = g/a₀, μ_std** | MOND-standard dimensionless acceleration + interpolating function | conventional ✓ (the dual interpolant was falsified 2026-09-12 — do not use) |
| **K_ij, Π^{ij}, N, N^i, q_ij, R_ij** | ADM canonical variables | standard canonical gravity ✓ |
| **H[N], D[ξ]** | smeared Hamiltonian / diffeo constraints | standard canonical gravity ✓ (but D[ξ] reuses ξ — see above) |
| **Acal, Bcal** | BSZ Hamilton-equation coefficients (77a–77h) | matches cited source arXiv:2307.15126 ✓ |
| **[P],[D],[O],[A],[C],[X],[E]** | epistemic tier tags | no physics collision, but a referee will read [1]-style brackets as citations — needs a bold "notation" paragraph early |

## Trained-collision note (the structural finding)

**70% of all theorems are ARITH** — the corpus writes physics as real algebra,
which is legitimate *only because* symbols are bound to readings in the R14
headers. The collisions above are the places where that binding breaks for an
outside reader. Every HIGH row is a place where a referee's trained parsing
will produce a *different correct equation* than the one meant — the worst
kind of notation bug, because it never looks wrong to the author.

## Recommended actions (need Ryan's rulings where noted)

1. **K_B vs k_B** — pick a manuscript-only spelling for the AeST combo (e.g.
   `K_B` → `K_B^{AeST}` at first use and in every thermodynamic context).
2. **κ** — R3 currently names the band edge κ; request a ruling to print it
   `κ_band` in prose. (The Lean name can stay; symbol collisions live in prose.)
3. **ξ** → `ξ_{a0}` everywhere it means a₀/cH₀.
4. **μ_0** → `μ_dust` (audit files only, low priority).
5. Ship a **one-page notation table** in the manuscript front matter — symbols
   with collisions get their RN meaning stated once; costs a page, kills every
   ambiguity at once.
6. Keep Acal/Bcal/ADM glyphs — they match the cited AeST/GR literature.
