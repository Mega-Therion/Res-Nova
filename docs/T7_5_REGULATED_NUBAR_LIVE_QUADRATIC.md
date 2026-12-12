# T7.5 — Regulated `ν̄→0` live quadratic limit (Bridge 001I)

**Date:** 2026-12-12  
**Lean:** `05_lean_formalization/AeSTLiveQuadraticLimit.lean`  
**Checker:** `scripts/verify_t75_regulated_nubar_live.py`  
**Source:** Bridge 001I; BSZ arXiv:2307.15126 Sec. VI C  

## Result

Live constitutive: `F = b J_std(Y) − 2 K₂ (Q−Q₀)²`, `b = 2−K_B`.

| Object | Value | Status |
|--------|-------|--------|
| Linear-`Y` Taylor `λ₂` | `0` | Lean + SymPy |
| Nonlinear amplitude `λ_s` | distinct, `>0` in cubic+ | Lean + SymPy |
| `J_std` low-`Y` jet | `(2 λ_s/(3 ã)) Y^{3/2}` | SymPy |
| `c_s²` after regulated limit | `b/(K₂ K_B)` | Lean + SymPy |
| `M²` | `b Q₀²/K_B` | Lean + SymPy |
| Grad coeff in `H^{(2)}` | `2b/K_B = 2(2−K_B)/K_B` | Lean + SymPy |
| `C₀(k)` (nonpropagating) | `−K₂ Q₀²/(8 k²(k²+K₂ Q₀²)) < 0` | Lean + SymPy |
| `ω_Y²` | `0` | Lean |

Regulated procedure: expand first, then `ν̄→0` (BSZ Sec. VI C). Do not identify live `μ_std` with a BSZ linear-`λ_s` constitutive substitution.

## Non-claims

Full gravity-coupled `H_live^{(2)}` + lapse/shift constraint set → **T7.6**.  
Nonlinear IR / FLRW stability → **T7.8**. No global stability verdict.
