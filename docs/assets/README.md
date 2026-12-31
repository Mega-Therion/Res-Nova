# HERO-06 — New Matter / First Form (staged)

Staged light and dark SVG heroes for BLK-4382 G2. Root README.md is not wired to these files. SEAL_APPROVED=false: the mark beside the name is an empty geometric diamond only. No Hebrew glyph, Chi-Rho, or seal-math ratio.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="hero-dark.svg">
  <img src="hero-light.svg" alt="RES NOVA — New Matter / First Form, staged geometric hero with fallback seal.">
</picture>

## Audit before this change

Root README already embeds assets/readme_hero_banner.svg (single dark banner). No docs/assets/hero-light.svg or hero-dark.svg pair. Existing banner left unchanged.

## Palette provenance

Dark palette is taken from assets/visual-aesthetics/REPO_VISUAL_IDENTITIES_STYLE_GUIDE.md: field #080D10, gold #B9A77A, cyan #6FA7B4, silver #71808A, mineral #A7A39A. Light ground and light line colors are derived companions, not a recovered Batch-1 light sheet. Signature form in that guide is a faceted polyhedron with orbital curves; this staged plate uses that form quietly and makes no scientific claim.

## Files

| File | Role |
| --- | --- |
| hero-dark.svg | Staged dark SVG, 1280x480 |
| hero-light.svg | Staged light SVG, 1280x480 |
| hero-manifest.json | heroId, SEAL_APPROVED false, fallbackMode geometric, stagedOnly true, SHA-256 |
| verify_hero.py | Zero-dependency verifier |

## Verify

python3 docs/assets/verify_hero.py
