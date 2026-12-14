# T7.1 — Field configuration space / conjugate-density pairing (spec)

**Date:** 2026-12-12  
**Spine:** `physlib-jacobi/TIER7_SPINE.md` T7.1  
**Source sequence:** Safa `PHYS_LIB_STAGE2_HESSIAN_AND_RESNOVA_BRIDGE.md` §Next physical sequence **A**  
**Issue:** Mega-Therion/Res-Nova #316  
**Status:** specification only — no ADM bracket proof, no IR stability claim

## Purpose

physlib T0–T6 closed the **finite-dimensional / strong-Hilbert** classical package
(Poisson, Jacobi, Sp, EM Legendre template) at tip `65b90a2`. Res-Nova AeST is a
**field theory**: configuration variables are tensor fields and their conjugate
densities. Before computing smeared constraint brackets (T7.7), fix the pairing
and boundary conventions so Hilbert-space Jacobi is not silently reused.

## Spec A — objects to fix before ADM (T7.2)

| Item | Convention (working) | Open / locked |
|------|----------------------|---------------|
| Spatial slice | Compact-without-boundary **or** asymptotically flat with falloff class TBD | **open** — pick before T7.7 |
| Config fields | metric `g_{ij}`, AeST vector `A_i`, scalars `φ`, `Q` (live constitutive); lapse/shift as multipliers | locked as names; weights below |
| Conjugate densities | `π^{ij}`, `Π^i_A`, `Π_φ`, `Π_Q` densitized w.r.t. `√g` unless noted | **open** — densitized vs undensitized must match Bridge 001G |
| Smearing | Compactly supported `C^∞` test functions for `D[ξ]`, `H[N]` | locked intent; regularity class TBD |
| Boundary terms | Integrations by parts must track surface terms; do not drop without proof | **open** |
| Poisson tensor | Field-dependent through spatial metric in structure functions | **not** covered by physlib strong-Hilbert Jacobi |

## Relation to physlib substrate

- May cite physlib Jacobi for **finite-dimensional** phase-space lemmas and for the
  **Legendre template** shape (`H = π·q̇ − L`).
- Must **not** quote `poissonBracket_jacobi` as a proof of
  `{H[N], H[M]} = D[…]` on AeST. That is T7.7 and requires this pairing.
- Live constitutive: keep `μ_std` **and** explicit `−(2−K_B)Y`; do not commute
  regulated `ν̄→0` with the exact endpoint without a limit-interchange proof (T7.5).

## Exit criteria for T7.1

1. Physlib tip pinned in `PhyslibClassicalSubstrateCite.lean` (done with this slice).
2. This document names config / density / smearing / boundary as **open or locked**.
3. No claim that Bridge 001H hypersurface algebra is proved.
4. Next rung is **T7.2**: ADM split + momenta from the complete live covariant action.

## Explicit non-claims

- No global nonlinear stability.
- No new μ / SPARC law.
- No Stage-2 physlib Lean still `[O]` — Hilbert Jacobi is physlib PASS; only field-space items remain open.
