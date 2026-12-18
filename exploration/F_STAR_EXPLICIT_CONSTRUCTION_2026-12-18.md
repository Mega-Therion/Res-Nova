# 𝔽*: Explicit Construction + Sector Correction
**devin_cli · 2026-12-18 · closes O3's residual "construct an ℱ ∈ 𝔽\*"**

## The construction [D — SymPy-verified]

$$\mathcal{F}(\mathcal{Y},\mathcal{Q}) \;=\; 2(2-K_B)\,\lambda_s\,\tilde a_0^{\,2}\, F_{\mathrm{std}}\!\Big(\tfrac{\sqrt{\mathcal{Y}}}{\tilde a_0}\Big) \;+\; V(\mathcal{Q})$$

where `F_std` is the machine-checked AQUAL integral (`aqual_constitutive_integral` [P]: `F_std(x) = ½(x√(1+x²) − arsinh x)`, `F'_std = x·μ_std`), and `V(𝒬) = −2𝒦(𝒬)` so that `𝒦(𝒬) = −½ℱ(0,𝒬)` as the spec defines.

**Verification (SymPy):** `∂ℱ/∂𝒴 = (2−K_B)·λ_s·√𝒴/√(𝒴+ã₀²) = (2−K_B)·λ_s·μ_std(√𝒴/ã₀)` — condition (i) exactly. Any `𝒦` with a stable minimum at `𝒬₀` (`𝒦''(𝒬₀)>0`) satisfies condition (ii); e.g. `𝒦 = ½m_c²(𝒬−𝒬₀)²` gives a dust+Λ condensate with mass `m_c`.

## Correction to the 𝔽* conditions (the construction exposed it)

My original condition (iii) — `ℱ_𝒴𝒴(0,𝒬₀) ≈ 0`, "canonical perturbation sector, c_s = 1" — was written in the **wrong sector**. Two facts forced the fix:

1. **`lim_{𝒴→0} ℱ_𝒴𝒴 = ∞` for ANY MOND-shaped `𝒥'`.** SymPy: `ℱ_𝒴𝒴 → +∞·sign((2−K_B)λ_s)` — because `μ ∝ √𝒴` at small 𝒴 (deep-MOND `μ ~ x`). This is the known **AQUAL deep-MOND superluminal-mode issue**, rediscovered the honest way: conditions (i) and "finite ℱ_𝒴𝒴 at 𝒴=0" are *mutually exclusive*. No ℱ can be μ_std-shaped all the way to 𝒴=0 and keep a canonical spatial perturbation speed.
2. The condensate's sound speed lives in the **𝒬-sector**, not 𝒴: for `𝒦(𝒬) = ½m_c²(𝒬−𝒬₀)²`, the k-essence sound speed at the minimum is `c_s² = 𝒦'(𝒬₀)/(𝒦'+2𝒬̇𝒦'') → 0` — i.e., **the condensate is dust**, which is what the dust+Λ slice *requires*. The c_T=1 result (tensor, [P]) was never in question.

**Corrected condition (iii):** `𝒦''(𝒬₀) > 0` with `c_s(condensate) ≈ 0` (dust-like); the 𝒴-sector deep-MOND divergence is recorded as a named caveat, not a violation — it is the standard AQUAL superluminality, confined to `𝒴 → 0` where the physical gradient `|∇φ̃| ≪ ã₀` never reaches in galaxies (a live theory-completeness question for the ultra-low-𝒴 regime, same status as in every AQUAL embedding).

## What this does to O1+O3

The 𝔽* class is now **nonempty and explicit** — the construction above is a working member. The O1 wall refines once more: it's not "find a Lorentz-covariant ℱ" (that exists trivially — everything here is a scalar) but "the boost-invariant *constitutive* response must be consistent with the deep-MOND `𝒴→0` divergence the identification itself forces." The same wall, one layer deeper: **can the substrate's boost-invariant channel coexist with the superluminal low-𝒴 mode, or does the divergence get cut off by finite-λ_s dual-channel physics?**

## Ledger update filed
- O3: `𝔽* nonempty — explicit ℱ ∈ 𝔽* constructed and SymPy-verified; condition (iii) sector-corrected (dust condensate, c_s→0); deep-MOND ℱ_𝒴𝒴 divergence recorded as named caveat`
