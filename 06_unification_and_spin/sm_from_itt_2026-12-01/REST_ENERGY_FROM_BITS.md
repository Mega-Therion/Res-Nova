# Rest energy from bits: E = Mc² as equipartition at the Unruh temperature (2026-12-01)

## The derivation
Take a sphere of radius r around a mass M.
1. **Bits on the sphere** (holographic count): N = 4π r² c³ / (G ħ).
2. **Temperature of the sphere** (Unruh, at the Newtonian acceleration g = GM/r²): k_B T = ħ g / (2π c).
3. **Equipartition** over the bits: E = ½ N k_B T.

Multiplying out, every factor of ħ, 2π and r cancels: **E = M c²**, exactly.

**Lean.** `05_lean_formalization/EquipartitionRestEnergy.lean`, theorem `equipartition_eq_rest_energy` [P, algebra only]. The three physical inputs are definitions. Lean checks that they combine to M c² with no leftover factors.

## Status
- **[P]** The algebraic identity.
- **[C]** The three inputs, each standard in its own field: the holographic bound ('t Hooft, Susskind), the Unruh temperature (Unruh 1976), and equipartition.
- **[I]/[O]** The reading "rest energy is the thermal energy of the information on any surface enclosing the mass, at the temperature the mass's gravity gives that surface". Verlinde (2010) ran this chain forward, taking E = Mc² as input to obtain Newton's law. Here it runs backward and yields E = Mc² as output. Which direction is fundamental is open.

## The thermodynamics-of-information line
- **Boltzmann (1877):** S = k_B ln W — entropy is the count of microstates, and k_B carries it into joules per kelvin. Every thermodynamic use of entropy below is this counting, including the First Rung's `binEntropy` (`05_lean_formalization/FirstRungTensionMax.lean`).
- **Gibbs (1902):** the ensemble form S = −k_B Σ p ln p — microstate counting weighted by probability, in nats.
- **Szilard (1929):** one bit of information about a system is worth k_B T ln 2 of work.
- **Shannon (1948):** information entropy H = −Σ p log₂ p, in bits, the same form as Gibbs's entropy up to units. (Von Neumann reportedly suggested the name.) **The exact bridge the theory stands on: H bits × k_B ln 2 = S — one bit of Shannon entropy is k_B ln 2 of thermodynamic entropy.** This is why the First Rung's free-energy gap is k_B T ln2 τ(p) with τ measured in bits, and why Lean can prove it against Mathlib's `binEntropy` with no physical axioms.
- **Landauer (1961):** erasing one bit must dissipate at least k_B T ln 2 of heat. "Information is physical."
- **Jacobson (1995):** Einstein's equations follow from δQ = T dS on local horizons at the Unruh temperature.

## Link to the galaxy work
The same Unruh temperature controls the boost ν(g/a₀) (`TEMPERATURE_BAND_TEST.md`, `SPACETIME_TEMPERATURE_MAP.png`). Where a galaxy's surface temperature falls to the de Sitter floor, the thermal energy per bit reaches the cosmic minimum. That is a natural candidate for where the "stickiness" switches on [O].

## The same chain on the cosmic horizon (`horizon_equipartition`, same Lean module)
Apply the three steps to the cosmological event horizon: radius R = c/H, and the Gibbons–Hawking temperature k_B T = ħH/2π (≈ 2.2–2.7 × 10⁻³⁰ K today, the coldest temperature in the universe).

½ N k_B T = c⁵/(G H) = **2 × M_crit c²**. Here M_crit = H²R³/(2G) is the mass of the critical-density sphere inside the horizon [P, algebra].

**Where the factor 2 comes from.** It is the magnitude of the active (Komar) mass of vacuum energy, ρ + 3p = −2ρ. In a pure de Sitter universe the horizon bits and the bulk are therefore in "holographic equipartition" (Padmanabhan 2012, arXiv:1206.4916). His law dV/dt ∝ (N_surface − N_bulk) makes cosmic expansion the approach to that balance [C], which connects to the "expansion slows as space cools" idea [O].

**What an observer sees.** Light emitted at the horizon never reaches the observer. Sources approaching it redshift without limit and appear frozen, then fade, the same as an object falling toward a black-hole horizon. Both are Killing horizons with T = ħκ/(2π c k_B).
