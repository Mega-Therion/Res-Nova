#!/usr/bin/env python3
"""Zero-dependency verifier for staged BLK-4382 G2 hero SVGs.

Checks well-formed XML, viewBox and explicit dimensions, distinct light/dark
grounds, byte budget, SEAL_APPROVED=false, geometric fallback seal size,
small name treatment, and absence of script, event handlers, foreignObject,
external fetches, Hebrew/Chi-Rho glyphs, and SELIN/Base44 strings.
Also checks the manifest checksums and that the root README was not rewritten
to embed these staged assets.
"""
from __future__ import annotations

import hashlib
import json
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ASSETS = Path(__file__).resolve().parent
MANIFEST = ASSETS / "hero-manifest.json"
SVG_NS = "http://www.w3.org/2000/svg"

fails: list[str] = []
passes = 0


def ok(name: str) -> None:
    global passes
    passes += 1
    print(f"PASS {name}")


def bad(name: str, detail: str) -> None:
    fails.append(name)
    print(f"FAIL {name}: {detail}")


def lum(h: str) -> float:
    h = h.lstrip("#")
    c = [int(h[i : i + 2], 16) / 255 for i in (0, 2, 4)]
    c = [x / 12.92 if x <= 0.03928 else ((x + 0.055) / 1.055) ** 2.4 for x in c]
    return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]


def contrast(a: str, b: str) -> float:
    l1, l2 = sorted((lum(a), lum(b)), reverse=True)
    return (l1 + 0.05) / (l2 + 0.05)


def sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main() -> int:
    if not MANIFEST.is_file():
        bad("manifest-present", str(MANIFEST))
        print(f"{passes} passed, {len(fails)} failed")
        return 1
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    if manifest.get("SEAL_APPROVED") is False:
        ok("manifest-seal-approved-false")
    else:
        bad("manifest-seal-approved-false", repr(manifest.get("SEAL_APPROVED")))
    if manifest.get("fallbackMode") == "geometric":
        ok("manifest-fallback-geometric")
    else:
        bad("manifest-fallback-geometric", repr(manifest.get("fallbackMode")))
    if manifest.get("stagedOnly") is True:
        ok("manifest-staged-only")
    else:
        bad("manifest-staged-only", repr(manifest.get("stagedOnly")))
    if manifest.get("readmeWired") is False:
        ok("manifest-readme-not-wired")
    else:
        bad("manifest-readme-not-wired", repr(manifest.get("readmeWired")))

    grounds = {}
    for mode in ("dark", "light"):
        path = ASSETS / f"hero-{mode}.svg"
        label = f"{mode}"
        if not path.is_file():
            bad(f"{label}-present", "missing")
            continue
        raw = path.read_bytes()
        text = raw.decode("utf-8")
        if len(raw) <= 12 * 1024:
            ok(f"{label}-byte-budget {len(raw)}<=12288")
        else:
            bad(f"{label}-byte-budget", str(len(raw)))
        try:
            root = ET.fromstring(raw)
            ok(f"{label}-xml-well-formed")
        except ET.ParseError as exc:
            bad(f"{label}-xml-well-formed", str(exc))
            continue
        if root.tag != f"{{{SVG_NS}}}svg":
            bad(f"{label}-svg-root", root.tag)
        else:
            ok(f"{label}-svg-root")
        vb = root.attrib.get("viewBox", "")
        if vb == "0 0 1280 480":
            ok(f"{label}-viewbox")
        else:
            bad(f"{label}-viewbox", vb)
        if root.attrib.get("width") == "1280" and root.attrib.get("height") == "480":
            ok(f"{label}-explicit-dimensions")
        else:
            bad(f"{label}-explicit-dimensions", f"{root.attrib.get('width')}x{root.attrib.get('height')}")
        if root.attrib.get("data-seal-approved") == "false" and root.attrib.get("data-mode") == mode:
            ok(f"{label}-root-seal-false")
        else:
            bad(f"{label}-root-seal-false", str(root.attrib))
        if root.attrib.get("data-hero") == manifest.get("heroId", "").lower().replace("hero-", "hero-"):
            ok(f"{label}-hero-id")
        else:
            # compare normalized
            expected = manifest.get("heroId", "").lower()
            if root.attrib.get("data-hero") == expected:
                ok(f"{label}-hero-id")
            else:
                bad(f"{label}-hero-id", f"{root.attrib.get('data-hero')} != {expected}")

        ground = None
        for el in root.iter():
            if el.attrib.get("id") == "ground":
                ground = el.attrib.get("fill")
        grounds[mode] = ground
        if ground and re.fullmatch(r"#[0-9A-Fa-f]{6}", ground):
            ok(f"{label}-ground {ground}")
        else:
            bad(f"{label}-ground", repr(ground))

        forbidden = [
            (r"<script\b", "script"),
            (r"<foreignObject\b", "foreignObject"),
            (r"\son[a-z]+\s*=", "event-handler"),
            (r"(?:xlink:)?href\s*=", "href"),
            (r"https?://(?!www\.w3\.org/2000/svg)", "external-url"),
            (r"@import|@font-face", "external-css"),
            (r"<image\b", "image"),
            (r"[\u0590-\u05FF]", "hebrew"),
            (r"[\u2627]", "chi-rho"),
            (r"SELIN|Base44|base44", "selin-or-base44"),
            (r"<!--", "comment"),
        ]
        hit = False
        for pat, why in forbidden:
            if re.search(pat, text, flags=re.IGNORECASE if why == "selin-or-base44" else 0):
                bad(f"{label}-forbidden-{why}", "matched")
                hit = True
        if not hit:
            ok(f"{label}-no-script-fetch-glyph-or-selin")

        texts = [ (el.text or "").strip() for el in root.iter() if el.tag == f"{{{SVG_NS}}}text" ]
        expected_name = manifest.get("visibleName")
        if texts == [expected_name]:
            ok(f"{label}-visible-name {expected_name}")
        else:
            bad(f"{label}-visible-name", repr(texts))
        text_el = next((el for el in root.iter() if el.tag == f"{{{SVG_NS}}}text"), None)
        if text_el is not None and text_el.attrib.get("font-size") == "12":
            ok(f"{label}-name-12px")
        else:
            bad(f"{label}-name-12px", "missing 12px name")
        fill = text_el.attrib.get("fill") if text_el is not None else None
        if fill and ground:
            ratio = contrast(fill, ground)
            if ratio >= 4.5:
                ok(f"{label}-name-contrast {ratio:.2f}:1")
            else:
                bad(f"{label}-name-contrast", f"{ratio:.2f}:1")

        seal = next((el for el in root.iter() if el.attrib.get("id") == "fallback-seal"), None)
        if seal is not None and seal.attrib.get("data-seal-approved") == "false" and seal.attrib.get("data-seal-status") == "placeholder":
            ok(f"{label}-fallback-seal-placeholder")
        else:
            bad(f"{label}-fallback-seal-placeholder", "missing")
        poly = None
        if seal is not None:
            poly = next((el for el in seal if el.tag == f"{{{SVG_NS}}}polygon"), None)
        if poly is not None:
            nums = [float(n) for n in re.findall(r"-?\d+(?:\.\d+)?", poly.attrib.get("points", ""))]
            ys = nums[1::2]
            height = max(ys) - min(ys) if ys else 0
            if 16 <= height <= 22 and height <= 0.05 * 480:
                ok(f"{label}-seal-size {height:.1f}px")
            else:
                bad(f"{label}-seal-size", f"{height}")
        else:
            bad(f"{label}-seal-polygon", "missing")

        recorded = (manifest.get("sha256") or {}).get(path.name)
        actual = sha256(path)
        if recorded == actual:
            ok(f"{label}-sha256 {actual}")
        else:
            bad(f"{label}-sha256", f"manifest {recorded} actual {actual}")

    if grounds.get("dark") and grounds.get("light") and grounds["dark"].lower() != grounds["light"].lower():
        ok(f"light-dark-distinct {grounds['light']} vs {grounds['dark']}")
    else:
        bad("light-dark-distinct", repr(grounds))

    readme = ROOT / "README.md"
    if readme.is_file():
        rt = readme.read_text(encoding="utf-8")
        if "docs/assets/hero-light.svg" not in rt and "docs/assets/hero-dark.svg" not in rt:
            ok("root-readme-not-wired")
        else:
            bad("root-readme-not-wired", "staged hero referenced from root README")
    else:
        bad("root-readme-present", "missing README.md")

    note = ASSETS / "README.md"
    if note.is_file() and "<picture>" in note.read_text(encoding="utf-8") and "SEAL_APPROVED=false" in note.read_text(encoding="utf-8"):
        ok("staged-note-picture-and-seal")
    else:
        bad("staged-note-picture-and-seal", "docs/assets/README.md missing picture or seal note")

    print(f"{passes} passed, {len(fails)} failed")
    return 1 if fails else 0


if __name__ == "__main__":
    sys.exit(main())
