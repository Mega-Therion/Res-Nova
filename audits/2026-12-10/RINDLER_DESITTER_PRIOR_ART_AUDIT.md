# Boundary audit for the substrate hinge

Date: 2026-12-10. This note records what the new modules establish and what they leave open. It does not upgrade a literature resemblance into a derivation.

## Established in Lean

| Statement | Module | Class |
| --- | --- | --- |
| Binary-entropy curvature equals minus Bernoulli Fisher information | `ChiralFisherPotential.lean` | [P] |
| Chiral coordinate `m = 2p − 1` multiplies that information by four | same | [P] |
| `auxPot` is the unique zero-normalized potential of the Fisher-weighted quadratic lean | same | [P] |
| `sinh(artanh(1/(2π))) = 1/√(4π² − 1)` | `DeSitterGudermannianBridge.lean` | [P], conditional on the latitude input |
| `μ_std` of that celerity equals `1/(2π)` | same | [P], same condition |
| Gudermannian equates that latitude with `arctan` of the celerity | same | [P] |

## Left open

- Why the response should be the Fisher-weighted quadratic lean. Uniqueness is inside that response class.
- Why a horizon latitude should be `arcsin(1/(2π))`.
- Identification of proper acceleration with the celerity coordinate.
- Derivation of `a₀`.
- Covariant nonlinear stability, cosmological replacement, and the Standard-Model vacuum.

## Prior-art boundary already in the corpus

`PostulateReduction.lean` already records that the quadrature `√(a² + a_H²)` is imported from Narnhofer–Peter–Thirring and Deser–Levin, and that "inertia proportional to a temperature ratio" is not proved here. `REPRESENTATION_AUDIT_MU_STD_2026-09-16.md` already says the polar-slope and Gudermannian forms are one equivalence class and do not select the law. The new bridge sits inside that boundary: it joins a named latitude input to the existing algebra. Milgrom's interpolating function, entropic-force proposals, and renormalization-group readings remain external motivation, not premises of these theorems.
