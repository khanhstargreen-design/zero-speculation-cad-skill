#!/usr/bin/env python3
"""
verify_dwg_dxf_header.py
Zero-Speculation CAD Kit — Stdlib-only integrity check for .dwg and .dxf files.

Catches a surprisingly common AI/automation failure:
  An ASCII DXF file renamed with a .dwg extension (crashes AutoCAD/accoreconsole).

Usage:
  python scripts/verify_dwg_dxf_header.py path/to/file.dwg [path/to/file.dxf ...]
"""

from __future__ import annotations

import hashlib
import sys
from pathlib import Path

DWG_VERSIONS = {
    b"AC1014": "R14",
    b"AC1015": "2000",
    b"AC1018": "2004",
    b"AC1021": "2007",
    b"AC1024": "2010",
    b"AC1027": "2013",
    b"AC1032": "2018+",
}


def sha256_short(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()[:16]


def inspect_cad_file(path: Path) -> tuple[bool, str]:
    if not path.exists():
        return False, f"FAIL  {path}: file does not exist"
    size = path.stat().st_size
    if size == 0:
        return False, f"FAIL  {path}: empty file (0 bytes)"

    with path.open("rb") as f:
        head = f.read(64)

    ext = path.suffix.lower()
    digest = sha256_short(path)
    stripped = head.lstrip()
    looks_like_ascii_dxf = stripped.startswith(b"0\r\nSECTION") or stripped.startswith(b"0\nSECTION")
    dwg_magic = head[:6]

    if ext == ".dwg":
        if dwg_magic in DWG_VERSIONS:
            return True, f"PASS  {path}: binary DWG ({dwg_magic.decode('ascii')} / AutoCAD {DWG_VERSIONS[dwg_magic]}), {size:,} bytes, sha256:{digest}"
        if looks_like_ascii_dxf:
            return False, f"FAIL  {path}: ASCII DXF content disguised with .dwg extension! ({size:,} bytes, sha256:{digest})"
        return False, f"FAIL  {path}: unrecognized DWG header {head[:12]!r} ({size:,} bytes, sha256:{digest})"

    if ext == ".dxf":
        if looks_like_ascii_dxf or b"SECTION" in head:
            return True, f"PASS  {path}: ASCII DXF header detected, {size:,} bytes, sha256:{digest}"
        if dwg_magic in DWG_VERSIONS:
            return False, f"FAIL  {path}: binary DWG content disguised with .dxf extension! ({size:,} bytes, sha256:{digest})"
        return False, f"FAIL  {path}: unrecognized DXF header {head[:12]!r} ({size:,} bytes, sha256:{digest})"

    return False, f"FAIL  {path}: unsupported extension '{ext}' (expected .dwg or .dxf)"


def main(argv: list[str]) -> int:
    if len(argv) < 2:
        print("Usage: python verify_dwg_dxf_header.py <file.dwg|file.dxf> [...]")
        return 2

    all_ok = True
    for raw in argv[1:]:
        ok, msg = inspect_cad_file(Path(raw))
        print(msg)
        if not ok:
            all_ok = False
    return 0 if all_ok else 1


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
