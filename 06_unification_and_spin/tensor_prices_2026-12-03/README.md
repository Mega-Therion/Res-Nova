# Euclidean tensor prices vs the First Rung's open field step (2026-12-03) [O]

Source: "Euclidean geometry in the asymptotic spectrum of tensors" (OpenAI, `openai/math`, preprints, 2026-11-24, 86 pp.), read directly; the reading below is ours.

**What the paper proves.** Over any field there is a price on tensors placed in Euclidean space under which a bit shared by two sites costs their distance. A q-valued label shared by a set S costs W(S)·log₂q, where W is the mean width of the convex hull. For a triangle that is half the perimeter, and a point inside the hull is copied for free (Thm 1.1, 5.3). The price never increases under local maps and adds over independent pieces. Every complete geodesic space built from such prices is **CAT(0)**, meaning curvature ≤ 0 (Thm 4.3).

**Checked here** (`mean_width_check.py`, Monte Carlo): a segment costs 1, an equilateral triangle 1.5 against a Steiner tree of 1.732, and adding an interior point leaves it at 1.5. PASS.

**Against the First Rung (Step 7: bits per site → geometry; κ open):**
1. **A dimensional bridge.** Their price has units of bits × length. The First Rung prices a bit at k_B T ln2. A shared held trit on sites S then carries a geometric price W(S)·log₂3, and the capacity split log₂3 = 1 + log₂(3/2) shows up directly as a price: on a unit triangle, 1.5 + 0.877.
2. **A hard constraint.** Any geometry built from these information prices is CAT(0): flat or negatively curved. So, without an extra ingredient, this route gives geometry like the hyperbolic slices of AdS, the setting where entanglement-builds-space work lives. It cannot by itself produce the positive curvature of a de Sitter horizon or of a sphere around a mass. A field step for ITT that uses it needs a second ingredient, a sign flip or a boundary/horizon term. This is a real wall, found before building on it.
3. **The free interior copy** matches the holographic shape of the rest-energy result: bits counted on a bounding surface, nothing extra for the interior.

**Status:** both boundary tests are scored. An additive boundary energy leaves interior side lengths alone (`boundary_term.py`). A boundary condition that rescales geodesic curvature does force a mean interior curvature, by Gauss-Bonnet (`boundary_backreaction.py`): half the flat turning on a unit disk gives mean K = 1. The horizon temperature is still surface gravity over 2π. That period is not a derivation of a0. No Res-Nova claim changes.
