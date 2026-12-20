#!/usr/bin/env bash
# Res-Nova local verification gate.
#
# This runs the checks that .github/workflows/verify.yml declares.
#
# HISTORICAL NOTE (corrected 2026-09-14): this header previously stated that
# Actions was locked account-wide for billing and never executed. That is no
# longer true -- runs on 2026-09-14 provision a runner and execute steps
# normally. The ~9s "failures" were REAL: the claim-hygiene job was failing on
# the merge result, not being skipped. Do not read a fast failure as a skipped
# one. Run this script locally before pushing either way.
#
# Lean kernel verification is deliberately NOT here — it is a release gate
# (Mathlib is multi-GB), same as the workflow says. Run
# 05_lean_formalization/verify_all_proofs.sh for that.
set -uo pipefail
cd "$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/.." && pwd)"

fails=0
step() {
  local name="$1"; shift
  printf '%-34s ' "$name"
  if out="$("$@" 2>&1)"; then
    echo "PASS"
  else
    echo "FAIL"
    printf '%s\n' "$out" | sed 's/^/    /'
    fails=$((fails + 1))
  fi
}

step "py_compile" bash -c 'python3 -m py_compile 02_galaxy_dynamics/*.py 06_foundations/nu6_total_embedding/*.py scripts/check_claim_consistency.py scripts/verify_primary_source_provenance_183.py scripts/verify_ops_deployments_185.py scripts/verify_defensible_manuscript_188.py 05_lean_formalization/check_manuscript_inventory.py 05_lean_formalization/verify_e8_cartan_bridge.py scripts/render_mvpc_fixtures.py scripts/run_mvpc_adapter.py 03_observer_jwst/gate2_inference.py 03_observer_jwst/jwst_zgt10_targets.py 03_observer_jwst/pom1v2_blind_kids_legacy.py 03_observer_jwst/pom1_intrinsic_dipole_diagnostic.py 03_observer_jwst/trinity1_real_archive_crosscheck.py 03_observer_jwst/highz_kinematic_ywr_audit.py 04_cosmology/o4_jwst_a0z_run.py 04_cosmology/dipole_multiprobe_crosscheck.py 06_unification_and_spin/unified_spine_v2/*.py'
step "claim consistency" python3 scripts/check_claim_consistency.py
step "claim registry" python3 scripts/validate_claim_registry.py
step "claim registry fixtures" python3 scripts/test_claim_registry_fixtures.py
step "gate2 inference self-test" python3 03_observer_jwst/gate2_inference.py --self-test
step "jwst z>=10 target check" python3 03_observer_jwst/jwst_zgt10_targets.py --check
step "o4 jwst a0(z) self-test" python3 04_cosmology/o4_jwst_a0z_run.py --self-test
step "pom1v2 blind kids-legacy self-test" python3 03_observer_jwst/pom1v2_blind_kids_legacy.py --self-test
step "pom1 intrinsic/dipole self-test" python3 03_observer_jwst/pom1_intrinsic_dipole_diagnostic.py --self-test
step "trinity1 archive self-test" python3 03_observer_jwst/trinity1_real_archive_crosscheck.py --self-test
step "highz kinematic ywr self-test" python3 03_observer_jwst/highz_kinematic_ywr_audit.py --self-test
step "dipole multiprobe self-test" python3 04_cosmology/dipole_multiprobe_crosscheck.py --self-test
step "dispersion quadrature self-test" python3 02_galaxy_dynamics/dispersion_quadrature_audit.py --self-test
step "toeplitz ywr dual self-test" python3 02_galaxy_dynamics/verify_toeplitz_ywr_dual.py --self-test
step "provenance audit 183 self-test" python3 scripts/verify_primary_source_provenance_183.py --self-test
step "provenance audit 183 check" python3 scripts/verify_primary_source_provenance_183.py --check
step "axisym aest efe 184 self-test" python3 02_galaxy_dynamics/aest_nonspherical_efe.py --self-test
step "ops deployments 185 self-test" python3 scripts/verify_ops_deployments_185.py --self-test
step "r3 screening gate 186 self-test" python3 02_galaxy_dynamics/aest_r3_covariant_screening_gate.py --self-test
step "nu6 pass3 closure 187 self-test" python3 06_foundations/nu6_total_embedding/verify_nu6_pass3_closure.py --self-test
step "defensible ms 188 self-test" python3 scripts/verify_defensible_manuscript_188.py --self-test
# "defensible ms 188 check" retired 2026-12-01: the monograph was removed on purpose in a3d153e6.
step "covariant spherical 214 self-test" python3 02_galaxy_dynamics/verify_aest_covariant_spherical_214.py --self-test
step "spherical bvp sweep 214 self-test" python3 02_galaxy_dynamics/aest_spherical_bvp_sweep.py --self-test
step "unified spine v2 verification" python3 06_unification_and_spin/unified_spine_v2/verify_unified_spine_gaps.py
step "inward bridges 4-8 SymPy/NumPy" python3 06_unification_and_spin/unified_spine_v2/verify_inward_bridges_4_to_8.py --self-test
step "new directions SymPy/NumPy" python3 06_unification_and_spin/unified_spine_v2/verify_new_directions.py
step "pom1v2 radial slope diagnostic" python3 03_observer_jwst/pom1v2_radial_slope_diagnostic.py
step "floor2 3-gen flavor probe" python3 06_unification_and_spin/unified_spine_v2/floor2_su3_flavor_probe.py
step "mushroom toroidal vortex probe" python3 06_unification_and_spin/unified_spine_v2/mushroom_toroidal_vortex_probe.py
step "lean target inventory" python3 05_lean_formalization/check_target_inventory.py
step "E8 NumPy/SymPy Cartan check" python3 05_lean_formalization/verify_e8_cartan_bridge.py
step "lean manuscript inventory" python3 05_lean_formalization/check_manuscript_inventory.py
step "mvpc fixture manifests" python3 scripts/render_mvpc_fixtures.py --check
# Publication identity. Offline by default so the gate stays fast and works
# without network; CI and release run --online to check DataCite agreement.
step "publication metadata audit" python3 scripts/audit_publication_metadata.py
step "publication audit self-test" python3 scripts/audit_publication_metadata.py --self-test
# Physics grounding. A module a manuscript offers as evidence must say what its
# symbols denote; 0 sorry is not the same as touching the world.
step "physics grounding audit" python3 scripts/grounding_audit.py --check
# Retired constructions must not appear on a live surface. CURRENT_STATE_READ_
# THIS_FIRST.md said so in prose; this enforces it.
step "corpus surfaces self-test" python3 scripts/corpus_surfaces.py
step "dead-branch scan" python3 scripts/dead_branch_scan.py --check
step "dead-branch self-test" python3 scripts/dead_branch_scan.py --self-test
# Every retired entity and Zenodo correction has an entry in docs/ERRATA.yaml.
step "errata coverage" python3 scripts/check_errata.py
step "errata self-test" python3 scripts/check_errata.py --self-test
step "dead-branch permissiveness" python3 scripts/dead_branch_scan.py --regression
# One tier vocabulary. Four were in simultaneous use before 2026-09-20.
step "tier legend" python3 scripts/tier_legend_check.py --check
step "tier legend self-test" python3 scripts/tier_legend_check.py --self-test
step "current-state freshness" python3 scripts/current_state_freshness.py
step "current-state self-test" python3 scripts/current_state_freshness.py --self-test
# YAML frontmatter validity check.
step "frontmatter validity" python3 scripts/check_frontmatter.py --check
step "frontmatter self-test" python3 scripts/check_frontmatter.py --self-test
# Public Hugging Face card: pushed to the Hub on every push to main. It claimed
# a Cassini pass the corpus itself refutes until 2026-09-30.
step "hf dataset card" python3 scripts/test_hf_card.py
step "hf dataset card self-test" python3 scripts/test_hf_card.py --self-test
# Physics witnesses must reproduce their committed receipts byte-for-byte. A
# receipt that no longer matches its script is a claim nobody re-ran.
receipt_check() {
  python3 "$1" >/dev/null || return 1
  git diff --exit-code -- "$2"
}
step "witness: mu_std calculus receipt" receipt_check scripts/verify_mu_std_cassini_and_limits.py scripts/repro/cassini_clearance_receipt.json
step "witness: dwarf wind receipt" receipt_check scripts/verify_dwarf_screening_receipt.py scripts/repro/dwarf_wind_receipt.json
# The scorecard is the single point of truth the web portal reads; a stale or
# hand-edited one must fail the build (Chyren 2026-12-20), not ship silently.
step "scorecard freshness" python3 scripts/build_unified_scorecard.py --check
# Public visualizer (Vercel). Its ledger and Lean panel are generated from the
# registry and the real module sources, and its physics engine is the live
# mu_std inversion -- until 2026-09-30 it ran the falsified mu_dual unchecked.
step "sparc benchmark tables in sync" python3 scripts/sparc_benchmark_tables.py --check
step "sparc benchmark self-test" python3 scripts/sparc_benchmark_tables.py --self-test
step "sparc model parity (synthetic)" python3 02_galaxy_dynamics/test_sparc_parser.py
step "axisym QUMOND EFE solver test" python3 02_galaxy_dynamics/test_qumond_axisym_efe.py
step "Vainshtein family exponent test" python3 02_galaxy_dynamics/test_vainshtein_family_bounds.py
step "witness: Vainshtein family receipt" receipt_check 02_galaxy_dynamics/vainshtein_family_bounds.py 02_galaxy_dynamics/VAINSHTEIN_FAMILY_BOUNDS.json
step "Mercury eccentric-orbit precession receipt" python3 02_galaxy_dynamics/vainshtein_preq.py
step "witness: primary Vainshtein precession receipt" receipt_check 02_galaxy_dynamics/vainshtein_preq.py 02_galaxy_dynamics/VAINSHTEIN_PREQ.json
step "sparc summary invariants" python3 scripts/validate_sparc_reproduction.py 02_galaxy_dynamics/SPARC_175_summary.json --measurement 02_galaxy_dynamics/A0_MEASUREMENT.json
step "json numeric comparator self-test" python3 scripts/compare_json_numeric.py --self-test
step "visualizer ledger in sync" python3 scripts/export_visualizer_ledger.py --check
step "visualizer physics" node scripts/test_visualizer_physics.mjs
# Canon (2026-12-02): CANON.md must match the data files, the baseline paper,
# RULINGS.md and the always-on agent rules file. One fixed reference point,
# so agents stop re-deriving the theory from older files.
step "canon card" python3 scripts/check_canon.py
step "canon card self-test" python3 scripts/check_canon.py --self-test

echo
if [ "$fails" -eq 0 ]; then
  echo "LOCAL GATE: PASS"
else
  echo "LOCAL GATE: FAIL ($fails check(s))"
fi
exit "$fails"
