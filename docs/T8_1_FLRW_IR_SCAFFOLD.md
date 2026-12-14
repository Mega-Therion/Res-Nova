# T8.1 — FLRW kinematic IR scaffold

**Date:** 2026-12-12  
**Lean:** `05_lean_formalization/AeSTFLRWIRScaffold.lean`  
**Checker:** `scripts/verify_t81_flrw_ir_scaffold.py`  
**Source:** Bridge 001I §Open #2; Bridge 001J #6; Tier 7.8 disposition  

## Result

| Object | Status |
|--------|--------|
| `k_phys = k_comov / a` | Lean + SymPy |
| `H = ȧ / a` | Lean + SymPy |
| `C₀(k_phys)` pullback candidate ≠ `C₀(k_comov)` for `a≠1` | Lean + SymPy |
| Hubble-friction marker (presence) | Lean |
| Minkowski `C₀` auto-transfer to FLRW | **explicitly denied** |
| FLRW quadratic stability | **not claimed** (T8.7) |

## Non-claims

No FLRW/de Sitter mode spectrum. No promotion of Bridge 001D [C]. No global stability.
