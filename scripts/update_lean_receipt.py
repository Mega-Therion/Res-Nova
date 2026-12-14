#!/usr/bin/env python3
"""Safely refresh the committed Res-Nova Lean receipt after a verified run.

The script is deliberately dry-run by default. It delegates receipt parsing and
serialization to the repository's canonical ``lean_receipt.py`` implementation,
then verifies that the candidate target inventory is exactly the expected 17-file
expansion from the currently committed receipt. Use ``--apply`` only after the
candidate review is complete.

Example:
  python3 scripts/update_lean_receipt.py \
    --log /path/to/gate.log \
    --fresh-receipt-dir /path/to/fresh/receipt

To install the validated candidate into 05_lean_formalization/:
  ...same command... --apply
"""

from __future__ import annotations

import argparse
import hashlib
import shutil
import sys
import tempfile
from pathlib import Path


EXPECTED_NEW_TARGETS = frozenset({
    "ApproximateTritSieve.lean",
    "BalancedArithmetic.lean",
    "BalancedArithmeticValuation.lean",
    "BenfordDigitHypothesis.lean",
    "CellularAutomatonCarrier.lean",
    "HeldOddsFixedPoint.lean",
    "HeldOddsMu.lean",
    "HeldResolutionOdds.lean",
    "InclusionExclusionInverse.lean",
    "InvertSieveUnique.lean",
    "LegendreRoundTrip.lean",
    "MandelbrotBoundary.lean",
    "ThreeWallCorridor.lean",
    "ThreeWallCorridorBound.lean",
    "ThreeWallCorridorConstructor.lean",
    "TritInclusionExclusion.lean",
    "ZetaRoundTripWall.lean",
})

RECEIPT = "LEAN_RECEIPT.txt"
HASH = "LEAN_RECEIPT.sha256"


def sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def receipt_targets(path: Path) -> set[str]:
    targets = set()
    for line in path.read_text(encoding="utf-8").splitlines():
        if line.startswith("target: "):
            targets.add(line.removeprefix("target: "))
    if not targets:
        raise ValueError(f"no target lines found in {path}")
    return targets


def require_receipt_pair(directory: Path, label: str) -> tuple[Path, Path]:
    receipt, digest = directory / RECEIPT, directory / HASH
    missing = [str(p) for p in (receipt, digest) if not p.is_file()]
    if missing:
        raise ValueError(f"{label} receipt pair is incomplete: {', '.join(missing)}")
    recorded = digest.read_text(encoding="utf-8").split()[0]
    actual = sha256(receipt)
    if recorded.lower() != actual:
        raise ValueError(
            f"{label} digest mismatch: {digest} records {recorded}, actual is {actual}"
        )
    return receipt, digest


def import_canonical(repo: Path):
    scripts = repo / "scripts"
    sys.path.insert(0, str(scripts))
    try:
        import lean_receipt  # type: ignore
    except ImportError as exc:
        raise ValueError(f"cannot import canonical parser from {scripts}: {exc}") from exc
    return lean_receipt


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repo", type=Path, default=Path(__file__).resolve().parents[1],
                        help="Res-Nova checkout (default: this script's repository)")
    parser.add_argument("--log", type=Path, required=True,
                        help="single fresh-clone verify_all_proofs.sh gate log")
    parser.add_argument("--fresh-receipt-dir", type=Path,
                        help="optional directory containing the independently captured fresh receipt")
    parser.add_argument("--known-dir", type=Path,
                        help="current committed receipt directory (default: <repo>/05_lean_formalization)")
    parser.add_argument("--candidate-dir", type=Path,
                        help="where to write the candidate pair (default: a temporary directory)")
    parser.add_argument("--apply", action="store_true",
                        help="after all checks pass, replace the committed receipt pair")
    args = parser.parse_args()

    repo = args.repo.resolve()
    lean_dir = repo / "05_lean_formalization"
    known_dir = (args.known_dir or lean_dir).resolve()
    log = args.log.resolve()
    if not log.is_file():
        parser.error(f"gate log does not exist: {log}")

    canonical = import_canonical(repo)
    try:
        known_receipt, _ = require_receipt_pair(known_dir, "committed")
        old_targets = receipt_targets(known_receipt)

        with tempfile.TemporaryDirectory(prefix="res-nova-receipt-") as temp:
            temp_dir = Path(temp)
            candidate_dir = (args.candidate_dir or temp_dir / "candidate").resolve()
            candidate_dir.mkdir(parents=True, exist_ok=True)

            log_text = log.read_text(encoding="utf-8", errors="replace")
            candidate_text = canonical.build_receipt(log_text, lean_dir)
            candidate_bytes = candidate_text.encode("utf-8")
            candidate_receipt = candidate_dir / RECEIPT
            candidate_hash = candidate_dir / HASH
            digest = canonical.write_receipt(candidate_bytes, candidate_dir)

            new_targets = receipt_targets(candidate_receipt)
            added = new_targets - old_targets
            removed = old_targets - new_targets
            if added != EXPECTED_NEW_TARGETS or removed:
                raise ValueError(
                    "target inventory mismatch: "
                    f"added={sorted(added)}, removed={sorted(removed)}, "
                    f"expected-added={sorted(EXPECTED_NEW_TARGETS)}"
                )
            if len(new_targets) != len(old_targets) + len(EXPECTED_NEW_TARGETS):
                raise ValueError("target count does not equal committed count plus 17")

            if args.fresh_receipt_dir:
                fresh_receipt, _ = require_receipt_pair(args.fresh_receipt_dir.resolve(), "fresh")
                if fresh_receipt.read_bytes() != candidate_bytes:
                    raise ValueError(
                        "candidate receipt bytes differ from the independently captured fresh receipt"
                    )

            print(f"candidate receipt: {candidate_receipt}")
            print(f"candidate sha256:   {digest}")
            print(f"committed sha256:   {sha256(known_receipt)}")
            print(f"targets:            {len(old_targets)} -> {len(new_targets)} (+{len(added)})")
            print("verified additions:")
            for target in sorted(added):
                print(f"  + {target}")

            if args.apply:
                if args.candidate_dir is None:
                    # The candidate exists in a temporary directory only until this block.
                    pass
                shutil.copy2(candidate_receipt, known_dir / RECEIPT)
                shutil.copy2(candidate_hash, known_dir / HASH)
                print(f"APPLIED: {known_dir / RECEIPT}")
                print(f"APPLIED: {known_dir / HASH}")
            else:
                print("DRY RUN: committed receipt untouched; rerun with --apply to install this pair")
    except (OSError, UnicodeError, ValueError, canonical.ReceiptError) as exc:
        print(f"receipt update: REFUSED -- {exc}", file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
