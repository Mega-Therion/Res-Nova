# T7.4 — `Π = 0` is a background value, not a primary constraint

**Date:** 2026-12-12  
**Lean:** `05_lean_formalization/AeSTPiPhiBackgroundNotConstraint.lean`  
**Checker:** `scripts/verify_t74_pi_phi_background.py`  
**Source:** Bridge 001G §4  

## Result

At `A_i = D_iφ = 0`, reduced `Π = c · 2 K₂ (σ − Q₀)`.

- `∂Π/∂σ|_end = c · 2 K₂ ≠ 0` when `c K₂ ≠ 0` (uses T7.3 reduced `M_σσ = 2 K₂`).
- `Π = 0 ↔ σ = Q₀` — background momentum value only.
- Frozen-ν σσ entry `0` is not the physical Jacobian (T7.3 contrast).

## Non-claims

Not a complete primary/secondary Dirac classification of the full field theory (T7.7). No stability verdict.
