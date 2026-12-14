# T7.3 — Fixed-auxiliary Hessian ≠ physical reduced Hessian

**Date:** 2026-12-12  
**Lean:** `05_lean_formalization/AeSTFixedAuxVsReducedHessian.lean`  
**Checker:** `scripts/verify_t73_fixed_aux_vs_reduced_hessian.py`  
**Source:** Bridge 001G  

## Result

| Object | Value | Status |
|--------|-------|--------|
| Frozen-ν endpoint `M` | `diag(K_B, 0)`, det `0` | Lean + SymPy |
| Coupled `(σ,ν)` Hess det | `-4 Q₀² ≠ 0` | Lean + SymPy |
| Schur complement (elim `ν`) | `4 K₂` | Lean + SymPy |
| Reduced `M_σσ` | `2 K₂` | Lean + SymPy |
| `frozen ≠ reduced` | when `K₂ ≠ 0` | Lean |
| `det M_red,end` | `2 K₂ K_B³` | Lean + SymPy |
| `νQ²−U = 2K₂(Q−Q₀)²` | on-shell | Lean (via `U_nu_legendre_identity`) |

## Non-claims

No functional Poisson brackets (T7.7). No global stability. No new μ.
