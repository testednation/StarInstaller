#!/usr/bin/env python3
"""
Automated payload integrity, architecture, duplicate, and CPU ISA audit for
StarInstaller staged payloads (`payloads/`).

Fails with non-zero exit code if critical defects are found:
  - PE architecture mismatch (e.g., x64 DLL in x86/sys_x86, or x86 DLL in x64/sys_x64)
  - Accidental duplicate binaries across unrelated drop-in folders (e.g. xlive.dll == dinput8.dll)
  - Required v2026.4 binaries missing
"""

import argparse
import hashlib
import json
import os
import struct
import sys
from collections import defaultdict
from pathlib import Path


def sha256_file(p: Path) -> str:
    h = hashlib.sha256()
    with p.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def pe_meta(p: Path):
    try:
        data = p.read_bytes()
        if len(data) < 64 or data[:2] != b"MZ":
            return None
        pe_off = struct.unpack_from("<I", data, 0x3C)[0]
        if pe_off + 24 > len(data):
            return {"arch": "16bit"}
        if data[pe_off:pe_off + 2] == b"NE":
            return {"arch": "16bit-NE"}
        if data[pe_off:pe_off + 4] != b"PE\x00\x00":
            return {"arch": "16bit"}
        mach = struct.unpack_from("<H", data, pe_off + 4)[0]
        opt_off = pe_off + 24
        magic = struct.unpack_from("<H", data, opt_off)[0]
        sub_maj, sub_min = struct.unpack_from("<HH", data, opt_off + 48)
        arch = {0x14C: "x86", 0x8664: "x64", 0xAA64: "arm64"}.get(mach, hex(mach))
        # Check if Pure IL (.NET AnyCPU assemblies always have mach=0x14c)
        dd_off = opt_off + (112 if magic == 0x20B else 96)
        com_rva = struct.unpack_from("<I", data, dd_off + 14 * 8)[0] if dd_off + 15 * 8 <= len(data) else 0
        return {
            "arch": arch,
            "subsystem": f"{sub_maj}.{sub_min}",
            "is_clr": com_rva != 0,
        }
    except Exception:
        return None


def main() -> int:
    parser = argparse.ArgumentParser(description="Audit staged StarInstaller payloads.")
    parser.add_argument("payload_dir", type=Path, help="Path to staged payloads/ directory")
    parser.add_argument("--report-json", type=Path, default=None, help="Optional JSON audit report output")
    args = parser.parse_args()

    root = args.payload_dir.resolve()
    if not root.is_dir():
        print(f"Error: directory not found: {root}", file=sys.stderr)
        return 1

    errors = []
    warnings = []
    by_sha = defaultdict(list)
    file_count = 0

    for p in sorted(root.rglob("*")):
        if not p.is_file():
            continue
        file_count += 1
        rel = p.relative_to(root).as_posix()
        rel_low = rel.lower()
        sz = p.stat().st_size
        h = sha256_file(p)
        by_sha[h].append((rel, sz))

        meta = pe_meta(p)
        if not meta:
            continue
        arch = meta["arch"]

        # Architecture folder checks
        if rel_low.startswith("sys_x86/") and arch not in ("x86", "16bit", "16bit-NE"):
            errors.append(f"ARCH_MISMATCH: {rel} is {arch}, expected x86/16bit")
        elif rel_low.startswith("sys_x64/") and arch != "x64":
            errors.append(f"ARCH_MISMATCH: {rel} is {arch}, expected x64")
        elif "/x64/" in rel_low and arch != "x64" and not meta.get("is_clr"):
            errors.append(f"ARCH_MISMATCH: {rel} is {arch}, expected x64")
        elif ("/x86/" in rel_low or "/x32/" in rel_low or "/win32/" in rel_low) and arch not in ("x86", "16bit", "16bit-NE"):
            errors.append(f"ARCH_MISMATCH: {rel} is {arch}, expected x86")

    # Check accidental duplicate binaries across different filenames in XPGameFixes/
    for h, items in by_sha.items():
        if items[0][1] < 16384:
            continue
        xpgf = [rel for rel, _ in items if rel.startswith("app/XPGameFixes/")]
        if len(xpgf) > 1:
            names = {Path(r).name.lower() for r in xpgf}
            if len(names) > 1:
                errors.append(f"DUPLICATE_MISPACKAGED_DLL: sha={h[:12]} shared by {xpgf}")

    # Verify critical v2026.4 files exist
    required = [
        "app/StarPatcher/StarPatcher.exe",
        "app/StarPatcher/StarPatcher32.exe",
        "app/FastRedirect/fastredirect.exe",
        "app/FastRedirect/fastredirect32.exe",
        "app/FastRedirect/fr_runtime64.dll",
        "app/FastRedirect/fr_runtime32.dll",
        "app/XPGameFixes/DXVK/x32/d3d9.dll",
        "app/XPGameFixes/DXVK/x64/d3d9.dll",
        "app/XPGameFixes/DDrawCompat/ddraw.dll",
        "app/XPGameFixes/DirectInput_to_XInput/Win32/dinput8.dll",
        "app/XPGameFixes/DirectInput_to_XInput/x64/dinput8.dll",
        "app/XPGameFixes/GFWL_xliveless/xlive.dll",
        "app/XPGameFixes/ASI_Loader/x86/dinput8.dll",
        "app/XPGameFixes/SafeDisc/SafeDiscRun.cmd",
        "app/LAVFilters/x86/LAVFilters.Dependencies.manifest",
        "app/LAVFilters/x64/LAVFilters.Dependencies.manifest",
    ]
    for req in required:
        if not (root / req).is_file():
            errors.append(f"MISSING_REQUIRED: {req}")

    # Verify xlive.dll is NOT Ultimate-ASI-Loader
    xlive = root / "app/XPGameFixes/GFWL_xliveless/xlive.dll"
    if xlive.is_file():
        raw = xlive.read_bytes()
        if b"Ultimate-ASI-Loader" in raw:
            errors.append("MISPACKAGED_XLIVE: GFWL_xliveless/xlive.dll is still Ultimate-ASI-Loader!")

    print(f"Audited {file_count} staged files in {root}")
    for w in warnings:
        print(f"  [WARN]  {w}")
    for e in errors:
        print(f"  [ERROR] {e}", file=sys.stderr)

    if args.report_json:
        args.report_json.write_text(
            json.dumps({"file_count": file_count, "warnings": warnings, "errors": errors}, indent=2) + "\n",
            encoding="utf-8",
        )

    if errors:
        print(f"Audit FAILED with {len(errors)} error(s).", file=sys.stderr)
        return 1
    print("Audit PASSED with 0 errors!")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
