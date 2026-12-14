# Respective dwarf residuals (2026-12-13)

R.W. Yett took this conjecture on 2026-12-13.

The same isolated estimator is applied separately to each of these 45 objects. Each one prefers it to Newton. Nine lie inside the score's own budget. The other residuals stay with their names.

## What is scored

`dwarf_respective.py` uses the `s = 0` estimator in `dwarf_alignment_test.py` and the objects loaded by `dwarf_screening_test.py`.

- The sample is those 45 objects. It includes the SMC, the LMC, and Sagittarius, because that test already scores them.
- Stellar mass-to-light is 2 in the V band. The host speed is 200 km/s. `s = 0`.
- The estimator is the isolated deep-MOND dispersion, `(4 G M a0 / 81)^(1/4)`, with `M` the stellar mass. The host acceleration is not an argument.
- The Newtonian comparator is `G M / (3 r_h)` under the square root.
- A residual is `(log10 σ_obs − log10 σ_pred)^2` divided by the measurement variance plus `0.1^2`. Inside the budget means that residual is under 1.
- The scale is the derived scale already used by those scripts, `A0_DERIVED`. The check prints it. The canon SPARC measurement, `1.1607×10^{-10}` m s^{-2}, is a different number and is not used here.

## Receipt

`python3 02_galaxy_dynamics/dwarf_respective.py` checks the rows below against a fresh evaluation.

- 45 objects.
- Isolated residuals sum to 306.1.
- Newtonian residuals sum to 1628.4.
- Nine residuals are under 1, in this order: Hercules, the SMC, Leo I, Fornax, Antlia II, Bootes III, Sagittarius, Tucana V, Carina.
- The median isolated residual is 4.4.
- Every isolated residual is smaller than the Newtonian residual of the same object.
- The five heaviest residuals are Eridanus IV, Segue 1, Ursa Major II, Ursa Major I, and Willman 1. Together they are 114.9 of the 306.1.
- On this same table, 21 residuals are under 4. That count is a reading of the table. It is not the conjecture.
- Crater II stays on the 2026-12-11 line: observed 2.34 km/s, host-deleted prediction 3.85 km/s. The external-field formula still beats the host-deleted dispersion for that one object. This note does not reopen that comparison.

## The 45 residuals

Dispersions are km/s. `eta` is the host acceleration over the script's scale. `in` means the isolated residual is under 1.

| Object | Isolated residual | Newton residual | σ_obs | σ_iso | σ_N | eta | Budget |
|---|---:|---:|---:|---:|---:|---:|---|
| Hercules | 0.00 | 11.10 | 2.25 | 2.23 | 0.66 | 0.10 | in |
| SMC | 0.00 | 0.88 | 27.60 | 27.92 | 34.28 | 0.21 | in |
| Leo I | 0.04 | 0.79 | 9.29 | 8.89 | 7.56 | 0.05 | in |
| Fornax | 0.05 | 1.69 | 12.10 | 12.77 | 8.96 | 0.09 | in |
| Antlia II | 0.13 | 63.60 | 5.98 | 5.49 | 0.89 | 0.10 | in |
| Bootes III | 0.20 | 6.58 | 1.69 | 2.24 | 0.34 | 0.26 | in |
| Sagittarius | 0.34 | 6.31 | 11.40 | 13.09 | 6.26 | 0.67 | in |
| Tucana V | 0.49 | 8.60 | 1.20 | 0.75 | 0.17 | 0.24 | in |
| Carina | 0.73 | 11.61 | 6.60 | 5.13 | 2.42 | 0.12 | in |
| Sculptor | 1.13 | 6.58 | 9.20 | 6.98 | 4.72 | 0.15 | out |
| Grus I | 1.17 | 20.29 | 2.50 | 1.51 | 0.31 | 0.10 | out |
| Bootes II | 1.46 | 17.11 | 1.92 | 1.15 | 0.33 | 0.31 | out |
| Pegasus III | 1.74 | 19.95 | 2.76 | 1.53 | 0.37 | 0.06 | out |
| Leo VI | 1.77 | 16.95 | 2.85 | 1.33 | 0.27 | 0.11 | out |
| Hydrus I | 2.39 | 27.48 | 2.70 | 1.73 | 0.60 | 0.48 | out |
| Leo II | 2.50 | 13.13 | 7.53 | 5.19 | 3.21 | 0.06 | out |
| Leo V | 2.65 | 14.03 | 3.37 | 1.61 | 0.62 | 0.07 | out |
| Pisces II | 3.09 | 17.60 | 3.72 | 1.57 | 0.47 | 0.07 | out |
| Leo IV | 3.24 | 34.77 | 3.29 | 1.83 | 0.48 | 0.08 | out |
| Crater II | 3.26 | 21.15 | 2.34 | 3.85 | 0.66 | 0.11 | out |
| Carina II | 3.72 | 29.49 | 3.40 | 1.68 | 0.46 | 0.32 | out |
| Pegasus IV | 4.01 | 22.85 | 3.33 | 1.56 | 0.54 | 0.14 | out |
| Sextans | 4.40 | 42.36 | 7.90 | 4.35 | 1.24 | 0.14 | out |
| Bootes I | 4.76 | 57.01 | 4.00 | 2.34 | 0.62 | 0.19 | out |
| Canes Venatici I | 5.64 | 46.39 | 7.66 | 4.36 | 1.53 | 0.06 | out |
| LMC | 7.17 | 9.02 | 20.20 | 37.55 | 40.50 | 0.25 | out |
| Coma Berenices | 7.35 | 48.63 | 3.33 | 1.57 | 0.48 | 0.29 | out |
| Centaurus I | 7.81 | 46.58 | 4.20 | 2.01 | 0.69 | 0.11 | out |
| Aquarius II | 7.84 | 47.39 | 4.70 | 1.60 | 0.33 | 0.12 | out |
| Ursa Minor | 8.54 | 45.54 | 8.86 | 4.50 | 1.85 | 0.17 | out |
| Carina III | 9.01 | 24.71 | 5.60 | 1.02 | 0.33 | 0.43 | out |
| Eridanus II | 9.09 | 50.32 | 6.90 | 3.01 | 0.98 | 0.03 | out |
| Columba I | 9.57 | 42.24 | 5.96 | 1.54 | 0.35 | 0.07 | out |
| Tucana II | 9.64 | 77.74 | 3.80 | 1.39 | 0.22 | 0.24 | out |
| Pictor II | 10.35 | 45.48 | 3.50 | 1.08 | 0.30 | 0.27 | out |
| Draco | 10.51 | 42.32 | 9.55 | 4.50 | 2.11 | 0.15 | out |
| Canes Venatici II | 10.67 | 41.28 | 5.28 | 1.92 | 0.72 | 0.08 | out |
| Horologium I | 11.33 | 37.92 | 4.90 | 1.27 | 0.42 | 0.16 | out |
| Reticulum II | 11.47 | 52.29 | 3.60 | 1.19 | 0.34 | 0.38 | out |
| Tucana IV | 11.95 | 66.58 | 4.30 | 1.17 | 0.20 | 0.28 | out |
| Willman 1 | 15.74 | 46.77 | 4.70 | 1.05 | 0.35 | 0.29 | out |
| Ursa Major I | 22.53 | 101.95 | 7.16 | 1.91 | 0.43 | 0.12 | out |
| Ursa Major II | 23.56 | 97.84 | 6.30 | 1.62 | 0.39 | 0.30 | out |
| Segue 1 | 24.51 | 83.03 | 3.97 | 0.79 | 0.20 | 0.45 | out |
| Eridanus IV | 28.53 | 102.43 | 6.10 | 1.32 | 0.34 | 0.16 | out |

## What this does not say

It does not refit the mass-to-light ratio or the host speed. It does not move the scale onto the canon SPARC value. It does not drop the 36 objects outside the budget. It does not say the external-field column loses for every object. It does not replace R12. R12 already scores a dwarf that is small next to its host with `μ_std` on the dwarf's own field. This note is that score read object by object. The sum 306.1 is the total of these rows.
