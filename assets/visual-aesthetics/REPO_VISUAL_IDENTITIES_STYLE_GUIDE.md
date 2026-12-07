# Repository Visual Identities — Comprehensive Design System Style Guide

**Edition:** 2026.12  
**Scope:** RES NOVA, 4Leibniz, Nova-Conscientia, Drain the Ouachita Public  
**Primary use:** posters, social banners, motion teasers, research covers, repository landing visuals, and crew-facing promotional materials

---

## 1. System thesis

These identities share one visual premise: serious technical work can be made memorable without becoming loud. Each repository is treated as a distinct instrument with its own material, signal color, geometry, and emotional temperature. The system combines editorial restraint, scientific diagrammatics, archival typography, and carefully controlled motion.

The brand family should feel related across repositories, but never templated. Shared structure creates recognition; repository-specific material and color create meaning.

### Shared principles

1. **Structure before decoration.** The central system, symbol, or diagram must read immediately.
2. **Editorial restraint.** Prefer a few exact visual decisions over many effects.
3. **Material specificity.** Every identity has a physical metaphor: observatory instrument, engraved atlas, fail-closed gate, or submerged field chart.
4. **Signal color is semantic.** Color should indicate energy, measurement, verification, or ecology—not merely add vibrance.
5. **Negative space is a feature.** Empty space gives technical forms authority and makes small copy legible.
6. **Motion reveals structure.** Animation should expose relationships and transitions, never obscure them.
7. **Typography is part of the artifact.** Titles should feel typeset, archival, and stable under motion.

---

## 2. Shared design tokens

### 2.1 Color roles

| Token | Role | Default behavior |
|---|---|---|
| `field-void` | Primary background | Near-black or deep night field; never pure black by default |
| `paper-light` | Archival surface | Warm ivory used by 4Leibniz and selected print applications |
| `structure-silver` | Secondary geometry | Fine lines, construction curves, and technical annotations |
| `signal-accent` | Repository-specific energy | One dominant accent plus one restrained support accent |
| `rule-metal` | Borders and dividers | Hairline rules; can be gold, silver, white, or cobalt by identity |
| `text-primary` | Main title | Highest contrast and strongest typographic weight |
| `text-secondary` | Metadata | Reduced contrast, generous tracking, small caps |

### 2.2 Shared layout

- Default canvas: portrait for posters and landscape for social banners.
- Poster ratio: 3:4 or 4:5; maintain a visible outer rule with generous inset.
- Social banner ratio: 16:9 with a clear text-safe zone on one side.
- Hero symbol: centered or optically centered, occupying roughly 42–62% of the active field.
- Border: hairline, precise, and inset from the trim edge.
- Copy hierarchy: eyebrow or system label → title → descriptor → attribution / call to action.
- Avoid edge-to-edge noise. Every layout needs a quiet field in which the main system can be read.

### 2.3 Typography

Use a two-family system:

- **Display serif:** high-contrast editorial serif for titles, monographs, and formal program names.
- **Technical sans:** geometric or neo-grotesk sans for labels, metadata, versioning, and calls to action.

Rules:

- Use small caps or uppercase sparingly for system labels.
- Add generous tracking to metadata and eyebrow lines.
- Keep title lines short and stable under animation.
- Never use dense invented paragraphs in generated visuals.
- Prefer one strong title and one concise descriptor over several weak claims.

### 2.4 Linework and texture

- Hairline geometry should remain visible at social-preview size.
- Use opacity and line density to create depth before adding blur or glow.
- Construction lines are welcome when they clarify the system.
- Texture must belong to the identity’s material metaphor: foil, engraving, scanline, contour map, or mineral translucency.
- Avoid generic particle fields, gratuitous lens flares, and decorative circuitry.

---

## 3. RES NOVA

### Identity

A near-future observatory artifact: a geometric celestial instrument that turns speculative physics into an editorial object of study.

### Palette

| Token | Suggested value | Use |
|---|---|---|
| `res-field` | `#080D10` | Near-black graphite background |
| `res-gold` | `#B9A77A` | Border, orbit, measurement accents |
| `res-cyan` | `#6FA7B4` | Refractive energy and cool highlights |
| `res-silver` | `#71808A` | Secondary wireframe and construction lines |
| `res-mineral` | `#A7A39A` | Translucent internal polyhedral planes |

### Signature form

A faceted polyhedron nested inside a wireframe sphere, crossed by orbital rings and precise latitude/longitude curves. The object should read as a diagram, a specimen, and an instrument simultaneously.

### Motion language

Slow orbital rotation, restrained cyan-gold shimmer, a gentle internal pulse, one soft measurement scan, and a nearly locked camera. The border and typography remain stable.

### Best applications

Scientific posters, research-program covers, speculative monographs, observatory announcements, and quiet cinematic teasers.

---

## 4. 4LEIBNIZ

### Identity

An engraved mathematical atlas for formal relational information geometry and automated verification in Lean 4.

### Palette

| Token | Suggested value | Use |
|---|---|---|
| `leibniz-ink` | `#111317` | Ink-black field or typography |
| `leibniz-paper` | `#E9E1D0` | Warm archival paper surface |
| `leibniz-gold` | `#B08A3E` | Relational highlights and fine rules |
| `leibniz-ultramarine` | `#2E4D83` | Diagram structure and topology accents |
| `leibniz-red` | `#8D4238` | Rare theorem or warning notation |

### Signature form

Interlocking relational nodes, topology-like arcs, measured grids, engraved notation, and carefully spaced mathematical labels. Use the visual language of a museum scientific plate rather than a software diagram.

### Texture

Fine paper grain, etched ink, engraved hatching, faint registration marks, and subtle plate wear. Texture should reward close inspection but remain quiet at thumbnail size.

### Motion language

Nodes assemble along measured paths; arcs draw themselves with compass-like precision; a theorem or relational chain resolves into a stable diagram. Motion should feel deductive and inevitable.

### Social voice

Formal, lucid, philosophical, and exact. Avoid hype language. Favor terms such as *relational*, *verified*, *formal*, *geometry*, and *proof*.

---

## 5. NOVA-CONSCIENTIA

### Identity

A cybernetic oversight architecture that separates generation from verification and closes the gate when evidence is insufficient.

### Palette

| Token | Suggested value | Use |
|---|---|---|
| `nova-field` | `#090B0F` | Matte near-black system field |
| `nova-white` | `#E8EDF2` | Structure, copy, and verification clarity |
| `nova-cobalt` | `#315A9B` | Generation channel and cool logic traces |
| `nova-signal-red` | `#C4484C` | Gate state, warning, or rejected path |
| `nova-steel` | `#66717C` | Secondary architecture and scanlines |

### Signature form

Two channels converge on a precise gate: one for generation, one for verification. Their relationship should be legible even without labels.

### Texture

Redacted systems document, scanline, signal noise, technical stencil, and severe Swiss spacing. Keep noise sparse and purposeful.

### Motion language

Two streams advance independently, one briefly attempts to pass, the verification gate evaluates, and the final state resolves to a clean accepted or closed configuration. Do not make the system feel chaotic.

### Social voice

Severe, skeptical, systems-literate, and direct. Favor terms such as *oversight*, *verification*, *fail-closed*, *evidence*, and *governance*.

---

## 6. DRAIN THE OUACHITA PUBLIC

### Identity

A submerged field atlas and technical exploration instrument for lidar terrain, lake-bed reconstruction, historical layers, and walk/fly/dive navigation.

### Palette

| Token | Suggested value | Use |
|---|---|---|
| `ouachita-night` | `#071519` | Deep water and night field |
| `ouachita-forest` | `#1E4D42` | Forest, watershed, and regional identity |
| `ouachita-contour` | `#6DAF9B` | Topographic and depth lines |
| `ouachita-amber` | `#D3A35A` | Trail markers and points of interest |
| `ouachita-silt` | `#89988B` | Historical and submerged structure |

### Signature form

Contour lines, bathymetric layers, luminous submerged geometry, route markers, and a sense of vertical exploration. The lake should feel like a navigable dataset, not a postcard.

### Texture

Water depth, field-map paper, faint satellite grain, contour hatching, and geological strata. Use texture to imply place and history.

### Motion language

A contour map resolves into terrain; a route marker glows; the viewpoint descends or glides over the reconstructed lake bed. Motion should feel exploratory and grounded.

### Social voice

Regional, curious, ecological, technically confident, and invitational. Favor terms such as *terrain*, *lake bed*, *lidar*, *history*, *explore*, and *field atlas*.

---

## 7. Social banner system

### Composition

Use a 16:9 landscape canvas. Reserve approximately one-third of the frame as a text-safe zone. Place the primary symbol or system in the opposite two-thirds. Keep the title to one or two lines and the supporting copy to one concise line.

### Banner hierarchy

1. Repository name or program title.
2. One-line identity descriptor.
3. Short action or value phrase.
4. Optional repository URL or release marker.

### 4Leibniz banner behavior

Use an ivory-to-ink contrast, engraved diagram at the visual center, ultramarine relational arcs, and gold rules. The CTA should sound like an invitation to inspect or verify—not a sales claim.

### Nova-Conscientia banner behavior

Use the matte black field, white/cobalt/red channel architecture, and a visible gate. Keep signal red limited to the decision point. The CTA should be short and operational.

### Accessibility

- Maintain high contrast between title and field.
- Do not place small metadata over complex geometry.
- Keep essential text away from the crop edges.
- Never rely on color alone to communicate accepted versus rejected state.

---

## 8. Motion and teaser system

### Default clip

Short, silent, social-first, and built around one transformation. A teaser should establish the identity in the first second, show one meaningful system action, and end on a stable title hold.

### Motion rules

- Use measured movement rather than constant camera drift.
- Prefer line drawing, orbiting, gating, contour reveal, or material shift.
- Preserve title legibility throughout.
- Use one transition language per clip.
- End on a still or near-still frame that can be read as a thumbnail.

### Cross-repository transition

When moving between identities, transition through a shared structural motif—line sweep, fold, contour, or gate—not a generic glitch. The transition should explain why the identities belong to the same family.

---

## 9. Do / do not

### Do

- Use one dominant material metaphor per repository.
- Keep the central diagram optically balanced.
- Let small technical details reward close viewing.
- Use the shared border and typographic hierarchy to establish family resemblance.
- Create compact preview assets for collaboration while preserving full-resolution originals in the repository.

### Do not

- Collapse all repositories into one neon cyberpunk palette.
- Use dashboard chrome as a substitute for visual identity.
- Add dense generated copy that becomes illegible or unreliable.
- Animate every element at once.
- Treat texture as decoration detached from the repository’s subject.

---

## 10. Asset naming and delivery

Use descriptive, stable names:

- `res_nova_concept_<direction>.png`
- `repo_aesthetic_<repository>.png`
- `<repository>_social_banner.png`
- `<identity>_<identity>_teaser.mp4`
- `REPO_VISUAL_IDENTITIES_STYLE_GUIDE.pdf`

Keep source notes beside generated assets. Preserve full-resolution originals in GitHub; use optimized previews for Notion or social sharing when workspace limits require it.

---

## 11. Current asset references

- Res Nova concept package: `Mega-Therion/Res-Nova/assets/visual-aesthetics/res-nova/`
- Companion aesthetics: `Mega-Therion/Res-Nova/assets/visual-aesthetics/companions/`
- 4Leibniz source repository: https://github.com/Mega-Therion/4Leibniz
- Nova-Conscientia source repository: https://github.com/Mega-Therion/Nova-Conscientia
- Drain the Ouachita Public source repository: https://github.com/Mega-Therion/drain-the-ouachita-public
