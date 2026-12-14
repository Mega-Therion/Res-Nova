#!/usr/bin/env python3
"""The counted-hot-gas account of the early-type slope is closed.

The pre-registered gate asked for a chi-squared drop of at least 4 and p >= 0.01.
The halo improves the Q-only fit by 3.42 and the verdict is FAIL. The slope
itself is not explained by this route.
"""

from __future__ import annotations

import json
from pathlib import Path


def main() -> None:
    rec = json.loads(Path("POM1V2_HOTGAS_SLOPE_2026-12-03.json").read_text())
    drop = rec["b_Q_only"]["chi2"] - rec["c_Q_hot_halo"]["chi2"]
    print(
        f"chi2 Q-only {rec['b_Q_only']['chi2']} -> with halo {rec['c_Q_hot_halo']['chi2']}"
    )
    print(
        f"drop {drop:.2f}  p {rec['c_Q_hot_halo']['p']:.4f}  slope {rec['predicted_d_eta_d_log_gbar']}"
    )
    print(f"verdict {rec['verdict']}")
    if rec["verdict"] != "FAIL" or drop >= 4:
        raise SystemExit("the hot-gas route did not fail its gate")
    print("hotgas_slope_closed CHECK_OK")
    print("NOT claimed: the early-type slope is explained")


if __name__ == "__main__":
    main()
