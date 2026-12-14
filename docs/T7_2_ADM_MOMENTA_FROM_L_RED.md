# T7.2a — Reduced ADM momenta from `ℒ_{Aφ}` (Bridge 001H)

**Date:** 2026-12-12  
**Checker:** `scripts/verify_t72_adm_momenta_from_L_red.py`  
**Prerequisite:** T7.1 (physlib tip cite); Bridge 001G/H  
**Status:** PASS (symbolic); covariant 3+1 split remains T7.2b

## Result

Differentiating the auxiliary-eliminated live ADM matter Lagrangian of Bridge 001H §2
w.r.t. the velocity-like fields recovers §3 exactly:

\[
\frac{\Pi^i}{c}=\frac12\frac{\partial\mathcal L_{A\phi}}{\partial E_i}
=K_BE^i+b(\sigma A^i+\chi D^i\phi)
\]

\[
\frac{\Pi}{c}=\frac12\frac{\partial\mathcal L_{A\phi}}{\partial\sigma}
=b A_iE^i+2K_2\chi(\mathcal Q-Q_0)-(b+\mu)X
\]

with \(\partial\mathcal Y/\partial\sigma=2X\), endpoint \(\Pi=0\) as background value,
and local inverse \(E^i=\Pi^i/(cK_B)\), \(\sigma=Q_0+\Pi/(2K_2c)\).

## Also re-run

- `verify_aest_auxiliary_elimination_endpoint.py` → exit 0  
- `verify_aest_reduced_adm_endpoint.py` → exit 0  

## Explicit non-claims

- Not a derivation of the Einstein–AeST covariant action into ADM form (T7.2b).  
- Not functional Poisson brackets of smeared constraints (T7.7).  
- No new μ / stability verdict.
