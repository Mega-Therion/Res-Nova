# Real data used: Reynolds (2021) AGN reflection-spin subsample

**Access date:** 2026-08-25

## Citation

C. S. Reynolds, “Observational Constraints on Black Hole Spin,” *Annual Review of Astronomy and Astrophysics* **59**, 117–154 (2021), DOI: 10.1146/annurev-astro-112420-035022. The public text/table used for transcription is available at:

https://inspirehep.net/files/a07c00b3120144570c70452f1a286436

The values in `reynolds2021_table1_twosided_spins.csv` are a verbatim numeric transcription of the **ten two-sided** dimensionless spin estimates in Table 1, lines 1053–1155 of the retrieved text. They are not synthetic values and were not selected based on the corpus corridor.

## Inclusion rule

The primary sample contains every Table 1 entry for which the review prints a central spin value and both lower and upper 90% bounds. The following Table 1 entries are excluded from the count because they are one-sided lower limits and cannot be assigned to, inside, or outside a narrow corridor without an additional unprovided likelihood model: Ark 564, Mrk 766, NGC 4051, NGC 1365, 1H 0707-495, IRAS 13224-3809, Tons 180, ESO 362-G18, Mrk 335, Mrk 110, NGC 3783, 1H 0323+342, NGC 4151, Mrk 79, IRAS 13197-1627, 3C 120, Mrk 841, Ark 120, RBS 1124, 1H 0419-577, PG 0804+761, PG 2112+059, H 1821+643, IRAS 00521-7054, Fairall 51, and Mrk 1501.

This two-sided-only restriction is a reproducibility rule, not an attempt to define a representative physical population. It produces a small, heterogeneous, selected sample.

## Units and uncertainty convention

The `spin_central`, `spin_lower_90`, and `spin_upper_90` fields are the dimensionless Kerr spin parameter \(a_*\). Per the Table 1 footnote, spin intervals are 90% ranges. Object masses are intentionally not transcribed because the corridor test uses only spin.

## Crucial selection-effect caveat

Reynolds states that the Table 1 objects were singled out in part because they are sufficiently X-ray bright for high-quality spectra, and that rapidly spinning black holes are expected to be overrepresented in flux-limited samples because radiative efficiency depends strongly on spin (review lines 1039–1040 and 1187). Kammoun, Nardini & Risaliti (2018), *A&A* **614**, A44, also notes the stronger flux-limited spin bias and modeling limitations of reflection measurements:

https://www.aanda.org/articles/aa/full_html/2018/06/aa32377-17/aa32377-17.html

Consequently, an exact binomial p-value under the corpus’s uniform-spin null is a **formal conditional calculation**, not evidence that the underlying astrophysical spin population clusters in the corridor.
