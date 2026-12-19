# K(Q) candidate spec — Cosh pinned to the triple-checked window (2026-12-19)

- **Script:** `kq_candidate_spec.py`
- **Numbers:** `KQ_CANDIDATE_SPEC.json`
- **Correction carried:** μ⁻¹ values here use the restored factor 2
  (D5 §1.3: w₀ = 3H₀²Ω₀/[2μ²(2−K_B)]). SZ's point now gives 9.5 kpc ≈
  their stated 10 kpc — the fix is validated by the source.

## The candidate

$$\mathcal{K}(\mathcal{Q})=-2\Lambda+2\mathcal{K}_2\mathcal{Z}_0^2
\left[\cosh\!\frac{\mathcal{Q}-\mathcal{Q}_0}{\mathcal{Z}_0}-1\right]$$

| parameter | value | fixed by |
|---|---|---|
| K_B | 0.5 | corpus working point (= SZ Fig.1) |
| Q₀ | 0.1 Mpc⁻¹ | SZ Fig.1 / corpus convention |
| μ⁻¹ | 0.80–2.52 Mpc across window | background+galaxy+perturbation triple check |
| K₂ = μ²(2−K_B)/(2Q₀²) | **11.8–118** | μ (above) |
| Z₀ = r·Q₀ | 1×10⁻⁴–3×10⁻⁴ Mpc⁻¹ | r ∈ [10⁻³, 3×10⁻³] |
| Λ | Ω_Λ = ln 2 via background matching | E(z) held ol fixed |

**The K₂ = 75 coincidence.** The corpus working point used for the
j_signs and dome lanes (K_B = ½, λ_s = 1, K₂ = 75) corresponds to
μ = 1 Mpc⁻¹, w₀ = 1.58×10⁻⁸ — dead center of the triple-checked
window (interpolating between floor_r3e-3 at Δχ² = −3.30 and
w1e-7_r3e-3 at −3.18). The parameters the Hood work already assumed
are the ones the cosmology now selects.

## Derivative structure (what K(Q) actually is along the background)

K_𝒬 = 2K₂Z₀ sinh Z,  K_𝒬𝒬 = 2K₂ cosh Z,  Z(a) = arcsinh(2w₀/(ra³))

| vertex | μ⁻¹ | K₂ | Z(1) today | K_𝒬𝒬(1) | K_𝒬𝒬(10⁻⁴) |
|---|---|---|---|---|---|
| floor_r1e-3 | 1.41 | 37.5 | 6.3e-5 | 74.9 | 4.7e9 |
| floor_r3e-3 | 1.41 | 37.5 | 2.1e-5 | 74.9 | 1.6e9 |
| w1e-8_r3e-3 | 0.80 | 118.4 | 6.7e-6 | 236.9 | 1.6e9 |
| w1e-7_r3e-3 | 2.52 | 11.8 | 6.7e-5 | 23.7 | 1.6e9 |
| SZ_fig1 ref | 0.0095 | 8.3e5 | 2.8e-10 | 1.7e6 | 4.7e8 |

Today the field sits at Z ~ 10⁻⁵–10⁻⁶ — deep inside the quadratic
minimum (a* < 1 condition satisfied). At recombination Z ~ 17 — deep
in the cosh/ghost-condensate regime where K_𝒬𝒬 ~ e^Z/2·K₂ is enormous.
That growth IS the mechanism that caps c²_ad and w (D5 §2.3).

## What this supplies to each gated debt

**j_signs Q(t) ≠ 0 — partially, and it changes the answer's regime.**
The minimal completion used J(Q²) + (k₂/2)Q² with symbolic k₂. The
real K(Q) expands near Q₀ as K₂(Q−Q₀)² + K₂(Q−Q₀)⁴/(12Z₀²) + …, so the
effective quadratic coefficient is k₂_eff = K_𝒬𝒬(Q₀) = 2K₂ — now a
number, not a symbol: **k₂_eff ∈ [24, 237]** across the window (75 at
the K₂ = 75 working point). BUT the quartic correction equals the
quadratic at δQ = √12·Z₀ ≈ 3.5×10⁻⁴–10⁻³ Mpc⁻¹ — three orders of
magnitude below Q₀. Any Q(t) oscillation of macroscopic amplitude is
deep in the cosh regime (anharmonicity ratio ~10³–10⁵ at δQ = Q₀), so
the parametric-resonance result from the minimal completion does
**not** carry over quantitatively. The Floogie problem is now
well-defined — V_eff(Q) = K(Q) − K(Q₀) is known — but must be rerun.
**[D] for the map, [O] for the rerun.**

**Dome V(χ) ∝ −log χ — not supplied, honestly.** K(Q) is the
cosmological (𝒬-slice) free function; the dome potential lives in the
chiral-band/metric sector. Nothing in K(Q) produces or constrains
V(χ). The only bridge is interpretive: if the 92.74 GeV "drift Higgs"
middle station is an excitation of the φ field above Q₀, its mass
scale is set by K_𝒬𝒬 — but converting a Mpc⁻¹ curvature to GeV needs
the UV completion the corpus doesn't have. **[O], not forced.**

**Return-stroke operator R — unblocked in principle.** R's Q-dependence
was gated on K(Q) being defined; it now is. Constructing R is engine
(The-Hood) work, not res-nova — the candidate spec is the input it
needed.

## What stays open

- K₂, Q₀, Z₀ are pinned only *jointly* through (μ, w₀, r): the window
  gives K₂ ∈ [11.8, 118] and Z₀ ∈ [10⁻⁴, 3×10⁻⁴] but not a point.
  A finer (w₀, r) scan or a perturbation-sector fit (c_s², M_gap²)
  would sharpen it.
- Λ's absolute value in Mpc⁻² is not computed — fixed by the ln2
  background the likelihood already enforced.
- The 𝒴-sector free function 𝒥(𝒴) is untouched — K(Q) is one slice of
  𝓕(𝒴, 𝒬); MOND lives in the other.
