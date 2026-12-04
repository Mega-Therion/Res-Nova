# The correction channel, evaluated on the circumference

Hypothesis [O]. The algebra of the channel is [P]. The comparison below is arithmetic [D]. No tier promotion. `CANON.md` is not amended. Ω_Λ, ln 2, and a₀(z) are not inputs.

## The term

The live correction is the piece left after the bulk channel cancels. With H = ½x² and F_std = ½[x√(1+x²) − arcsinh x],

L_std(x) = H − F_std = ½x² − ½x√(1+x²) + ½ arcsinh x.

The Poisson normalization already used for this potential, the one whose variation gives ∇·(μ ∇Φ) = 4πGρ, puts the prefactor a₀²/(8πG) on F. The same prefactor on the correction channel is an energy density. Divided by c² it is a mass density:

ρ_∂ = a₀² L_std(x_∂) / (8π G c²).

The monograph's circumference sentence is a₀/c² = 1/(2π R_H) with R_H = c/H₀. The horizon acceleration is c²/R_H, so the one boundary value of x is

x_∂ = (c H₀) / a₀ = 2π.

That uses the present-epoch anchor once. It does not make a₀ a function of redshift. At that point the density is a constant:

ρ_∂ = a₀² L_std(2π) / (8π G c²).

L_std(2π) = 1.020212155343. Of that, ½ arcsinh(2π) = 1.268648750687, and the square-root cancellation leaves −0.248436595344. At large x the same split is the closed form

L_std(x) = ½ ln(2x) − ¼ + O(x⁻²).

The arcsinh is the piece that survives the cancellation. The horizon is what stops it: without a finite x the logarithm runs, and the density would not be a constant.

Receipt: `boundary_term.py`, `boundary_term.json`.

## What it weighs

Tied to the anchor a₀ = cH₀/(2π), the fraction of the critical density is a pure number,

ρ_∂ / ρ_crit = L_std(2π) / (12 π²) = 0.008614.

The O3 free fit reads today's vacuum fraction as 0.698. The ratio of those two fractions is 0.0123. The channel is about 81 times lighter than the surveyed density.

With a₀ held at the published SPARC value 1.1607×10⁻¹⁰ m s⁻², the absolute density is

ρ_∂ = 9.117×10⁻²⁹ kg m⁻³.

The O3 free Pantheon+ density in `RECORD.md` is 6.136×10⁻²⁷ kg m⁻³. The ratio is 0.0149, about 67 times light. The two comparisons differ because one uses the anchor and the other uses the SPARC acceleration directly. Both leave the channel far under the surveyed density.

A factor-of-two convention in the relativistic normalization would move the density by two. It would still be light by more than thirty.

## What this does not touch

The canonical edition already writes Λ₀ into the Einstein–Hilbert term, and its horizon integral still contains a free mutual-information factor. Neither of those is this term. The display equation in that edition is 2 F_std, the whole potential, bulk plus correction. The density above keeps only the correction.

The baryon-acoustic test already kept ρ_Λ constant. This term is a constant too. It is a smaller one. The surveyed vacuum density stays a separate remainder. The boundary reading of the two channels stays [O]. Canon line 5 stays as it is.
