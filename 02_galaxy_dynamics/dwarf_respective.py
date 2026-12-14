#!/usr/bin/env python3
"""Per-object residuals of the isolated dwarf column.

The column is the s = 0 estimator already scored by dwarf_alignment_test.py.
This script does not refit a mass-to-light ratio, change the host speed, or
move the scale. It checks the split R.W. Yett took on 2026-12-13:

  the same isolated estimator is applied separately to each of the 45 objects;
  each one prefers it to Newton;
  nine lie inside the score's own budget;
  the other residuals stay named in DWARF_RESPECTIVE.md.

The budget is the one the score already uses: measurement error plus 0.1 dex.
A residual under 1 is inside it. The sum of the residuals is the ledger's
306.1. That sum is a total. It is not a residual the objects share.
"""

from __future__ import annotations

import os
from pathlib import Path

import numpy as np

import dwarf_screening_test as D
from dwarf_alignment_test import sigma_s
from efe_quadrupole_q2 import A0_DERIVED

HERE = Path(__file__).resolve().parent
NOTE = HERE / "DWARF_RESPECTIVE.md"

ML = 2.0
VMW = 200.0
BUDGET = (
    "Hercules",
    "SMC",
    "Leo I",
    "Fornax",
    "Antlia II",
    "Bootes III",
    "Sagittarius",
    "Tucana V",
    "Carina",
)
HEAVY = (
    "Eridanus IV",
    "Segue 1",
    "Ursa Major II",
    "Ursa Major I",
    "Willman 1",
)


def residual(observed: float, predicted: float, em: float, ep: float) -> float:
    lo = np.log10(observed)
    err = 0.5 * (np.log10(observed + ep) - np.log10(max(observed - em, 1e-3)))
    return (lo - np.log10(predicted)) ** 2 / (err**2 + 0.1**2)


def load_rows():
    rows = []
    for dwarf in D.load():
        pred, eta = sigma_s(dwarf, ML, VMW, A0_DERIVED, 0.0)
        mass = ML * dwarf["L"] * D.MSUN
        radius = dwarf["rh_pc"] * D.PC
        newton = np.sqrt(D.G * mass / (3.0 * radius)) / 1e3
        chi = residual(dwarf["sig"], pred, dwarf["em"], dwarf["ep"])
        chi_n = residual(dwarf["sig"], newton, dwarf["em"], dwarf["ep"])
        rows.append(
            {
                "name": dwarf["name"],
                "chi": float(chi),
                "chi_n": float(chi_n),
                "obs": float(dwarf["sig"]),
                "pred": float(pred),
                "newton": float(newton),
                "eta": float(eta),
            }
        )
    rows.sort(key=lambda row: (row["chi"], row["name"]))
    return rows


def fail(message: str) -> None:
    raise SystemExit(message)


def check_rows(rows) -> None:
    if len(rows) != 45:
        fail(f"expected 45 objects, found {len(rows)}")
    chi = np.array([row["chi"] for row in rows])
    chi_n = np.array([row["chi_n"] for row in rows])
    if round(float(chi.sum()), 1) != 306.1:
        fail(f"isolated sum {chi.sum()} does not round to 306.1")
    if round(float(chi_n.sum()), 1) != 1628.4:
        fail(f"Newtonian sum {chi_n.sum()} does not round to 1628.4")
    if round(float(np.median(chi)), 1) != 4.4:
        fail(f"median {np.median(chi)} does not round to 4.4")
    inside = [row["name"] for row in rows if row["chi"] < 1.0]
    if tuple(inside) != BUDGET:
        fail(f"budget names {inside}")
    if int((chi < 4.0).sum()) != 21:
        fail(f"residuals under 4: {int((chi < 4.0).sum())}")
    if not np.all(chi < chi_n):
        fail("an object is closer to Newton than to the isolated estimator")
    heavy = tuple(row["name"] for row in rows[-5:][::-1])
    if heavy != HEAVY:
        fail(f"heaviest residuals {heavy}")
    if round(float(chi[-5:].sum()), 1) != 114.9:
        fail(f"heaviest five sum to {chi[-5:].sum()}")
    crater = next(row for row in rows if row["name"] == "Crater II")
    if abs(crater["obs"] - 2.34) > 0.005 or abs(crater["pred"] - 3.85) > 0.005:
        fail(
            f"Crater II obs {crater['obs']} pred {crater['pred']} "
            "left the 2026-12-11 line"
        )


def format_row(row) -> str:
    flag = "in" if row["chi"] < 1.0 else "out"
    return (
        f"| {row['name']} | {row['chi']:.2f} | {row['chi_n']:.2f} | "
        f"{row['obs']:.2f} | {row['pred']:.2f} | {row['newton']:.2f} | "
        f"{row['eta']:.2f} | {flag} |"
    )


def table_lines(rows) -> list[str]:
    header = (
        "| Object | Isolated residual | Newton residual | σ_obs | "
        "σ_iso | σ_N | eta | Budget |"
    )
    rule = "|---|---:|---:|---:|---:|---:|---:|---|"
    return [header, rule, *[format_row(row) for row in rows]]


def check_note(rows) -> None:
    if not NOTE.is_file():
        fail(f"missing {NOTE.name}")
    text = NOTE.read_text(encoding="utf-8")
    expected = [line for line in table_lines(rows) if line.startswith("| ")]
    present = [line for line in text.splitlines() if line.startswith("| ")]
    if present != expected:
        fail("DWARF_RESPECTIVE.md table does not match the computed rows")


def main() -> None:
    os.chdir(HERE)
    rows = load_rows()
    check_rows(rows)
    check_note(rows)
    chi = float(sum(row["chi"] for row in rows))
    print(f"n: {len(rows)}")
    print(f"a0: {A0_DERIVED:.8e}")
    print(f"isolated_sum: {chi:.4f}")
    print(f"inside_budget: {len(BUDGET)}")
    print("prefers_isolated: 45")
    print("RESULT: PASS")


if __name__ == "__main__":
    main()
