# O15 hunt stage 2 — running-kernel resolvent scan (2026-12-20)

**Instrument:** `o15_running_kernel_scan.py` → `O15_RUNNING_KERNEL.json`
**Gates:** identical to `o15_map_feasibility.py` (frozen a0=1.1607e-10, Yd=0.5,
Yb=0.7, errV-only algebraic chi2 over the 175-rotmod SPARC sample; Gate-1 =
D7-calibrated residual `x(1-mu)` at `x_merc=3.41e8`, bound 1/193.06).

## The question (Chyren's correction, machine-checked)

Verify-claim session 2026-12-20 established: both dead derivation routes are
FULL resolvents of a self-coupling loop `u -> E + R(u)` — but each froze the
return operator to a constant kernel. The break is at the **coefficient-free
return ansatz**, not the resummation. This scan tests the falsifier she set:

> If a running-kernel resolvent `nu = sum_n prod_{j<=n} K_j` lands in the
> {RAR, (1,1.75)} band -> resolvent reading confirmed. If NO one-loop
> resolvent of any kernel fits -> the break is the single-loop topology itself.

## Structural bound derived before scanning [P]

The deep-MOND pole `nu ~ 1/sqrt(y)` (the BTFR prefactor) forces the kernel's
depth-rate to be constant as y->0. Harmonic running `K_j = e^{-sqrt(y)+g/j}`
yields `nu = Li_{-g}(e^{-sqrt(y)}) ~ Gamma(1+g) (sqrt y)^{-(1+g)}` — the pole
exponent itself shifts. Power running `K_j ~ e^{-s j^a}` accumulates
`~y^{-1/(2+2a)}`. **=> the running freedom lives only in the transition and
high-y (screening) end, or in the pole coefficient** `P_inf = prod_j K_j/e^{-s}`
which rescales a0_eff = a0/P_inf^2.

## Results (chi2 vs RAR control = 188,542; wedge band ~188.5k)

| family | member | chi2 | renorm chi2 | Gate-1 | pole | verdict |
|---|---|---|---|---|---|---|
| control | mu_rar (K=e^-s const) | 188,542 | — | PASS | 1.000 | reference |
| F1 polylog | g=-0.1 | **178,573** | n/a | PASS | 0.43 | best chi2 — but pole EXPONENT y^{0.55} breaks BTFR |
| F1 polylog | g=-0.15/-0.05 | 181,108 / 180,596 | n/a | PASS | 0.28/0.65 | same story |
| F1 polylog | g>=0.1 | 229k–15.2M | n/a | PASS | >=2.4 | dead, monotone |
| F2 transient | c=-0.25 rho=0.333 | 184,915 | 217,007 | PASS | 0.88 | raw win, renorm loss |
| F2 transient | all others | 197k–4.5M | worse | PASS | 0.01–4.8 | pole-suppression artifact |
| F3 running CF | d=-0.25 rho=0.67 | 256,134 | — | **PASS** | — | Cassini death CURED by running quotients; shape still poor |
| F3 running CF | d>0 | 350k–2M | — | fail | — | wrong direction dead both gates |
| F4 two-loop | w=0.9 beta=2 | 184,883 | 192,153 | PASS | 0.95 | marginal raw win, renorm ~tie |
| F4 two-loop | w=0.9 beta=0.5 | 221,792 | **187,932** | PASS | 1.10 | renorm ≈ RAR |

## What the data said

1. **Every winner wins the same way: by reducing the deep-MOND enhancement.**
   F1's shallower pole, F2's suppressed pole coefficient, F4's diluted second
   loop, and (retrospectively) the (p,kappa) wedge's heavier tail — the
   algebraic gate consistently prefers slightly less low-end boost than RAR
   delivers. The opposite direction (gamma>0, c>0, d>0, strengthening returns)
   degrades monotonically in all four families.

2. **But the only decisive win spends the BTFR pole.** F1 g=-0.1 (-9,969)
   changes the pole exponent to y^0.55 — not a normalization but the deep-MOND
   slope itself. Within the pole-preserving subspace (F2/F4 renormalized), no
   member beats RAR: the best is F4 w=0.9 beta=0.5 at 187,932, a ~600 tie.

3. **The KK topology's solar death was kernel-freezing, not the loop.** F3
   delta<0 quotients pass Gate-1 (the constant-quotient CF was the Cassini
   kill). Screening is curable by running; the CF's Gate-2 shape poverty is
   not — best running CF is 256k, still far outside the band.

4. **No evidence for multi-loop topology.** The two-loop probe's best renormalized
   score ties RAR; single-loop resolvents saturate the pole-preserving optimum.

## Converged verdict [I]

- The resolvent hypothesis is **confirmed with a sharpening**: running kernels
  CAN reach and cross the band — but only by spending the BTFR pole, which is
  the data's own proof that the constant kernel `K=e^{-sqrt(y)}` is the
  fixed point of the pole-preserving constraint. **RAR survives because it is
  the orbit sum of the unique constant kernel that both preserves the BTFR
  pole and screens exponentially.**
- The ~10k headroom F1 finds is real but physically priced: it is the gate's
  errV-only/frozen-a0 level tolerating a slightly wrong deep-MOND slope. The
  ruling-grade question becomes whether the QUMOND+nuisance pipeline (which
  floats nuisance freedom absorbing low-end normalization) still prefers a
  mild return-attenuation — owed next.
- RY's E/R reading refines once more: the return stroke is not merely iterated
  — **the data wants the first few round-trips attenuated relative to deep
  returns** (an ignition/threshold structure: c<0, gamma<0), with full-strength
  coupling only after the loop thermalizes. That is a falsifiable,
  mechanistic signature to hunt in the postulate map.

## Owed next under O15

- QUMOND+nuisance recheck of {RAR, F1 g=-0.1, F2 c=-0.25 rho=0.333, F4 w=0.9
  beta=2} — does the return-attenuation signal survive nuisance freedom?
- Derivation target: what postulate-map mechanism makes the early return
  strokes weak? (Threshold in the substrate response? Channel activation?)
