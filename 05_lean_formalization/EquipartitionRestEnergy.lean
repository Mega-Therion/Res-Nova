import Mathlib

/-!
# Rest energy from horizon equipartition (2026-12-01)

Holographic bit count on a sphere of radius `r`: `N = 4 π r² c³ / (G ħ)`.
Unruh temperature (as energy, `k_B T`) at the sphere's gravitational acceleration `g = G M / r²`:
`k_B T = ħ g / (2 π c)`.
Equipartition over the bits, `E = ½ N k_B T`, gives exactly `E = M c²`.

This is pure algebra over the reals. The physical inputs (the holographic count, the Unruh temperature and
equipartition) are assumptions carried by the definitions below. They are not derived here.
-/

namespace EquipartitionRestEnergy

/-- Holographic number of bits on a sphere of radius `r`. -/
noncomputable def bits (G ħ c r : ℝ) : ℝ := 4 * Real.pi * r ^ 2 * c ^ 3 / (G * ħ)

/-- Unruh temperature times `k_B` at acceleration `g`. -/
noncomputable def unruhEnergy (ħ c g : ℝ) : ℝ := ħ * g / (2 * Real.pi * c)

/-- Equipartition of the bits at the Unruh temperature of the Newtonian field `G M / r²` gives `M c²`. -/
theorem equipartition_eq_rest_energy (G ħ c M r : ℝ)
    (hG : G ≠ 0) (hħ : ħ ≠ 0) (hc : c ≠ 0) (hr : r ≠ 0) :
    (1 / 2 : ℝ) * bits G ħ c r * unruhEnergy ħ c (G * M / r ^ 2) = M * c ^ 2 := by
  unfold bits unruhEnergy
  have hπ : Real.pi ≠ 0 := Real.pi_ne_zero
  field_simp
  ring

/-- The de Sitter (cosmological event) horizon: radius `c / H`, surface gravity `c H`. Equipartition of its
holographic bits at the Gibbons–Hawking temperature gives `c⁵ / (G H)`. That is exactly twice the mass-energy
`M_crit c²` of the critical-density sphere inside, where `M_crit = H² R³ / (2 G)`. The factor 2 is the magnitude
of the Komar (active) mass of vacuum energy, `ρ + 3p = -2ρ` (Padmanabhan's holographic equipartition). -/
theorem horizon_equipartition (G ħ c H : ℝ)
    (hG : G ≠ 0) (hħ : ħ ≠ 0) (hc : c ≠ 0) (hH : H ≠ 0) :
    (1 / 2 : ℝ) * bits G ħ c (c / H) * unruhEnergy ħ c (c * H) = c ^ 5 / (G * H) ∧
    (1 / 2 : ℝ) * bits G ħ c (c / H) * unruhEnergy ħ c (c * H)
      = 2 * (H ^ 2 * (c / H) ^ 3 / (2 * G)) * c ^ 2 := by
  have hπ : Real.pi ≠ 0 := Real.pi_ne_zero
  unfold bits unruhEnergy
  constructor
  · field_simp
    ring
  · field_simp
    ring

end EquipartitionRestEnergy
