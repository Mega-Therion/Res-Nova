#!/usr/bin/env python3
"""Check the prediction lock digest.

The hashed payload is the object with the sha256 field removed. The
mirrored Zenodo PDF is the dated forecast paper, not an Euclid DR1
catalog, and the ots client is not installed, so the lock must stay
NOT_LOCKED and must not claim BITCOIN-CONFIRMED.
"""

from __future__ import annotations

import hashlib
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LOCK = ROOT / "predictions" / "LOCKED_PREDICTIONS.json"


def canonical(payload: dict) -> bytes:
    return json.dumps(
        payload, sort_keys=True, separators=(",", ":"), ensure_ascii=False
    ).encode()


def main() -> int:
    if not LOCK.exists():
        print(
            "verify_predictions_lock: missing predictions/LOCKED_PREDICTIONS.json",
            file=sys.stderr,
        )
        return 1
    document = json.loads(LOCK.read_text())
    stated = document.get("sha256")
    payload = {key: value for key, value in document.items() if key != "sha256"}
    digest = hashlib.sha256(canonical(payload)).hexdigest()
    if stated != digest:
        print(f"digest mismatch: file has {stated}, computed {digest}", file=sys.stderr)
        return 1
    if document.get("ots_status") == "BITCOIN-CONFIRMED":
        print(
            "BITCOIN-CONFIRMED is not allowed without an ots verify receipt",
            file=sys.stderr,
        )
        return 1
    if document.get("status") == "LOCKED" and document.get("forecast") is None:
        print("a LOCKED forecast must carry the forecast text", file=sys.stderr)
        return 1
    print(f"sha256: {digest}")
    print(f"status: {document.get('status')}")
    print(f"ots_status: {document.get('ots_status')}")
    print("verify_predictions_lock: ok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
