# Gate 3 gravity-corridor verifier mirror (2026-12-26)

This directory is a byte-identical, read-only mirror of the retrievable receipt files in Hood artifact `/home/mega/Chyren/hood/artifacts/2026-12-26__devin__gate3-gravity-corridor/`. It exists so a clean Res-Nova checkout can inspect and rerun the machine check without access to the author's local filesystem.

Files and SHA-256:

- `verify_gate3_gravity.py` — `b68e900b25e947519db9f32b285209df0bae2282d3d210fa4a82863a26df5441`
- `verify_gate3_gravity.out` — `b6b013899c7dc5f5607053a551823a3e783c43c249710b2d6909a6837f2970dc`
- `GATE3_GRAVITY_CORRIDOR.md` — `a90ea741f25f9ddfb3983edb9045336ee5f04fdded8f19856617ee9617c4bb8b`
- `HOOD.json` — `263c8d0361d16c62a747995d2c7527b048f0fd9bd33de13b3ff2c997b91d8fa8`

Reproduction from the repository root:

```bash
python3 02_galaxy_dynamics/gate3_gravity_corridor_2026-12-26/verify_gate3_gravity.py
```

Expected result: exit `0`, `108/108 checks passed; 0 failed`, stdout byte-identical to `verify_gate3_gravity.out`. The mirrored artifact note preserves its original `/tmp/gate3_work` provenance strings; use the repository-local command above for a clean-checkout rerun.

Canonical integration note: `../GATE3_GRAVITY_CORRIDOR_INTEGRATION_2026-12-26.md`.

Mirror erratum governing interpretation: the byte-mirrored `HOOD.json` summary uses `iff` shorthand for the GW170817 structural routes. That metadata is preserved verbatim, but the canonical reading is the corrected one in the integration note and manuscript: `G_{4,X}=0`, constant/zero `G_5`, and disformal `B=0` are sufficient routes, not necessary conditions. Nonzero Horndeski coefficients can in principle cancel in `\mathcal F_T/\mathcal G_T` (for `G_{5,X}=0`, exact cancellation occurs at `G_{4,X}=G_{5,\phi}`); what GW170817 rules out is reliance on uncancelled smallness alone.
