# T9.3 — Time-dependent FLRW mode ODE scaffold

**Date:** 2026-12-12  
**Lean:** `05_lean_formalization/AeSTFLRWModeODE.lean`  
**Checker:** `scripts/verify_t93_flrw_mode_ode.py`  
**Source:** T8.1 / T8.7; Bridge 001I Open #2 depth  

## Result

| Object | Status |
|--------|--------|
| `δ̈ + 3H δ̇ + ω_X²(k_phys) δ` residual | sealed |
| `ω_Y = 0` ⇒ `δ̈ + 3H δ̇` | sealed |
| Minkowski limit `H=0` | sealed |
| `ω_X²(a) = c_s² (k/a)² + M²` | sealed |
| de Sitter `k_phys = k·expFactor` | sealed |
| Derived FLRW quadratic action | **refused** |
| FLRW stability / runaway | **not claimed** |

## Non-claims

Not Mukhanov–Sasaki from the live reduced ADM Hamiltonian. Coefficient template only.
