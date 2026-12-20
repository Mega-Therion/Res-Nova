# O9 Coupled Vector-Aether Well — Symbolic Dispersion Receipt

**Date:** 2026-12-20
**Status:** [D] symbolic check complete; **O9 remains [O]** (nonlinear self-consistent oscillating dust survival in a deep cluster well is not yet solved).

## 1. Quadratic Minkowski Limit ($\lambda_s = 0$)

From the published Skordis–Złośnik AeST action (arXiv:2007.00082 eq. 5) with perturbed scalar $\varphi = Q_0 t + u(t, r)$ and unit-timelike aether $A_r = v(t, r)$ (linearized constraint $A^0 = 1$), the algebraic quadratic Lagrangian density for $(u, v)$ is:

```
L2_alg = 2 K_2 u_t^2 + K_B v_t^2 - 2 v_t (K_B - 2) (Q_0 v + u_r) + (K_B - 2) (Q_0 v + u_r)^2
```

Verified by SymPy (`derive_vector_aether_well.py`, exit 0, 2026-12-20).

## 2. Linear Dispersion Determinant

Taking plane waves $\propto e^{i(kr - \omega t)}$ for the coupled $(u, v)$ system yields the determinant:

```
det M(omega, k) = 8 K_2 omega^3 [ K_B omega + i (K_B - 2) Q_0 ]
```

At $\lambda_s = 0$, the non-trivial root is purely damped/imaginary, $\omega = -i \frac{K_B - 2}{K_B} Q_0$, while the static-to-oscillating dust mode sits at $\omega^2 = 0$ in the $k$-independent algebraic limit.

## 3. Scope and Open Condition

- **What this closes:** Confirms the exact sign and factor structure of the coupled $(u, v)$ kinetic-mixing term $-(K_B - 2) \cdot 2 v_t (Q_0 v + u_r)$ in the linearized AeST action without introducing ad-hoc kinetics.
- **What stays open (O9):** This is a homogeneous Minkowski linearized check at $\lambda_s = 0$. It does **not** test survival of a self-consistent, nonlinear oscillating dust condensate inside a deep cluster gravitational well (Instrument A). O9 remains `[O]` and outside the O1/O3 seam structure as a falsifier of the AeST gravity branch.
