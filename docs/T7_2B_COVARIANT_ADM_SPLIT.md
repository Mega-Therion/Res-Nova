# T7.2b — Covariant AeST → ADM kinematic split

**Date:** 2026-12-12  
**Checker:** `scripts/verify_t72b_covariant_adm_split.py`  
**Sources:** BSZ arXiv:2307.15126 Eq. (1) + §III; Bridge 001G/H; T7.2a  
**Status:** PASS (kinematics + momentum bridge); EH Gauss–Codazzi / F̂→(E,B) cited not re-derived

## Covariant action (BSZ Eq. 1)

\[
S=\int d^{4}x\frac{\sqrt{-g}}{16\pi\tilde G}\Big\{
R-2\Lambda-\tfrac{K_B}{2}\hat F^{\mu\nu}\hat F_{\mu\nu}
+(2-K_B)\big(2J^{\mu}\nabla_{\mu}\phi-\mathcal Y\big)
-\mathcal F(\mathcal Y,\mathcal Q)
-\lambda(\hat A^{\mu}\hat A_{\mu}+1)
\Big\}+S_m[g]
\]

with \(J^{\mu}=\hat A^{\nu}\nabla_{\nu}\hat A^{\mu}\), \(\hat F=2\nabla_{[\mu}\hat A_{\nu]}\),
\(\mathcal Q=\hat A^{\mu}\nabla_{\mu}\phi\), \(\mathcal Y=\hat q^{\mu\nu}\nabla_{\mu}\phi\nabla_{\nu}\phi\),
\(\hat q_{\mu\nu}=g_{\mu\nu}+\hat A_{\mu}\hat A_{\nu}\).

Live constitutive: \(\mathcal F=b\,J_{\rm std}(\mathcal Y)-2K_2(\mathcal Q-Q_0)^2\), \(b=2-K_B\).

## Sealed identities

1. \(\hat A_{\mu}=\chi n_{\mu}+A_{\mu}\) + unit-timelike ⇒ \(\chi=\sqrt{1+|A|^2}\).
2. \(\nabla_{\mu}\phi=-\sigma n_{\mu}+D_{\mu}\phi\) ⇒ \(\mathcal Q=\chi\sigma+A\cdot D\phi\).
3. \(\mathcal Y=|A|^2\sigma^2+2\chi\sigma A\cdot D\phi+|D\phi|^2+(A\cdot D\phi)^2\) (Bridge 001H ADM form).
4. Unreduced \(\Pi^i/c\), \(\Pi_\phi/c\) match BSZ / issue #316.
5. \(\nu\) elimination ⇒ \(2K_2(\mathcal Q-Q_0)^2\); endpoint \(\Pi/c\to 2K_2(\sigma-Q_0)\) (T7.2a).

## Explicit non-claims

- Gauss–Codazzi rewrite of the Einstein–Hilbert term (standard ADM identity).
- Expansion \(\hat F_{\mu\nu}\to(E_i,B_i)\) from \(\nabla\hat A\) (BSZ dictionary).
- Functional \(\{H[N],H[M]\}\) etc. (T7.7).
- Boundary terms / falloff class (still open in `T7_FIELD_SPACE_PAIRING.md`).
