# T8.2 — Off-endpoint `Δ_red` continuity with exact live `J_std`

**Date:** 2026-12-12  
**Lean:** `05_lean_formalization/AeSTDeltaRedContinuity.lean`  
**Checker:** `scripts/verify_t82_delta_red_continuity.py`  
**Source:** Bridge 001G / 001H  

## Result

| Object | Value / claim | Status |
|--------|---------------|--------|
| `Δ_red` | `2K₂χ²−(b+μ)A²−2b J'' X²−(b²/K_B)A²` | Lean + SymPy |
| Endpoint | `Δ_red = 2 K₂ ≠ 0` | Lean + SymPy |
| `det M_red` | `K_B³ Δ_red`; endpoint `2 K₂ K_B³` | SymPy + Lean factor |
| `J''·(χ² A² Y)` at `A²=0` | `0` (continuity bound) | Lean + SymPy |
| Live `J_std''` formula | SymPy | PASS |

## Non-claims

No term-by-term functional Poisson brackets (T8.4). No nonlinear ADM transfer (T8.3).
