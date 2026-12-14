#!/usr/bin/env python3
"""Regression test for the two-tier claim gate (two_tier_gate.py).

Scans the fixture trees (whose expected classification is known by
construction) and asserts the gate puts every claim in the right bucket.
Exit 0 = all assertions pass (15 assertions).

This tests the claim extractor, which reads claims from Lean sources. It
complements scripts/test_two_tier_gate.py, which tests check_proof_gate.py
(citation integrity of [P] lines that cite a Module.decl).

Run: python3 scripts/test_two_tier_claim_gate.py
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
from two_tier_gate import scan

HERE = Path(__file__).parent
failures = []


def check(cond, label):
    print(("PASS  " if cond else "FAIL  ") + label)
    if not cond:
        failures.append(label)


report = scan(HERE / "two_tier_claim_gate_fixtures")
buckets = {r["claim"]: r["bucket"] for r in report["results"]}

for name in ["doubleNat_one", "doubleNat_eq", "doubleNat_unfold",
             "isBig_simp", "doubleNat_self_iff"]:
    check(buckets.get(name) == "DEFINITION-ONLY",
          f"{name} flagged DEFINITION-ONLY (got {buckets.get(name)})")

for name in ["add_comm_fixture", "ring_fixture", "base_lemma", "uses_base",
             "hyp_fixture", "norm_num_fixture"]:
    check(buckets.get(name) == "SUPPORTED",
          f"{name} SUPPORTED (got {buckets.get(name)})")

check(not report["unclassified"],
      f"no UNCLASSIFIED in fixtures (got {[r['claim'] for r in report['unclassified']]})")
check(not report["errors"], "no ERRORs in clean fixtures")
check(report["claims_total"] == 11,
      f"fixture claim count is 11 (got {report['claims_total']})")

sorry_report = scan(HERE / "two_tier_claim_gate_fixtures_sorry")
check(len(sorry_report["errors"]) == 1 and
      sorry_report["errors"][0]["claim"] == "sorry_fixture",
      "sorry_fixture reported as ERROR")

print()
if failures:
    print(f"REGRESSION TEST: FAIL ({len(failures)} assertion(s) failed)")
    sys.exit(1)
print("REGRESSION TEST: PASS (all assertions)")
sys.exit(0)
