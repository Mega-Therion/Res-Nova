# Dwarf dispersions at reduced alignment

Script: `dwarf_alignment_test.py`. Data and errors are those of `dwarf_screening_test.py` (45 Milky Way dwarfs, M/L_V = 2, V_MW = 200 km/s).

```text
sigma(s)^2 = (1-s) sigma_iso^2 + s * min(sigma_iso, sigma_efe)^2
```

`s = 1` reproduces the corpus MOND column (chi-squared 625.2 on all 45). Newtonian chi-squared on the same rows is 1628.4.

| Sample | s = 0 | s = 0.533 | s = 1 |
|---|---|---|---|
| All 45 | 306.1 | 400.2 | 625.2 |
| eta > 0.3 (8) | 76.5 | 113.7 | 206.1 |
| eta < 0.15 (23) | 103.1 | 118.5 | 150.5 |

Lower is better. The Cassini ceiling fits these dwarfs better than full external-field suppression. Ignoring the host fits better still. Both s = 0 and s = 0.533 are inside the Park band. The dwarfs do not ask for the alignment Cassini forbids.

The 306.1 at `s = 0` is the sum of one residual per object. Those residuals are named in `DWARF_RESPECTIVE.md`.
