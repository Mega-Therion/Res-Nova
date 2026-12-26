# Building `res_nova_manuscript.pdf`

Recipe from the v1.8.0 deposit build (Muse, BLK-1842; Zenodo DOI 10.5281/zenodo.24770546).

1. **Run BibTeX.** `pdflatex res_nova_manuscript && bibtex res_nova_manuscript && pdflatex res_nova_manuscript && pdflatex res_nova_manuscript`. A pdflatex-only run compiles with every citation shown as [?].
2. **Install revtex4-2.** The class (`revtex4-2.cls`, `apsrev4-2.bst`) ships in `texlive-publishers`, which is not in the usual set (latex-base/-recommended, fonts-recommended, pictures, latex-extra, lmodern). Add it.
3. **Four sibling inputs** must sit beside the source: `publication/jewel_scope.tex`, `publication/canonical_citation.tex`, `references.bib`, `reproducibility_appendix.tex`.
4. **A clean build** has no errors, no undefined references or citations, and no rerun warnings. The remaining warnings are cosmetic: hyperref math in section titles, one nameref note, one float specifier. The committed `res_nova_manuscript.pdf` is 57 pages (PDF CreationDate 2026-12-22 00:15 CT). An earlier build note expected 44 pages; that count is stale relative to the committed PDF. This note does not rebuild the PDF.

Brand: academic (light) and showcase (dark) editions follow `research-os/00-shared/brand/BRAND_CANON.md`. This manuscript keeps the journal class (revtex) for submission.
