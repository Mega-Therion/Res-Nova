# T8.5 — Primary/secondary classification ledger (live reduced action)

**Date:** 2026-12-12  
**Lean:** `05_lean_formalization/AeSTPrimarySecondaryLedger.lean`  
**Checker:** `scripts/verify_t85_primary_secondary_ledger.py`  
**Source:** Bridge 001J #4; 001H §5–6; T7.3 / T7.4 / T7.7 / T8.4  

## Ledger

| Object | Class | Grounding |
|--------|-------|-----------|
| `π_N ≈ 0` | primary first-class | 001H |
| `π_i ≈ 0` | primary first-class | 001H |
| `ℋ_red ≈ 0` | secondary first-class | 001H / T7.7 / T8.4 |
| `ℋ_i ≈ 0` | secondary first-class | 001H / T7.7 / T8.4 |
| auxiliary `ν` | second-class eliminated | 001G / T7.3 |
| `Π_φ = 0` at `σ=Q₀` | **not a constraint** | T7.4 |
| extra `A_i`/`φ` primary (endpoint nbhd) | **not a constraint** | T7.3 full-rank Hessian |
| full off-endpoint nonlinear Dirac table | **open** | Bridge 001J |

## DOF as consequence

`N_phys = 6` follows from this classification + full-rank reduced Hessian — matching T7.7 — not from bare DOF arithmetic alone.

## Non-claims

No complete off-endpoint nonlinear Dirac table. No global stability / runaway.
