# Hamilgrangian on the live \(\mu_{\rm std}\) branch — mathematical scope note

**Date:** 2026-12-01  
**Status:** Scalar/rapidity identity [D]; physical channel interpretation [O].  
**Purpose:** Make the live \(\mu_{\rm std}\) rapidity decomposition explicit, distinguish it from the retired \(\mu_{\rm dual}\) construction and from an ordinary Legendre Hamiltonian, and state exactly what is and is not proved.

## 1. The live constitutive pair

On the galaxy-domain branch currently retained by FRONT.md,
\[
\mu_{\rm std}(x)=\frac{x}{\sqrt{1+x^2}},\qquad
F_{\rm std}(x)=\frac12\left[x\sqrt{1+x^2}-\operatorname{arsinh}x\right].
\]
The adopted AQUAL convention is
\[
F'_{\rm std}(x)=x\mu_{\rm std}(x)
=\frac{x^2}{\sqrt{1+x^2}}.
\]
For \(x>0\),
\[
F''_{\rm std}(x)=\frac{x(2+x^2)}{(1+x^2)^{3/2}}>0.
\]
The calculus, rapidity identity, uniqueness implications, and convexity are already formalized in 05_lean_formalization/MuStdUniqueness.lean, especially F_std_of_sinh, theorem_A_conjugacy, theorem_A_constitutive, and F_std_deriv2_pos. This file gives the existing identity an explicit Hamilgrangian reading; it does not add a new physics premise.

## 2. The exact rapidity decomposition

Set
\[
x=\sinh\psi,\qquad \mu_{\rm std}(x)=\tanh\psi.
\]
Because \(\operatorname{arsinh}(\sinh\psi)=\psi\) for real \(\psi\),
\[
F_{\rm std}(\sinh\psi)
=\frac12\left(\sinh\psi\cosh\psi-\psi\right).
\]
Define two scalar functions of rapidity:
\[
H_{\rm rap}(\psi):=\frac12\sinh\psi\cosh\psi,
\qquad
C_{\rm rap}(\psi):=\frac12\psi.
\]
Then the exact identity is
\[
\boxed{F_{\rm std}(\sinh\psi)=H_{\rm rap}(\psi)-C_{\rm rap}(\psi).}
\]
The derivative is
\[
\frac{dF_{\rm std}(\sinh\psi)}{d\psi}
=\frac12(\cosh^2\psi+\sinh^2\psi)-\frac12
=\sinh^2\psi=x^2.
\]
In the gradient coordinate this is precisely \(F'_{\rm std}(x)=x\mu_{\rm std}(x)\). The rapidity expression is therefore an exact reparameterization of the current constitutive potential, not a numerical fit.

The same identity can be written
\[
H_{\rm rap}=\frac14\sinh(2\psi),\qquad
C_{\rm rap}=\frac12\psi.
\]
In the original \(x\) coordinate,
\[
H_{\rm rap}(x)=\frac12x\sqrt{1+x^2},\qquad
C_{\rm rap}(x)=\frac12\operatorname{arsinh}x.
\]

## 3. Why “Hamilgrangian” is mathematically permissible—but not yet a physical mechanism

Calling \(F_{\rm std}=H_{\rm rap}-C_{\rm rap}\) a *Hamilgrangian decomposition* is a legitimate coined name for a difference of two scalar functions with a variational/constitutive role. It is not a standard named object in established Hamiltonian mechanics, and the two pieces do not become independent physical sectors merely because the sum/difference is exact.

There is an important non-uniqueness:
\[
F=(H+G)-(C+G)
\]
for any function \(G\) on the same domain. Without an additional principle that fixes the split, the two channels are not uniquely determined by \(F\) alone. The present choice is natural in rapidity because it separates the hyperbolic product from the linear rapidity term, but that observation is an algebraic motivation—not a proof that one term is bulk kinetic energy and the other is boundary dissipation.

Accordingly, the current classification should be:
- **[D]** the closed-form rapidity decomposition and derivative identity;
- **[O]** interpreting \(H_{\rm rap}\) as a physical kinetic/bulk channel and \(C_{\rm rap}\) as boundary dissipation, entropy cost, or an independently measurable sector;
- **[O]** deriving the split from a spacetime field action, including units, symmetries, boundary terms, and field equations.

Do not promote the physical interpretation until an independent field-level construction selects the channels and yields testable consequences.

## 4. Distinguish it from the ordinary Legendre Hamiltonian

The usual convex Legendre transform of \(F_{\rm std}\) is a separate construction. With conjugate variable
\[
p:=F'_{\rm std}(x)=\frac{x^2}{\sqrt{1+x^2}},
\]
the inverse for \(p\ge0\) is
\[
x(p)=\sqrt{\frac{p^2+p\sqrt{p^2+4}}{2}},
\]
and the ordinary Legendre dual is
\[
\mathcal H_{\rm Leg}(p):=p\,x(p)-F_{\rm std}(x(p)).
\]
Since \(F''_{\rm std}(x)>0\) for \(x>0\), this one-dimensional transform is well-defined on the positive branch. In the deep-MOND limit \(p\to0^+\), \(F\sim x^3/3\), \(p\sim x^2\), and hence
\[
\mathcal H_{\rm Leg}(p)\sim\frac23p^{3/2}.
\]
This Legendre-dual Hamiltonian is **not** the same function as \(H_{\rm rap}(\psi)\). They live in different variables and arise from different operations. Keep both names explicit in any manuscript to avoid conflation.

The historical 05_lean_formalization/Hamilgrangian.lean formalizes an older \(\mu_{\rm dual}=x/(1+x)\) decomposition, whose physical interpolation branch is retired [X] in the current corpus. It remains valid as algebra for its own definitions; it must not be presented as the live \(\mu_{\rm std}\) result. The live rapidity identity is in MuStdUniqueness.lean.

## 5. Small- and large-gradient behavior

Near \(x=0\),
\[
H_{\rm rap}(x)=\frac{x}{2}+\frac{x^3}{4}-\frac{x^5}{16}+O(x^7),
\]
\[
C_{\rm rap}(x)=\frac{x}{2}-\frac{x^3}{12}+\frac{3x^5}{80}+O(x^7),
\]
so the linear terms cancel and
\[
F_{\rm std}(x)=\frac{x^3}{3}-\frac{x^5}{10}+O(x^7).
\]
This is the expected deep-MOND cubic constitutive potential.

At large \(x\),
\[
H_{\rm rap}(x)=\frac{x^2}{2}+\frac14+O(x^{-2}),
\qquad
C_{\rm rap}(x)=\frac12\ln(2x)+O(x^{-2}),
\]
and therefore
\[
F_{\rm std}(x)=\frac{x^2}{2}-\frac12\ln(2x)+\frac14+O(x^{-2}).
\]
These are asymptotic properties of the scalar functions. They do not by themselves identify a boundary term in a spacetime action.

## 6. What would turn the interpretation into physics?

A physical Hamilgrangian claim needs more than the algebraic split. At minimum:

1. **A selection principle:** derive why this split, rather than \((H+G)-(C+G)\), is preferred. It must be independent of the desired answer.
2. **Field-level embedding:** identify the covariant fields and action terms whose restriction or reduction yields these two functions, with consistent units and boundary variations.
3. **Symmetry and conservation:** derive the associated Noether identity/current or explain why no independent current exists.
4. **Independent dynamics:** show that the two channels are separately meaningful under the allowed variations, not just labels for pieces of a single potential.
5. **Discriminating prediction:** identify an observable that differs from the same theory written only in terms of \(F_{\rm std}\), and pre-register a test.

Until these exist, retain the Hamilgrangian as a useful mathematical construction and a research hypothesis about its physical interpretation—not as a proved decomposition of spacetime dynamics or a completed ITT action.
