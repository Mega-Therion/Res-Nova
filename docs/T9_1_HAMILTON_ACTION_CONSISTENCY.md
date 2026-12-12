# T9.1 — Hamilton ↔ pinned-action `b` consistency

**Date:** 2026-12-12  
**Lean:** `05_lean_formalization/AeSTHamiltonActionConsistency.lean`  
**Checker:** `scripts/verify_t91_hamilton_action_consistency.py`  
**Source:** T8.6 retained `[O]`; audit 2026-11-17; Bridge 001J #7 depth  

## Verdict

| Claim | Status |
|-------|--------|
| Regular finite-dim Legendre ↔ Hamilton recovers EL velocity | **[D]** prototype |
| Pinned action ⇒ normalized `b` on `B^ν` | **[D]** (T8.6) |
| Fu Eq. (4) prints `2b` | **[C]** |
| **If** `H = Legendre(L_pinned)`, then Hamilton ⇒ `b` | **conditional [D]** |
| Fu `2b` compatible with that Hamilton for generic `b,B≠0` | **false** |
| Term-by-term BSZ Eqs. (77a)–(77h) verified | **[O]** |

## Non-claims

No claim that BSZ's printed Hamilton eqs have been line-checked. No silent edit of Fu or the action. No stability verdict.
