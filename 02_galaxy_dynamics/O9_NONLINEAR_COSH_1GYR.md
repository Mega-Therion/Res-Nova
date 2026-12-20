# O9 Nonlinear `cosh Z` Staggered-Mesh 1 Gyr Receipt [D]

**Date:** 2026-12-20
**Script:** `02_galaxy_dynamics/o9_nonlinear_cosh_1gyr.py`
**Data:** `02_galaxy_dynamics/O9_NONLINEAR_COSH_1GYR.json`

## Summary

Upgrades `o9_coupled_instrument_a.py` with:
1. **Staggered face mesh** (`v` and `s_eff = u_r + Q_0 v` directly on radial faces) — eliminates the cell-centered inner-energy overshoot completely.
2. **Full untruncated `K(Q) = 2 K_2 Z_0^2 (cosh Z - 1)`** inverted via exact `arcsinh` on the canonical momentum `p_u = K_Q`.
3. **Full `1 Gyr` evolution** (`t_end = 306.6014 Mpc`, `r_max = 128 Mpc`, `dr = 0.25 Mpc`, `λ_s = 1.0`, `K_B = 0.5`, `depth = 1e-3`).

| `K_2` | `amp_Z` | `ret_1Gyr` (`r ≤ 1 Mpc`) | Global drift | Steps |
|---|---|---|---|---|
| 11.84 | 0.1 | 0.0965 | 4.26e-3 | 882 |
| 11.84 | 1.0 | 0.0987 | 4.03e-3 | 882 |
| 11.84 | 2.5 | **0.1250** | 3.61e-3 | 882 |
| 37.50 | 0.1 | 0.2729 | 3.74e-3 | 626 |
| 37.50 | 1.0 | 0.2809 | 3.72e-3 | 626 |
| 37.50 | 2.5 | **0.3644** | 4.00e-3 | 626 |
| 75.00 | 0.1 | 0.4335 | 2.80e-3 | 626 |
| 75.00 | 1.0 | 0.4483 | 2.87e-3 | 626 |
| 75.00 | 2.5 | **0.5673** | 3.01e-3 | 626 |

## Physical Takeaway & Honest Scope

- Every tested point retains **9.7%–56.7%** of its initial `r ≤ 1 Mpc` wave energy at **1 Gyr** (vs `< 10⁻⁶` in the massless fixed-aether baseline `cluster_current.py`), with zero overshoot and global energy drift `≤ 4.3e-3`.
- Higher nonlinear `cosh Z` amplitude **increases** retention monotonically at every `K_2` because `K_QQ = 2 K_2 cosh Z` suppresses the local sound speed inside the packet core.
- **Failure mode of the 9.7% floor** (autopsy, `O9_RETENTION_FLOOR_AUTOPSY.md`): outward radial transport on the frozen lapse — the lost interior energy is recovered in outer shells (≥113%), fractional loss is maximal in the core cells (Spearman −1.0 vs radius), and `e_in(t)` decays near-monotonically. It is not a boundary-stencil artifact and not an unstructured cascade; the floor is set by the linear dispersion speed `c_u = sqrt(α / (4 K_2))`.
- **What stays open:** this still evolves on a **frozen** cluster lapse (`N(r)` fixed, no live metric backreaction or merger dynamics).
