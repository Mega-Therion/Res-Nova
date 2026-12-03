# χ-field CLASS Preflight — Source and Blocker Ledger

**Access date:** 2026-08-25

## Authoritative implementation references

| Reference | Location | Relevance |
|---|---|---|
| CLASS public repository README | https://github.com/lesgourg/class_public | Documents the standard build (`make class`), reference input use, and the public location of `base_2018_plikHM_TTTEEE_lowl_lowE_lensing.ini`. |
| CLASS home page | http://class-code.net/ | Identifies CLASS as the Cosmic Linear Anisotropy Solving System and current project site. |
| Morales-Martínez et al., “Implementation of two-field inflation for CLASS,” arXiv:2105.09747v1 | https://arxiv.org/html/2105.09747v1 | Eq. (1) specifies the action; Eqs. (2)–(3) derive the background stress energy and Klein–Gordon equation for canonical fields; Eqs. (4)–(6) give conformal-time equations. It illustrates that a field implementation begins from an action/potential and carries both energy density and field equation. |
| CLASS_EDE README | https://github.com/mwt5345/class_ede | States that a complete scalar-field EDE implementation evolves scalar perturbations via the perturbed Klein–Gordon equation and supplies adiabatic initial conditions. |
| Bansal, Johnson & Shankaranarayanan, “Disformal interactions in the Dark Sector,” arXiv:2508.17003v1 | https://arxiv.org/html/2508.17003v1 | Eqs. (1)–(3) define an action and the disformal metric transformation with functions \(C(\phi,X)\), \(D(\phi,X)\); Eq. (4) gives invertibility/signature conditions; Eqs. (6)–(14) derive the interaction, stress-energy, and energy-transfer structure. This is evidence that a bare `B_disformal` value alone does not uniquely define a background or perturbation system. |
| van de Bruck & Morrice, “Disformal couplings and the dark sector of the universe,” JCAP 04 (2015) 036, arXiv:1501.03073 | https://arxiv.org/abs/1501.03073 | Establishes that disformal dark-sector models require simultaneous treatment of background, CMB anisotropies, and linear perturbations; its abstract notes instabilities can occur for some disformal couplings. |

## Evidence in the supplied corpus artifact

| Evidence location | Exact finding | Consequence |
|---|---|---|
| `class_public/Makefile`, lines 112–177 | The `SOURCE` object list contains `input.o`, `background.o`, `thermodynamics.o`, `perturbations.opp`, etc., but **not** `chi_it.o`. | `source/chi_it.c` is not compiled or linked into the CLASS executable. |
| `source/chi_it.c`, lines 26–44 | The module only supplies a hard-coded heuristic `w(a)`/`cs2(a)`, unrelated to `m_chi_over_H0` or `B_disformal`; it does not return a stress-energy tensor, derivatives, or a perturbation closure. | It is insufficient to derive the requested CLASS background or perturbation terms. |
| `include/chi_it.h`, lines 12–28 | Header holds an unused parameter struct and exposes only the heuristic background helper/AQUAL function. | No complete CLASS interface is declared. |
| `source/input.c` and `include/background.h` | The supplied CLASS fork accepts `Omega_scf`, `scf_parameters`, and scalar-field initial values. It contains no `has_chi`, `m_chi_H0`, or `B_disformal` parser/state member. | The prior JSON hook sketch does not match the current codebase. |
| `source/background.c`, lines 563–599 and 2789–2826 | The fork already repurposes the existing `scf` slot using `yett_*` functions. | A second χ species cannot be inserted by the JSON’s proposed indices without a full structural extension and a defined action. |
| `source/perturbations.c`, lines 7140–7150 | The current `scf` stress-energy is approximated as `rho_scf * delta_cdm` and zero pressure perturbation, rather than field perturbations. | Existing source assembly is not a χ-field stress-energy implementation. |
| `source/perturbations.c`, lines 9341–9346 | Derivatives of `phi_scf` and `phi_prime_scf` are set to exactly zero. | The existing fork does not evolve a scalar-field perturbation; inserting only the prior sketch’s field ODE would leave the rest of Einstein-source/initial-condition/observable pathway undefined. |
| `cmb_boltzmann_chi_field.py`, lines 93–190 | The Python approximation fixes `E^2(a)` independently to include `Omega_Lambda_Y=ln(2)`, uses an ad hoc `m_eff2`, and uses `h_prime_approx`. | It is explicitly non-self-consistent and does not supply the covariant action, stress tensor, coupling functions, or perturbation initial conditions needed by CLASS. |
| Corpus inventory | The promised `base_2018_plikHM_TTTEEE_lowl_lowE_lensing.ini` was not present in the supplied `class_chi` directory and code search across the supplied organization found no copy. | A Planck-likelihood run cannot be reproduced from the supplied corpus asset; this is secondary to the more fundamental missing χ model definition. |

## Exact blocking inputs

A defensible implementation and CMB prediction require, at a minimum:

1. A covariant action or an unambiguous effective-theory specification, including the scalar kinetic sector and potential \(V(\chi)\).
2. The precise disformal map/coupling functions (for example \(C(\chi,X)\), \(D(\chi,X)\)), the sector(s) to which the field couples, and units/normalization of `B_disformal`.
3. Derived or explicitly provided background equations, \(\rho_\chi\), \(p_\chi\), and their derivatives in CLASS conventions.
4. Derived or explicitly provided linear perturbation equations, including all metric and coupling sources, \(\delta\rho_\chi\), \(\delta p_\chi\), momentum density, anisotropic stress, sound speed/stability conditions, and gauge transformation behavior.
5. Adiabatic (or otherwise specified) initial conditions for each χ perturbation degree of freedom.
6. A cosmological-parameter prescription that avoids double counting: whether `Omega_Lambda=0.685`, `ln(2)`, or another closure quantity is to be used while χ is included self-consistently.

Without these, adding numerical equations would be an unsourced model substitution rather than wiring the corpus χ-field into CLASS. The correct status is therefore **blocked before physics-source modification**, not “compile failure” and not a successful Boltzmann calculation.
