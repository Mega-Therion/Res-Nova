# T14.3 — Embed-path obstruction depth

**Date:** 2026-12-13  
**Lean:** `05_lean_formalization/AeSTEmbedPathObstruction.lean`  
**Checker:** `scripts/verify_t143_embed_path_obstruction.py`  
**Source:** T9.4; T13.2; Bridge 001D  

## Result

| Item | Status |
|------|--------|
| obl1–4 | **UNMET** |
| W,Z ⇒ obl1 | **false** |
| Amplitude scaling alone ⇒ obl2 | **false** |
| Promotion gate `(1∧2∧3)∨4` | **open** |
| `[C]→[D]` | **refused** |

## Non-claims

No packet embedding. No no-go (obl4). No stability / runaway.
