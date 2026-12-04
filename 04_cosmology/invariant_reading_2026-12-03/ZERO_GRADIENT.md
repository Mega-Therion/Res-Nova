# The zero-gradient formula

Written 2026-12-03. Tier of the identification: [O]. The vanishing of the channels at x = 0 is [P]. No tier promotion. `CANON.md` is not amended. Ω_Λ, ln 2, and a₀(z) are not inputs.

## What is nonzero at x = 0

The live potential is the definite integral

F_std(x) = ∫_0^x t μ_std(t) dt,

so F_std(0) = 0, and with it H(0) = 0 and L_std(0) = 0. The field equation ∇·(μ ∇Φ) = 4πGρ sees only F′_std = x μ_std. An additive constant in the Lagrangian is invisible to that equation at every x, including zero. Restoring the constant the definite integral removed gives

ℒ = − (a₀² / 8πG) F_std(x) − Λ.

At x = 0 the channels contribute nothing, and the whole density is this constant. In mass per volume,

ρ_{x=0} = Λ / c².

Λ here is an energy per volume. It is not the arcsinh density. That one sits at x = 2π and is already written in `BOUNDARY_TERM.md`.

## The constraint that makes Λ one number

Sequestering (Kaloper and Padilla; the local form in arXiv:1505.01492, equation 2) replaces a free local vacuum term by a four-volume average. With

⟨Q⟩ = ∫ d⁴x √−g Q / ∫ d⁴x √−g,

the gravitational equation is

M_Pl² G^μ_ν = T^μ_ν − (1/4) δ^μ_ν ⟨T^α_α⟩.

Split the stress tensor into the local vacuum piece and the excitations, T^μ_ν = −V_vac δ^μ_ν + τ^μ_ν. The constant V_vac cancels between T and the average. What remains, and what is nonzero at zero gradient, is

Λ = ⟨τ^α_α⟩ / 4.

That is the formula. The local vacuum loops, including a Planck-scale piece, drop out. The average is one number for the whole spacetime, so the reading does not run with redshift. Nothing in it is today's Ω_Λ, ln 2, or a function a₀(z).

## What the formula does not evaluate

⟨τ^α_α⟩ runs over the whole four-volume, future included. The catalogs do not contain that integral. The same paper says the finite remainder is measured by the spacetime, not calculated from a local density.

Substituting today's dust for the average is a different expression. For the O3 free Pantheon+ row, h = 0.6840 and Ω_m = 0.3018, that substitute is ρ_m/4 = 6.630×10⁻²⁸ kg m⁻³, about a tenth of the surveyed 6.136×10⁻²⁷ kg m⁻³. It is not Λ.

The local sequester adds a further finite piece ΔΛ on top of ⟨τ⟩/4. That piece is radiatively stable, and the paper leaves it to a measurement. So the formula fixes the kind of object the zero-gradient density is. It does not return the surveyed number. The size stays [O].
