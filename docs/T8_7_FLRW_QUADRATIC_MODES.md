# T8.7 — FLRW/de Sitter quadratic mode pullback

**Date:** 2026-12-12  
**Lean:** `05_lean_formalization/AeSTFLRWQuadraticModes.lean`  
**Checker:** `scripts/verify_t87_flrw_quadratic_modes.py`  
**Source:** Bridge 001I Open #2; T8.1 scaffold  

## Result

| Object | Status |
|--------|--------|
| Minkowski `ω_X² = c_s² k² + M²`, `ω_Y² = 0` | restated |
| FLRW candidates at `k_phys = k/a` | sealed |
| `C₀(k_phys) < 0` pullback (params > 0) | sealed |
| de Sitter `k_phys = k · expFactor` marker | sealed |
| Hubble friction `3H` marker | sealed |
| Derived FLRW quadratic Hamiltonian | **refused** |
| FLRW/dS stability or runaway | **not claimed** |

## Tier 8 close

T8.1–T8.7 complete the Bridge 001J leftover spine under the standing policy: no silent `[C]→[D]`, no global stability verdict without proof.
