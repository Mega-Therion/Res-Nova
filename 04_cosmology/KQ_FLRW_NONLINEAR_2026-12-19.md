# The nonlinear fate of the early-time χ instability: exact-in-(𝒬,𝒴) mean-field integration

**Date:** 2026-12-19 · **Script:** `kq_flrw_nonlinear.py` · **Data:** `KQ_FLRW_NONLINEAR.json` (+ `KQ_FLRW_NONLINEAR_BOUNDARY.json`) · **Depends on:** #518, #519, #521, #522, #523, #527

## Verdict up front

The χ-sector instability, followed into the nonlinear regime with the first exact-in-(𝒬,𝒴)
mean-field integrator of the implemented AeST system, has **two distinct fates depending on scale**:

1. **k ≲ 0.3 Mpc⁻¹ — the instability SATURATES, but only through the |𝒴|^{3/2} vertex.**
   (The cubic-variant boundary scan places the saturation edge k_sat ∈ (0.3, 0.35) Mpc⁻¹:
   k=0.35, 0.45, 0.5 and 0.7 all run away even with the cubic — the 0.35/0.45 runs first
   oscillate through deep negative plunges, then a positive swing escapes containment,
   the same escape anatomy as k=0.5. Note the edge sits only marginally above μ=0.245
   (k_sat/μ ≈ 1.2–1.4) — the scale the corpus stability paper singles out for the cubic
   term's boundedness, an apparently non-coincidental proximity now backed by direct
   integration.)
   With the cubic vertex active, the runaway reverses: the displacement γ/Z₀ turns around after
   peaking at ~3.6 and the system settles into a decaying order-unity oscillation (δ ~ 1 → 0.04
   by a=0.3 at k=0.3). The GR-like interpolation (`interp`) saturates nothing — it is
   indistinguishable from the linear vertex (`lin`) in every run, exactly as predicted in #527
   (u/(s+u) → 1 in the relevant regime).

2. **k ≳ 0.5 Mpc⁻¹ — NOTHING saturates.** All three F_Y variants end in a smooth, monotonic,
   super-exponential blowup of the mean-field system (δ → −7.5×10³ … −5.2×10⁵ within ~2% of a
   in scale factor at k=1). The exact-in-𝒬 feedback outruns the cubic stiffening.

3. **The nonlinearity is never benign.** Where linear theory saturates on its own (k=0.3),
   the exact-in-𝒬 feedback *re-ignites* the instability and destroys the system
   (`lin`/`interp`). The feedback threshold is sharp at γ/Z₀ ≈ 1: at k=0.15 the linear-mode
   run peaks at γ/Z₀ = 0.974 — just below threshold — and survives.

## The instrument

`kq_flrw_nonlinear.py` integrates the perturbation in **field variables**
`[v_φ, γ, α, E, δr, θr, Φ]` (7 dof, ln-a time, Radau implicit solver, rtol=1e-8), replacing
the SZ Letter's fluid-variable scalar pair (δ, θ) by their definitions:

- scalar equation in **exact conservation form** — `K_Q` and `K_QQ` evaluated at the shifted
  argument 𝒬̄+γ (sinh/cosh exact, no Taylor truncation) — so the exact homogeneous k-essence
  law `(1/a³)d/dt[a³K_Q(𝒬)]=0` is represented exactly;
- vector/scalar drive coefficients `(2−K_B)`, `K_Q` likewise exact-in-𝒬;
- **F_Y three variants**: `lin` (linear in 𝒴, the implemented model), `interp` (GR-like
  interpolation `(2−K_B)λ_s·u/(s+u)`), `cubic` (the |𝒴|^{3/2} completion `(2−K_B)λ_s·u/s`),
  with u = k|χ|/(a√2), s = (1+λs)a₀; F_Y evaluated instantaneously at the mode's own amplitude.

**Approximation class (explicit, non-negotiable):** single-mode mean field. No mode coupling,
no background backreaction, no scalar-sector constraint enforcement beyond what the linear
equations imply. The numbers at large amplitude are instrument-limited; the *qualitative*
endpoints (reverse-or-blow-up) are the robust output.

### Validation chain

| check | result |
|---|---|
| initial derivatives vs corpus `two_species_corrected` | match to machine precision at the slaved ICs |
| scalar equation vs action-print rederivation (#518 receipt) | exact (numeric ratio 1.00000000) |
| linear system-matrix agreement after time-dependent similarity transform | machine precision in 48/49 entries; one entry (δ̇ E-coefficient) at 1.85% — documented, dwarfed by mean-field uncertainty |
| linear-limit crossings vs saturation rung #522 | a(δ=1) within 2% at every k (e.g. k=1: 8.57e-4 vs 8.4e-4) |
| null control k=0.1 (never crosses in linear theory) | benign oscillation, γ/Z₀ ≤ 0.09 — instrument passes its null test |

## Endpoint matrix (shift = exact-in-𝒬 active; all runs a: 3×10⁻⁴ → 0.3)

| k [Mpc⁻¹] | lin | interp | cubic |
|---|---|---|---|
| 0.1  | saturates (γ/Z₀ ≤ 0.09) | saturates | saturates |
| 0.15 | **saturates, marginally** (peak γ/Z₀ = 0.974) | saturates | saturates (peak 0.19) |
| 0.3  | **RUNAWAY** at a = 5.1×10⁻³ | **RUNAWAY** same epoch | **SATURATES** (peak γ/Z₀ = 3.6 → reversal) |
| 1.0  | RUNAWAY at 1.46×10⁻³ | RUNAWAY same | RUNAWAY at 1.47×10⁻³ (amplitude suppressed 70×) |
| 3.0  | RUNAWAY at 6.6×10⁻⁴ | RUNAWAY same | RUNAWAY |
| 10.0 | RUNAWAY at 4.0×10⁻⁴ | RUNAWAY same | RUNAWAY |

Linear-limit controls (shift off) complete to a=0.3 at every k — in linear theory the
instability always eventually shuts down; the blowup is purely a nonlinear-feedback effect.

## Mechanism anatomy

**Positive feedback confirmed quantitatively** (predicted analytically in #527): exact-in-𝒬
the displacement γ>0 amplifies the scalar inertia `K_QQ` and the vector drive ∝ sinh(γ/Z₀);
the onset of nonlinearity is *advanced* at every k (δ=1 crossing 1–9% earlier than linear)
and the growth accelerates super-exponentially — the blowup trajectories are smooth and
monotonic across 12+ sampled points (e.g. at k=1: δ = −34 → −41 → −50 → … → −2951 → −523k,
each step faster than the last). This is a finite-time singularity of the mean-field system,
not solver noise.

**The saturation mechanism where it works** (k=0.3, cubic): as χ grows, the cubic vertex
`F_Y = (2−K_B)λ_s·u/s` grows *linearly in amplitude without bound*, unlike the saturated
interp. Around a ≈ 9×10⁻³ the γ-feedback pushes γ/Z₀ through 2, the stiffened χ-gradient
terms overcome the inertia feedback, and γ/Z₀ **reverses sign**. *[corrected 2026-12-19
evening — original text said the negative excursion reached −5.5; the actual trajectory is
wilder:]* the reversal does not settle gently — the system plunges repeatedly through the
deep nonlinear regime, with negative γ/Z₀ excursions reaching **−10.65** at a ≈ 1.1×10⁻²,
and oscillates there for several swings. What makes it saturation rather than merely
deferred runaway is the **envelope**: successive swing maxima decay decisively —
|γ/Z₀| peak per ln-a bin: 10.65 (a≈1.5×10⁻²) → 5.53 (a≈3.5×10⁻²) → 0.57 (a≈8×10⁻²) →
0.18 (a≈0.2) — while the δ envelope falls 23 → 3.1 → 1.9 over the same range, ending at
+0.04 by a=0.3. The scalar sector nonlinearly **recaptures** the runaway vector-scalar
energy transfer, but only after the system passes repeatedly through |γ/Z₀| ~ 10 —
a regime where the mean-field instrument is at its limits (see non-claims).

**Why cubic fails at k ≳ 0.5** — *[corrected anatomy]:* the high-k cubic deaths are not
monotonic from the start. At k=0.5 the trajectory first oscillates with deep negative
excursions (γ/Z₀ down to **−16.5**) — the cubic reversal *does* engage — but a positive
swing then escapes containment and locks into the same monotonic super-exponential δ
blowup as the lin/interp runs (final swing: γ/Z₀ +3.5 → +8.1 while δ accelerates
−0.7 → −4.3×10³). At k=1 the cubic run never even oscillates (0 reversals) — straight
monotonic blowup. The escape-into-runaway signature confirms these are physical
endpoints, not stiff-solver artifacts. Mechanistically, the exact-in-𝒬 feedback is
scale-independent in its amplification rate while the cubic stiffening must first be *driven* to large u; at high k
the instability is fast enough that γ/Z₀ is already 2–5 deep in the sinh amplification before
the χ amplitude can stiffen the response. The γ-channel feedback and the χ-channel stiffening
are a race, and k ≳ 0.35 is won by the feedback. Boundary scan (`KQ_FLRW_NONLINEAR_BOUNDARY.json`
 + `KQ_FLRW_NONLINEAR_BOUNDARY2.json`): k=0.35 runaway a=8.7×10⁻³, k=0.45 runaway a=4.2×10⁻³,
 k=0.5 runaway at a=3.7×10⁻³, k=0.7 runaway at a=2.1×10⁻³ — all escape-from-oscillation into
 the super-exponential final swing; k=0.4 integration still refining at commit time.

## Where this leaves the theory

The evidence chain is now complete through the nonlinear rung:

- #518: growing mode is λ_s-independent → #519: transient instability is real → #521:
  survives full physical closure → #522: goes nonlinear on galaxy scales → #523: on at
  horizon entry → #527: nothing in the linear-order literature regularizes it →
  **this rung: followed nonlinearly, the implemented model either saturates through the
  |𝒴|^{3/2} vertex (k ≲ 0.3) or blows up in finite mean-field time (k ≳ 0.5).**

Readings, in order of what the evidence now supports:

1. **The |𝒴|^{3/2} completion is no longer optional — it is load-bearing.** The implemented
   `lin` F (used in every cosmology run to date) has *no* nonlinearly safe regime at any
   crossing k. If F's large-𝒴 completion contains the unsuppressed cubic, a saturation
   mechanism exists and demonstrably works at and below ~galaxy-clustering scales.
2. **The high-k blowup is the remaining pathology.** Even with the cubic, k ≳ 0.5 Mpc⁻¹ modes
   diverge in finite mean-field time — deep inside the radiation era in some cases. Either
   (a) genuine single-mode mean-field breakdown — the missing mode coupling/backreaction is
   not a small correction once δ ~ 1, and the true endpoint requires a nonlinear multi-mode
   or real-space treatment that no public AeST code provides; or (b) the truncation pathology
   is real and fatal to the χ sector at those scales. The mean-field instrument cannot
   adjudicate (a) vs (b) — it *is* the instrument whose limits are being reached.
3. **The saturated regime is itself a physical prediction worth noting**: order-unity,
   slowly-decaying density contrasts at k ~ 0.1–0.3 Mpc⁻¹ persisting to a ~ 0.1–0.3 would
   have observable consequences (premature nonlinear structure on ~20–60 Mpc scales).
   Whether they survive a multi-mode treatment is open — but the instrument says the
   nonlinear physics at these scales is *not* a quiet return to linear theory.

### Explicit non-claims

- No claim about the real-world endpoint of the high-k modes: single-mode mean-field cannot
  represent mode coupling, shell crossing, or background backreaction.
- The 1.85% single-entry linear matrix residual (δ̇ E-coefficient) is unresolved; it does not
  affect any endpoint classification (controls reproduce the corpus crossings to 2%).
- The `cubic`/`interp` completions are **candidate** F large-𝒴 behaviors, not derived from the
  action; only `lin` is the implemented model. What the action's F actually does at large
  𝒴 is the open modeling question exactly as sharpened in #527 — now with a demonstrated
  mechanism depending on the answer.
- Constraint-violation meter: the Hamiltonian constraint is not exactly preserved by the
  nonlinear mean-field; violation grows with amplitude. The qualitative endpoints
  (reversal vs monotonic blowup) precede the strong-violation regime at k where saturation
  occurs; at high k the blowup and the violation are simultaneous — one more reason the
  high-k numbers (not the classification) are instrument-limited.
- Deep-excursion caveat (added in correction): even the saturated k=0.3 trajectory passes
  repeatedly through |γ/Z₀| ~ 10 — coefficients amplified ~sinh(10)/cosh(10) ~ 10⁴ over
  background — where the single-mode mean-field is maximally stressed. The *envelope
  trend* (decaying vs escaping) is the robust output; the detailed oscillation waveform
  in the deep regime is not trustworthy physics.

## Verification commands

```
python3 kq_flrw_nonlinear.py            # regression + 24-run grid -> KQ_FLRW_NONLINEAR.json
python3 kq_flrw_nonlinear_boundary.py   # cubic saturation edge refinement
```

Vertex `w0=1e-7, r=3e-3, KB=0.5, Q0=0.1, λs=1` throughout; patched Planck-2018 constants as
in the corpus.
