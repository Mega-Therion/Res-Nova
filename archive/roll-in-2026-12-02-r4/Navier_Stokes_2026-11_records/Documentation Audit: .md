# Documentation Audit: `SovereignRegularity.lean`

**Date:** 2026-10-08  
**Scope:** documentation comments and declaration names only; no proof-term claim is made here.

## Summary

The file's proof terms are scoped arithmetic/geometric consequences of explicit hypotheses and a direct projection of `h_controlled`. Several comments still describe those declarations as if they encoded vorticity dynamics, the Constantin–Fefferman theorem, a BKM integral, or a Lipschitz alignment condition. The misleading text should be corrected before downstream citation.

## Findings

| Lines | Current comment / name | Why it is misleading | Honest replacement |
|---|---|---|---|
| 11–17 | `# Conditional vorticity bounds for an abstract trajectory` followed by an overview that is otherwise scoped | The heading is acceptable, but “trajectory” can suggest a solution evolution even though no PDE or evolution law occurs in the file. | `# Conditional arithmetic and geometric facts for abstract fields` or retain the heading with “abstract, non-PDE trajectory” explicitly stated. |
| 21 | `lipschitz_implies_angle_modulus: the key geometric step (Constantin-Fefferman 1993)` | The theorem has no Navier–Stokes solution, domain, time variable, high-vorticity set, a.e. quantifier, or source theorem hypothesis. It proves an algebraic consequence for two raw triples. | `lipschitz_implies_angle_modulus: an algebraic unit-vector consequence for two triples; not the Constantin–Fefferman theorem`. |
| 22 | `chiral_iff_lipschitz_constant: equivalence of χ ≥ θ and Lipschitz alignment` | The theorem relates scalar `velocity_chi` and a scalar inequality. It does not mention `u`, `K`, `L`, a direction field, or `SovereignAlignment`. | `chiral_boundary_iff_scalar_gradient_bound: scalar equivalence under explicit positivity and upper-bound assumptions`. |
| 34–35 | `An abstract velocity field: a function from the spatial domain × time to ℝ³.` | The actual type is four nested `ℝ` arguments returning a nested product `(ℝ × ℝ × ℝ)`. No spatial domain, time coordinate, periodicity, regularity, or vector-space structure is specified. | `An unstructured four-real-argument function returning a nested real triple; no PDE or regularity is encoded.` |
| 45–46 | `Sovereign Alignment SA(K, L): vorticity direction ξ = ω/|ω| is L-Lipschitz.` | The structure contains only `K_pos`, `L_pos`, and `kinematic_placeholder : True`; it contains no vorticity, direction, Lipschitz inequality, or field regularity. | `A placeholder proposition carrying positivity of K and L; no Lipschitz condition is formalized.` |
| 51–53 | `The Sovereign Class: velocity fields satisfying SA(K, L) for all time.` | `SovereignAlignment` is not an actual alignment condition and `VelocityField` is not a specified solution class. | `Abstract fields carrying the placeholder positivity condition at every nonnegative parameter.` |
| 58–60 | `The Chiral Invariant χ(u, t) as a function of the sup |∇ξ| on high-vorticity set.` | The definition takes two scalar inputs `sup_grad_xi` and `L_max`; it does not take `u` or `t`, define a supremum, define a gradient, or define a high-vorticity set. | `A scalar function of two supplied real parameters, `sup_grad_xi` and `L_max`; no supremum or gradient is formalized.` |
| 76–78 | `The Sovereign Boundary condition: χ ≥ θ = 0.70.` | `θ` is an arbitrary real parameter in the definition. The value `0.70` is not imposed here. | `A scalar boundary predicate `velocity_chi sup_grad_xi L_max ≥ θ`, with θ supplied by the caller.` |
| 81–86 | `Equivalence Theorem: χ ≥ θ ↔ SA(K, L)` and theorem name `chiral_iff_lipschitz_constant` | The conclusion is `sovereign_boundary ... ↔ sup_grad_xi ≤ L_max * (1 - θ)`. It does not mention `SA`, `K`, `L`, or a direction field. | `Scalar boundary equivalence under `L_max > 0`, `0 ≤ sup_grad_xi ≤ L_max`, and `0 ≤ θ ≤ 1`.` |
| 105–114 | `The Lipschitz-to-Angle Geometric Step` and theorem name `lipschitz_implies_angle_modulus` | No angle `φ` is defined. The theorem existentially chooses `sqrt (1 - cos²)` for two raw triples and proves a scalar identity/bound. It is not a source-accurate Constantin–Fefferman statement. | `unit_triple_distance_gives_sine_bound: algebraic consequence for two unit-norm triples, with no angle object or PDE interpretation.` |
| 191–196 | `Pointwise product bounds (not the BKM time integral)` | This section is now substantially honest. The remaining risk is the structure name `BKMVorticityState`, which may suggest that a BKM object is formalized. | Rename to `PointwiseVorticityBoundState`, or explicitly say in the structure docstring that “BKM” is historical nomenclature and no BKM integral is present. |
| 197–201 | `BKMVorticityState`; `omega_sup` “Vorticity supremum over time t”; `h_controlled` “ADCCL vorticity bound” | `omega_sup` is merely a function `ℝ → ℝ`; no supremum operation, vorticity field, PDE, or ADCCL mechanism is defined. | `sampled_bound : ℝ → ℝ` and `h_controlled : ∀ t ≥ 0, sampled_bound t ≤ B`, or keep the names with explicit “abstract scalar function” wording. |
| 203–209 | `pointwise_vorticity_product_bound` | The theorem is honest about being a product, but “vorticity” remains inherited from an abstract scalar field rather than a defined vorticity norm. | `abstract_product_bound` unless the structure is later connected to a real vorticity definition. |
| 211–218 | `product_bound_below_threshold` | The theorem is correctly arithmetic and explicitly says it is not a PDE criterion. | No substantive correction required; “abstract product” would be even more precise. |
| 220–225 | `assumed_vorticity_bound_projection` | This is now honest and explicitly disclaims global regularity/continuation. | Keep; optionally rename the structure first so the theorem reads `assumed_scalar_bound_projection`. |

## Priority corrections

1. **High priority:** remove the Constantin–Fefferman attribution from line 21 and the “equivalence to Lipschitz alignment” wording at line 22.
2. **High priority:** correct the `SovereignAlignment` and `SovereignClass` comments because their types contain no alignment or Lipschitz predicate.
3. **High priority:** correct the `velocity_chi` comment because no `u`, `t`, supremum, gradient, or high-vorticity set exists in its type.
4. **Medium priority:** rename or explicitly demote `BKMVorticityState` and `omega_sup` to abstract scalar nomenclature.
5. **Medium priority:** rename the triple theorem so “angle” and “Constantin–Fefferman” are not inferred from the declaration name.

## Scope conclusion

The file can remain in the repository as a historical conditional/arithmetic module after these documentation corrections. It should not be imported as evidence of a Navier–Stokes solution, a BKM integral estimate, a Constantin–Fefferman theorem, or global regularity.
