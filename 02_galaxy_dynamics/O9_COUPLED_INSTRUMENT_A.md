# O9 Instrument A — Coupled Vector-Aether Radial Trapping [D]

**Date:** 2026-12-20
**Script:** `02_galaxy_dynamics/o9_coupled_instrument_a.py`
**Tests:** `02_galaxy_dynamics/test_o9_coupled_instrument_a.py` (`2 passed in 1.13s`)
**Data:** `02_galaxy_dynamics/O9_COUPLED_INSTRUMENT_A.json`

## Summary

Extends the fixed-aether reduction (`cluster_current.py`) by activating the dynamical unit-timelike aether tilt $A_r = v(t, r)$ in the linearized Skordis–Złośnik quadratic action inside a frozen cluster lapse $N(r) = 1 - \text{depth}/\sqrt{1 + (r/\text{Mpc})^2}$ (`depth = 1e-3`, `k_width = 1 Mpc^-1`, `t_end = 24 Mpc`, `K_B = 0.5`, `Q_0 = 0.1 Mpc^-1`).

Turning on dynamical aether tilt **strongly slows interior wave dispersal** relative to the massless fixed-aether baseline across every tested point in the `KQ_CANDIDATE_SPEC` window (`K_2 ∈ {11.84, 37.5, 75.0}`, `λ_s ∈ {0, 1}`):

| `K_2` | `λ_s` | `ret_1Mpc` (`fixed-v`) | `ret_1Mpc` (`coupled`) | `M` (`Mpc⁻¹`) | `c_s` | Drift (`coupled`) |
|---|---|---|---|---|---|---|
| 11.84 | 0.0 | 0.001284 | **0.047207** | 0.1732 | 0.3559 | 6.90e-3 |
| 11.84 | 1.0 | 0.000000 | **0.000463** | 0.2449 | 0.3979 | 8.53e-3 |
| 37.50 | 0.0 | 0.218191 | **0.379681** | 0.1732 | 0.2000 | 7.03e-3 |
| 37.50 | 1.0 | 0.059113 | **0.323629** | 0.2449 | 0.2236 | 1.08e-2 |
| 75.00 | 0.0 | 0.474900 | **1.153569** | 0.1732 | 0.1414 | 7.33e-3 |
| 75.00 | 1.0 | 0.218191 | **0.737080** | 0.2449 | 0.1581 | 9.51e-3 |

## Honest Caveats & Open Status

- **Why retention rises:** The gauge-like combination `s_eff = u_r + Q_0 v` produces an effective mass gap $M^2 = (2 - K_B)(1 + \lambda_s) Q_0^2 / K_B$ that slows dispersal relative to the massless fixed-aether reduction.
- **Discretization caveat:** The cell-centered `v` coupling produces global energy drift up to `1.08e-2` and a slight inner-energy overshoot (`1.15`) at `K_2 = 75, λ_s = 0`.
- **O9 remains `[O]`:** This is a **linearized** `t_end = 24 Mpc` test on a frozen lapse. Survival of a **nonlinear** self-consistent `cosh Z` oscillating dust condensate over `1 Gyr` (`306.6 Mpc`) inside a live cluster metric is still open.
