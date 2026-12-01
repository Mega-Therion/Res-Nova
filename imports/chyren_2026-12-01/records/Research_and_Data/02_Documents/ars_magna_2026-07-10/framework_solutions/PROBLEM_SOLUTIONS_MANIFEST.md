# Classical Problems — Framework Solutions (not prize closures)

**Author:** Ryan W. Yett · **Deposit:** Ars Magna 2026-07-10

These are named mathematical problems — **Hodge, Riemann, Birch–Swinnerton-Dyer,
P vs NP, Navier–Stokes, Yang–Mills** — encountered where the Information-Tension /
Stiefel substrate reaches them. Each entry documents **how this framework addresses
the problem**: Lean formalization (often with **named axioms**), witness script, and summary.

## Critical framing (do not mis-cite)

| Safe citation | Unsafe citation |
|---------------|-----------------|
| “Framework solutions with Lean scaffolds and named axioms” | “We solved Navier–Stokes / RH / P≠NP / YM” |
| “Classical statements remain open at the prize-statement level” | “Zero-sorry complete proofs of the Millennium problems” |
| “Structural correspondences under χ / Stiefel geometry” | “Clay / prize board closure” |

**Filenames `*_Complete.lean` mean “complete relative to the framework’s formalization plan,”**
not “the classical conjecture is theorem-proved in full generality.” Count of `axiom`
declarations per file is non-zero for every problem (see Lean sources).

Formal layer: proved theorems where the chain closes; **named axioms** where a deep
step remains explicit (listed per file; zero *hidden* `sorry` in the ship set).

---

## Inventory

| Problem | Lean | Summary | Witness | Formal status |
|---------|------|---------|---------|---------------|
| **Navier–Stokes** | `NavierStokes_Complete.lean` | `navier_stokes.md` | `navier_stokes_witness_v1.py` | theorems + **named axioms** |
| **Yang–Mills** (mass gap) | `YangMills_Complete.lean` | `yang_mills.md` | `yang_mills_witness_v1.py` | theorems + **named axioms** |
| **Riemann** hypothesis | `RiemannHypothesis_Complete.lean` | `riemann_hypothesis.md` | `riemann_hypothesis_witness_v1.py` | theorems + **named axioms** |
| **Hodge** conjecture | `Hodge_Complete.lean` | `hodge_conjecture.md` | `hodge_conjecture_witness_v1.py` | theorems + **named axioms** |
| **P vs NP** | `P_vs_NP_Complete.lean` | `p_vs_np.md` | `p_vs_np_witness_v1.py` | theorems + **named axioms** |
| **Birch–Swinnerton-Dyer** | `BSD_Complete.lean`, `bsd_legacy.lean` | `bsd_conjecture.md` | `bsd_witness_v1.py` | theorems + **named axioms** |

Poincaré is omitted (Perelman); not part of this six-problem set.

---

## How to read an entry

1. `summaries/<problem>.md` — framework narrative  
2. `lean/*_Complete.lean` — formal layer (inspect `axiom` declarations)  
3. `witnesses/*_witness_v1.py` — numeric / structural witness  

Hard-claim list for the whole deposit: `../WHAT_IS_VERIFIED.md`.

---

## Reproduce Lean builds (optional monorepo)

```bash
# If you have the parent Research_and_Data/lean_offload tree:
cd Research_and_Data/lean_offload
for f in proofs/P_vs_NP_Complete.lean proofs/Hodge_Complete.lean \
  proofs/RiemannHypothesis_Complete.lean proofs/YangMills_Complete.lean \
  proofs/NavierStokes_Complete.lean proofs/BSD_Complete.lean; do
  lake env lean "$f" || echo "FAIL $f"
done
```

Shipped copies of the same Lean files live under `framework_solutions/lean/` in this package.


---
#lean #complete #named #axioms #witness
