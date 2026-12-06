"""Verification tests for the Res-Nova Lean-to-Physics Bridge."""

from __future__ import annotations

import sys
import unittest
from pathlib import Path

PKG_DIR = Path(__file__).resolve().parent
if str(PKG_DIR) not in sys.path:
    sys.path.insert(0, str(PKG_DIR))

from res_nova_physics_bridge import run_all_checks


class TestResNovaPhysicsBridge(unittest.TestCase):
    def test_all_symbolic_dimensional_limit_and_oracle_checks_pass(self) -> None:
        report, rc = run_all_checks()
        self.assertEqual(rc, 0)
        self.assertTrue(report["all_passed"])
        self.assertTrue(report["symbolic_potential"]["derivative_residual_zero"])
        self.assertTrue(report["dimensional_analysis"]["dimensionally_consistent"])
        self.assertTrue(report["limits_and_falsifiers"]["mu_dual_properly_killed"])
        self.assertLess(report["lean_differential_oracle"]["chirality_ceiling_err"], 1e-12)
        self.assertLess(report["synthetic_residual_sanity"]["chi2_nu_mu_std"], 1e-12)


if __name__ == "__main__":
    unittest.main()
