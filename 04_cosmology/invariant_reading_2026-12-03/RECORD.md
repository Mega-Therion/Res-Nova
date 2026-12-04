# The still reading is a density, and the galactic scale is not the expansion

No new fit. `invariant_reading.py` converts published O3 and O4 numbers into a
density per volume and writes `invariant_reading.json`. Constants are CODATA 2018
and are used only for that conversion. Tier of this arithmetic: [D]. No tier
changes. `CANON.md` line 5 is not amended.

## What was aimed at the wrong object

Ω_Λ is the vacuum's share of the critical density today. In flat ΛCDM with
w = −1 that share moves. The density per volume does not. Pinning today's share
to ln 2 can be true at one epoch and nowhere else.

From the O3 Pantheon+ row (Ω_m = 0.3018, h = 0.6840 for the free fit;
Ω_m = 0.3068, h = 0.6802 for the ln 2 point):

| z | free Ω_Λ(z) | ln 2 point Ω_Λ(z) |
|---|---|---|
| 0 | 0.698 | 0.693 |
| 0.5 | 0.407 | 0.401 |
| 1 | 0.224 | 0.220 |
| 2 | 0.079 | 0.077 |
| 1100 | 1.7×10⁻⁹ | 1.7×10⁻⁹ |

The two columns stay close to each other and both leave ln 2 as soon as z moves.
The O3 result, Δχ² = 1.73 and 1.44, says the surveys do not mind today's share
being ln 2. It does not say ln 2 is an invariant.

## The density those same numbers actually fix

ρ_Λ = Ω_Λ · 3H₀² / (8πG).

| Input | ρ_Λ (kg m⁻³) |
|---|---|
| O3 free, Pantheon+ | 6.136×10⁻²⁷ |
| O3 ln 2 point, Pantheon+ | 6.024×10⁻²⁷ |
| O3 free, DES-Dovekie | 6.124×10⁻²⁷ |
| O4 frozen H₀ = 67.36, Ω_m = 0.3153 | 5.836×10⁻²⁷ |
| fraction fixed at ln 2, H₀ = 67.4 | 5.915×10⁻²⁷ |
| fraction fixed at ln 2, H₀ = 73 | 6.938×10⁻²⁷ |

Pinning the fraction to ln 2, at the O3 Hubble value, moves the density by 1.8%
relative to the free Pantheon+ fit. Keeping the fraction at ln 2 and moving H₀
from 67.4 to 73 moves the density by 17%. The distance-scale choice dominates
the label ln 2. Compared with the Planck density c⁵ / (ℏ G²), every row above
is a factor of about 10¹²³ smaller. Fixing the present fraction does not touch
that gap.

Ω_Λ = ln 2 stays [O], as a horizon conjecture, exactly where O3 left it.
It is not the target of the next law. The target that can sit still is ρ_Λ,
or the lock p = −ρ that keeps ρ_Λ still. Neither is derived here.

## The galactic scale

Canon line 5 still declares a₀ = cH₀/2π as a present-epoch anchor [A], with the
2π open [O]. This note does not replace that declaration. It records the limit
the existing measurements already put on it.

On one distance scale the anchor holds to about 5%: ratio 0.993 when SPARC and
cH₀/2π are both on H₀ = 67.4, and 1.046 when both are on H₀ = 73
(`ADDENDUM_SCALE_CONSISTENT.json`). The O4 shape test, normalization left free,
prefers a constant a₀ over H(z) tracking by Δχ² = 16.6
(`O4_HIGHZ_RESULT.json`, `shape_delta_chi2`). The mechanical preference for a
tracking threshold was a flat offset in the route, and the MaNGA run finds that
offset already at z ≈ 0.

So a₀ is a steady galactic scale whose present value lies near cH₀/2π when the
distances and H₀ share a scale. a₀(z) = cH(z)/2π is the reading O4's shape
rejects. The two statements can both stand: the anchor at this epoch, and a
threshold that does not follow the expansion.
