# T13.1 — BSZ (77a)–(77h) coefficient transcription (skeletons)

**Date:** 2026-12-12  
**Lean:** `05_lean_formalization/AeSTBSZ77CoefficientTranscription.lean`  
**Checker:** `scripts/verify_t131_bsz77_coefficient_transcription.py`  
**Source:** arXiv:2307.15126v3 `vf.tex` (`Hamilton_eq`, `AB_coeff`); T10.2 inventory  

## Result

| Item | Status |
|------|--------|
| Eight Hamilton skeletons (77a)–(77h) named from TeX | **[D]** |
| `Bcal_(Π^{ij})` proxy algebra | **[D]** |
| `Bcal^i_(Π^{jk})=0`, `Bcal^i_(Π^j)=-χ`, `Acal^i_(q_{jk})=0` | **[D]** |
| Full `Acal_{(q_ij)}` / `Acal_{(A_i)}` / `Acal^i_(φ)` in Lean | **not done** |
| Term-by-term (77) vs pinned D7 action | **not done** |

## Non-claims

No verification that BSZ Hamilton RHS equals Euler–Lagrange of the program’s pinned action. No full Appendix-B `Acal` expansion. No stability.
