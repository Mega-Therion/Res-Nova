# AeST vector-equation projection recheck — 2026-12-01

**Status:** Focused off-shell recheck of the 2026-11-17 variation audit. The action-derived and Fu et al. (2024) printed normalized vector equations differ by a term with a nonzero projection onto the tangent space of the unit-timelike-vector constraint. This removes a weakness in the earlier counterexamples. It does **not** establish an author-confirmed erratum, and it is not a full Hamilton-equation reproduction.

## 1. Question and conventions

The live AeST scaffold is the Skordis–Złośnik action, with signature \((-+++)), Levi-Civita derivative, independent vector covector \(A_\mu\), scalar \(\phi\), multiplier \(\lambda\), and metric \(g^{\mu\nu}\):

\[
\mathscr L_g=R-\frac{K_B}{2}F_{\mu\nu}F^{\mu\nu}
+2bJ^\mu p_\mu-b\mathcal Y-\mathcal F(\mathcal Y,\mathcal Q)
-\lambda(A^\mu A_\mu+1),
\qquad b:=2-K_B,
\]
where
\[
F_{\mu\nu}=2\nabla_{[\mu}A_{\nu]},\quad
p_\mu=\nabla_\mu\phi,\quad
J_\mu=A^\alpha\nabla_\alpha A_\mu,\quad
\mathcal Q=A^\mu p_\mu,\quad
\mathcal Y=(g^{\mu\nu}+A^\mu A^\nu)p_\mu p_\nu.
\]

The November 17 audit varied this action at fixed metric with independent \(A_\nu\). Define
\[
B^\nu:=p_\mu\nabla^\nu A^\mu-\nabla_\mu(A^\mu p^\nu).
\]
The direct vector variation gives the unnormalized Euler equation
\[
2K_B\nabla_\mu F^{\mu\nu}+2bB^\nu
-\bigl[2\mathcal Q(b+\mathcal F_{\mathcal Y})+\mathcal F_{\mathcal Q}\bigr]p^\nu
-2\lambda A^\nu=0.
\]
Dividing the entire equation by two, the coefficient of \(B^\nu\) is \(b\). Fu, He, Sui & Zhang (2024), Eq. (4), print \(2b\) in this normalized equation while the other displayed terms agree with the direct variation.

Thus, under the stated common normalization,
\[
E^\nu_{\rm Fu,4}-E^\nu_{\rm action,norm}=bB^\nu.
\]
This is a coefficient discrepancy, not an overall normalization change.

## 2. Why the earlier simple counterexamples were insufficient

The earlier audit included admissible configurations for which \(B^\nu\ne0\). On reinspection, those examples gave a discrepancy parallel to \(A^\nu\). Since the vector equation also contains the constraint multiplier term \(-\lambda A^\nu\), a purely longitudinal discrepancy could in principle be absorbed by changing \(\lambda\).

Therefore, “\(B^\nu\) is not identically zero” alone was not enough to establish a difference on the constrained vector field space. That inference is corrected here. The earlier examples are retained as algebraic non-identity checks, but should not be cited as the decisive constrained test.

## 3. Transverse test on the unit-vector constraint

Work in flat \(1+1\) Minkowski spacetime with coordinates \((t,x)\) and metric \(\operatorname{diag}(-1,+1)\). Let \(\kappa\ne0\), and choose the smooth fields
\[
A^\mu=(\cosh(\kappa x),\sinh(\kappa x)),
\qquad
\phi=\frac{t^2}{2}.
\]
Then
\[
A_\mu=(-\cosh(\kappa x),\sinh(\kappa x)),
\qquad A^\mu A_\mu=-\cosh^2(\kappa x)+\sinh^2(\kappa x)=-1
\]
everywhere. The unit-timelike-vector constraint is obeyed exactly.

Write \(u=\kappa x\). Since \(p_\mu=(t,0)\) and \(p^\mu=(-t,0)\), direct coordinate evaluation of
\[
B^\nu=p_\mu\partial^\nu A^\mu-\partial_\mu(A^\mu p^\nu)
\]
gives
\[
B^0=\cosh u+\kappa t\cosh u,
\qquad B^1=\kappa t\sinh u.
\]
At \(t=0\),
\[
B^\mu=(\cosh u,0).
\]

A unit spacelike vector orthogonal to \(A^\mu\) is
\[
n^\mu=(\sinh u,\cosh u),
\qquad n_\mu=(-\sinh u,\cosh u).
\]
It satisfies \(n_\mu A^\mu=0\) and \(n_\mu n^\mu=+1\). Its contraction with the discrepancy is
\[
n_\nu B^\nu=-\sinh u\cosh u
=-\frac12\sinh(2u).
\]
For generic \(x\ne0\), this is nonzero.

Consequently the discrepancy has a component tangent to the unit-vector constraint surface. The multiplier contribution is purely longitudinal and projects out:
\[
n_\nu(\lambda A^\nu)=0,
\qquad
n_\nu(E^\nu_{\rm Fu,4}-E^\nu_{\rm action,norm})
=-b\sinh u\cosh u\ne0
\]
for generic \(b\ne0\), \(x\ne0\). The two normalized vector Euler operators therefore remain different after imposing \(A^2=-1\); the difference cannot be repaired by redefining \(\lambda\).

This is an **off-shell** test: the fields are not asserted to solve the complete AeST equations. Off-shell is the appropriate setting for comparing two claimed Euler derivatives of the same action.

## 4. Noether-identity residual for the same test

The November 17 audit defines the diffeomorphism identity using the **unnormalized** variational derivative
\[
E_A^\mu=(\sqrt{-g})^{-1}\frac{\delta S}{\delta A_\mu}.
\]
On that convention, replacing the action-derived vector derivative by the printed Eq. (4) changes it by
\[
\Delta E_A^\mu=2bB^\mu,
\]
because Eq. (4) is written after dividing the entire vector equation by two. The corresponding change in the diffeomorphism identity is
\[
\Delta\mathcal N_\nu
=2b\left(B^\mu F_{\nu\mu}-A_\nu\nabla_\mu B^\mu\right).
\]

For the fields in §3, at \(t=0\) one has
\[
F_{01}=\kappa\sinh u,
\qquad \nabla_\mu B^\mu=\kappa\cosh u.
\]
In particular,
\[
B^\mu F_{0\mu}-A_0\nabla_\mu B^\mu
=\kappa\cosh^2 u\ne0.
\]
Thus the same constrained configuration also produces a nonzero residual in the off-shell diffeomorphism identity if the printed vector equation is substituted as though it were the Euler derivative of the printed action. This corrects the earlier audit's reliance on the longitudinal examples for its Noether-residual argument.

## 5. Independent literature comparison

The relevant published sources are not all the same kind of evidence:

1. Skordis & Złośnik (2021), PRL 127, 161302, [arXiv:2007.00082](https://arxiv.org/abs/2007.00082), Eq. (5), supplies the AeST covariant action with the \(2(2-K_B)J^\mu\nabla_\mu\phi\) interaction.
2. Skordis & Złośnik (2022), PRD 106, 104041, [arXiv:2109.13287](https://arxiv.org/abs/2109.13287), uses the same interaction in its Minkowski perturbative action.
3. Bataki, Skordis & Złośnik (2024), PRD 110, 044015, [arXiv:2307.15126](https://arxiv.org/abs/2307.15126), gives the Hamiltonian construction. Its canonical momentum (Eq. 27) contains \(K_B E^i+(2-K_B)(\sigma A^i+\chi D^i\phi)\), consistent with the interaction coefficient \(b\) relative to the Maxwell term. This is an independent normalization cross-check, not yet a full reproduction of the covariant vector Euler equation from all Hamilton equations and constraints.
4. Fu, He, Sui & Zhang (2024), Chinese Physics C 48, 045105, [DOI:10.1088/1674-1137/ad2360](https://doi.org/10.1088/1674-1137/ad2360), prints the same covariant action and a vector equation with the doubled coefficient in Eq. (4).

A homogeneous FLRW background with \(A^\mu\) purely temporal does not expose this discrepancy: the relevant spatial/vector-gradient structure vanishes on that background. Background equation agreement therefore cannot validate the disputed off-shell vector equation.

No author-confirmed erratum or correction is established by this audit. The likely typographical-error interpretation is a **working diagnosis**, not a citation to an official correction.

## 6. Current conclusion and closure gates

**Established in this recheck [D]:**
- Direct variation of the displayed action gives coefficient \(b=2-K_B\) in the normalized vector equation.
- Fu et al. (2024) print \(2b\) in the corresponding normalized equation.
- The difference has a nonzero tangent projection on an exactly unit-timelike vector configuration.
- The same example gives a nonzero change in the off-shell diffeomorphism identity.

**Still open [O]:**
1. Reproduce the covariant vector equation from the full Hamiltonian equations, including all primary/secondary constraints, in the same field basis and normalization.
2. Compare the 2021/2022 derivations and the 2024 paper's conventions line by line; obtain an author/journal confirmation if possible.
3. Re-run any physical branch, stability, perturbation, or cosmological conclusions that used Fu et al. Eq. (4) as the action-derived vector equation. A coefficient correction can alter those results; none are promoted by this note.
4. Extend the constrained projection test and Noether residual to a general symbolic/covariant derivation, not just this flat 1+1 off-shell witness.

**Scope:** This resolves a specific internal consistency question in the imported AeST scaffold. It does not supply the missing first-principles ITT/G.O.D. action, derive \(\mu_{\rm std}\), derive \(a_0=cH_0/(2\pi)\), or establish a complete theory.

## 7. Reproduction snippet

The key algebra can be independently checked by direct differentiation in flat coordinates:

```python
import sympy as sp

t, x, k = sp.symbols("t x k", real=True, nonzero=True)
C, S = sp.cosh(k*x), sp.sinh(k*x)

Aup = [C, S]
pdown = [t, 0]
pup = [-t, 0]
# Minkowski inverse metric diag(-1, +1), so partial^0 = -partial_t.
partials_up = [
    [-sp.diff(Aup[i], t), sp.diff(Aup[i], x)]
    for i in range(2)
]
B = []
for nu in range(2):
    first = sum(pdown[mu] * partials_up[mu][nu] for mu in range(2))
    second = sum(sp.diff(Aup[mu] * pup[nu], (t, x)[mu]) for mu in range(2))
    B.append(sp.simplify(first - second))

B_at_t0 = [sp.simplify(v.subs(t, 0)) for v in B]
n_down = [-S, C]
projection = sp.simplify(sum(n_down[i] * B_at_t0[i] for i in range(2)))
assert sp.simplify(B_at_t0[0] - C) == 0
assert sp.simplify(B_at_t0[1]) == 0
assert sp.simplify(projection + S*C) == 0
print(B_at_t0, projection)  # [cosh(k*x), 0], -sinh(k*x)*cosh(k*x)
```
