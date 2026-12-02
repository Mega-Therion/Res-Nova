#!/usr/bin/env python3
"""Canon gate: CANON.md must agree with the data files, the baseline paper,
RULINGS.md, and the always-on agent rules file.

Why this exists (2026-12-02): the theory kept flip-flopping because agents
re-derived it from whatever older file they found. An always-on rules file
was still teaching every agent session the withdrawn Cassini gate. This
check fixes the reference points:

  * every number in the ```canon-numbers``` block of CANON.md is recomputed
    from its source file;
  * the baseline paper must state the same headline numbers;
  * RULINGS.md must carry its rulings R1..R7;
  * the always-on agent rules file must point agents at CANON.md and RULINGS.md.

    python3 scripts/check_canon.py            # check, exit 1 on any mismatch
    python3 scripts/check_canon.py --self-test
"""
from __future__ import annotations

import argparse
import json
import math
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CANON = ROOT / "CANON.md"
RULINGS = ROOT / "RULINGS.md"
PAPER = ROOT / "manuscripts" / "2026-12-02-itt-evidence" / "itt_evidence_manuscript.tex"
AGENT_RULES = ROOT / ".agents" / "rules" / "res_nova_epistemic_bounds.md"
GD = ROOT / "02_galaxy_dynamics"


def card_numbers(text: str) -> dict[str, str]:
    m = re.search(r"```canon-numbers\n(.*?)```", text, re.S)
    if not m:
        raise ValueError("CANON.md has no ```canon-numbers``` block")
    out = {}
    for line in m.group(1).splitlines():
        line = line.split("#", 1)[0].strip()
        if not line:
            continue
        k, v = (s.strip() for s in line.split("=", 1))
        float(v)  # must parse
        out[k] = v  # keep the printed string: its digits set the tolerance
    return out


def source_numbers() -> dict[str, float]:
    a0 = json.loads((GD / "A0_DISTANCE_CORRECTED_2026-09-16.json").read_text())
    t1 = a0["treatments"]["T1_baseline_175"]
    led = json.loads((GD / "PARAMETER_LEDGER.json").read_text())
    nfw = json.loads((GD / "NFW_CONSTRAINED.json").read_text())
    return {
        "a0_si": t1["a0_best"],
        "h0_from_a0": t1["H0_from_a0_best"],
        "tier0_god_median": led["tier0_GOD"]["median_reduced_chi2"],
        "tier1_god_median": led["tier1_GOD"]["median_reduced_chi2"],
        "tier1_mond_median": led["tier1_MOND"]["median_reduced_chi2"],
        "nfw_cosmo_median": nfw["NFW_cosmological_c_prior"]["median_reduced_chi2"],
        "lambda_s_bound": (27 + 12 * math.sqrt(6)) / 5,
    }


def agrees(printed: str, src: float) -> bool:
    """The card prints the source value rounded to the digits it shows."""
    s = printed.lower()
    card = float(s)
    if "e" in s:
        mant, exp = s.split("e")
        digits = len(mant.split(".")[1]) if "." in mant else 0
        return abs(card - src) <= 0.5 * 10 ** (int(exp) - digits) * 1.000001
    digits = len(s.split(".")[1]) if "." in s else 0
    return round(src, digits) == card


# Headline strings the paper must carry (LaTeX source).
PAPER_MUST = ["1.161", "75.1", "3.36", "11.08", "5.62", "(27 + 12\\sqrt6)/5"]
RULINGS_MUST = [f"## R{i}." for i in range(1, 10)]
AGENT_MUST = ["CANON.md", "RULINGS.md", "not a gate"]
CANON_MUST = ["not a gate", "two", "RULINGS.md"]


def check(canon_text: str, paper_text: str, rulings_text: str, agent_text: str,
          src: dict[str, float]) -> list[str]:
    errs = []
    try:
        card = card_numbers(canon_text)
    except ValueError as e:
        return [str(e)]
    for k, v in src.items():
        if k not in card:
            errs.append(f"CANON.md: missing canon number {k!r}")
        elif not agrees(card[k], v):
            errs.append(f"CANON.md: {k} = {card[k]} but the source gives {v}")
    for s in PAPER_MUST:
        if s not in paper_text:
            errs.append(f"paper: missing headline {s!r}")
    for s in RULINGS_MUST:
        if s not in rulings_text:
            errs.append(f"RULINGS.md: missing {s!r}")
    for s in AGENT_MUST:
        if s not in agent_text:
            errs.append(f"{AGENT_RULES.relative_to(ROOT)}: missing {s!r}")
    for s in CANON_MUST:
        if s not in canon_text:
            errs.append(f"CANON.md: missing {s!r}")
    return errs


def self_test() -> int:
    canon, paper = CANON.read_text(), PAPER.read_text()
    rulings, agent = RULINGS.read_text(), AGENT_RULES.read_text()
    src = source_numbers()
    if check(canon, paper, rulings, agent, src):
        print("canon self-test: the real files fail; run the plain check first")
        return 1
    sabotages = {
        "card number": (canon.replace("tier1_god_median = 3.36", "tier1_god_median = 3.39"), paper, rulings, agent),
        "card a0": (canon.replace("a0_si = 1.1607e-10", "a0_si = 1.2000e-10"), paper, rulings, agent),
        "paper headline": (canon, paper.replace("75.1", "73.0"), rulings, agent),
        "ruling dropped": (canon, paper, rulings.replace("## R1.", "## Rx."), agent),
        "agent pointer": (canon, paper, rulings, agent.replace("CANON.md", "CURRENT_STATE.md")),
    }
    caught = 0
    for name, args in sabotages.items():
        if check(*args, src):
            caught += 1
        else:
            print(f"canon self-test: sabotage NOT caught: {name}")
    print(f"canon self-test: {'PASS' if caught == len(sabotages) else 'FAIL'} "
          f"({caught}/{len(sabotages)} sabotages caught)")
    return 0 if caught == len(sabotages) else 1


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args()
    if a.self_test:
        return self_test()
    errs = check(CANON.read_text(), PAPER.read_text(), RULINGS.read_text(),
                 AGENT_RULES.read_text(), source_numbers())
    print(f"canon card: {len(errs)} problem(s)")
    for e in errs:
        print("  " + e)
    return 1 if errs else 0


if __name__ == "__main__":
    sys.exit(main())
