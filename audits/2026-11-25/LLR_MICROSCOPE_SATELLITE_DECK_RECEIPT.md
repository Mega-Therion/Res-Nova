# LLR–MICROSCOPE comparison, satellite simulator, and deck receipt

**Date:** 8 December 2026  
**Status:** conditional analysis package, exploratory simulator, presented nine-slide deck

The comparison report separates the compressed LLR active-source bound from the passive MICROSCOPE Ti–Pt constraint. The active scan minimum is `9.02 × 10^-3` against an adopted LLR scale of `3.9 × 10^-14`. MICROSCOPE reports `[-1.5 ± 2.3(stat) ± 1.5(syst)] × 10^-15`, with a conditional quadrature scale of `2.746 × 10^-15`. The two channels are not identified: the source weights and passive test-body weights require an action-derived map.

The satellite tool is a deterministic exploratory integrator, not a validated AeST solver. Its live universal benchmark produces zero residual. The stored conditional active endpoints produce a maximum toy radial residual of approximately `1.08 × 10^-6 m` at 700 km over two orbits. The held branch is an explicit zero placeholder because no finalized branch posterior is present. The tool does not issue a D7 no-go.

The deck was initialized in native PPTX mode with nine slides and passed the Slides completion gate with all pages edited. Stable resource:

`manus-resource://manus-slides/deck/res-nova-llr-compression-and-fut-mxf5k2p4-5ce8a50e`

## Deck inventory

1. Title and scope.
2. One live theory, two measured channels.
3. The compressed LLR stress test.
4. MICROSCOPE Ti–Pt is a passive constraint.
5. The source-to-test map is the missing bridge.
6. Conditional chains support the universal benchmark.
7. Branch-resolved satellite residual simulator.
8. Future AeST observation program.
9. Status gates.

## Verification performed

The simulator was compiled with `python3 -m py_compile` and run with two orbits at 360 samples per orbit. The output contains four branches and `2,884` CSV rows. Assertions confirmed a zero minimal-benchmark residual and nonzero conditional-envelope residuals. The deck completion gate reported `9 slide(s), all edited`.

## Artifact inventory

- `LLR_MICROSCOPE_ACTIVE_PASSIVE_COMPARISON.md`
- `simulate_branch_resolved_satellite_residuals.py`
- `satellite_residuals_demo/branch_residual_summary.json`
- `satellite_residuals_demo/branch_residual_timeseries.csv`
- `LLR_MICROSCOPE_SATELLITE_DECK_RECEIPT.md`
