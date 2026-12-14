# T7.8 — Nonlinear IR status seal (no global stability verdict)

**Date:** 2026-12-12  
**Lean:** `05_lean_formalization/AeSTNonlinearIRStatus.lean`  
**Checker:** `scripts/verify_t78_nonlinear_ir_status.py`  
**Source:** Bridge 001D; Bridge 001I §5–6; Bridge 001C asymptote  

## Epistemic disposition

| Claim | Label | Notes |
|-------|-------|-------|
| Exact Appendix-B high-gradient kernel algebra | **[D]** | SymPy `verify_aest_live_high_gradient_coercivity.py` |
| Conditional regular-sector unbounded below `k_crit` | **[C]** | Not full covariant theory |
| Transfer to complete gravity-constrained live ADM | **[O]** | Open |
| FLRW / de Sitter IR | **[O]** | Minkowski IR not automatic |
| Global nonlinear stability / runaway | **not claimed** | Explicit Lean/SymPy non-claim |

## Algebraic seals

- High-gradient `V(s)` leading quadratic coeff = `b λ_s`.
- Low-gradient cubic vs high-gradient quadratic asymptotes differ.
- Unique positive `k_crit` for the conditional kernel (001D checker).

## Tier 7 close

T7.1–T7.8 complete the Res-Nova consume-classical-substrate spine under the stated scopes. Further FLRW IR or full-ADM nonlinear transfer is **post-Tier-7** work, not a silent upgrade of [C]→[D].
