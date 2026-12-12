# T8.3 — Appendix-B nonlinear transfer gap (refuse [C]→[D])

**Date:** 2026-12-12  
**Lean:** `05_lean_formalization/AeSTNonlinearTransferGap.lean`  
**Checker:** `scripts/verify_t83_nonlinear_transfer_gap.py`  
**Source:** Bridge 001D; Safa `AEST_FULL_NONLINEAR_TRANSFER_AUDIT.md`  

## Verdict

**Do not promote** Bridge 001D’s conditional regular-sector unboundedness `[C]` to a full-theory `[D]` result.

| Layer | Label | Evidence |
|-------|-------|----------|
| Appendix-B high-gradient kernel algebra | **[D]** | SymPy + 001D |
| Live `V(s)` identities / convexity bound | **[D]** (sector) | SymPy |
| Quadratic `det M₃ < 0` / `C₀ < 0` | **[D]** linearized | T7.5/T7.6 |
| Regular-sector runaway below `k_crit` | **[C]** | 001D amplitude scaling |
| Exact nonlinear ADM constraint embedding | **[O]** | not constructed |
| FLRW/de Sitter live-branch IR | **[O]** | T8.1/T8.7 |
| Full-theory stability / instability | **not claimed** | Lean + SymPy |

## Promotion requirement (still open)

A family of exact initial data `(q,K,A,φ; Π^{ij},Π^i,Π)` on the live reduced ADM constraint surface whose energy is bounded by (or equals) the Appendix-B functional along amplitude-scaled wave packets — or a no-go obstruction. Fixed-background `W,Z` symbol work does **not** close the gap.

## Non-claims

No global AeST stability. No global AeST runaway. No silent `[C]→[D]`.
