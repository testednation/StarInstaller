#!/usr/bin/env python3
"""
Extract and stage binary payloads from StarInstaller_XP-11_AIO.exe into the
`payloads/` directory layout expected by `installer/StarInstaller.iss`, and
verify SHA-256 checksums against `manifests/payloads.json`.

Requires `innoextract` on PATH (Linux/macOS/Windows).
"""

import argparse
import hashlib
import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
MANIFEST_PATH = REPO_ROOT / "manifests" / "payloads.json"
DEFAULT_OUT = REPO_ROOT / "payloads"


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Stage StarInstaller payloads from an existing AIO executable."
    )
    parser.add_argument(
        "installer_exe",
        type=Path,
        help="Path to StarInstaller_XP-11_AIO.exe (download from GitHub Releases)",
    )
    parser.add_argument(
        "-o",
        "--output",
        type=Path,
        default=DEFAULT_OUT,
        help=f"Output staging directory (default: {DEFAULT_OUT})",
    )
    parser.add_argument(
        "--skip-verify",
        action="store_true",
        help="Skip SHA-256 verification against manifests/payloads.json",
    )
    args = parser.parse_args()

    exe_path = args.installer_exe.resolve()
    if not exe_path.is_file():
        print(f"Error: installer not found: {exe_path}", file=sys.stderr)
        return 1

    if shutil.which("innoextract") is None:
        print(
            "Error: `innoextract` is not on PATH. Install it (e.g. `apt install innoextract`, "
            "`brew install innoextract`, or `winget install DanielScharf.innoextract`).",
            file=sys.stderr,
        )
        return 1

    manifest = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    expected_exe_sha = manifest["source_artifact"]["sha256"]

    if not args.skip_verify:
        actual_exe_sha = sha256_file(exe_path)
        if actual_exe_sha != expected_exe_sha:
            print(
                f"Warning: installer SHA-256 mismatch!\n"
                f"  Expected: {expected_exe_sha}\n"
                f"  Actual:   {actual_exe_sha}",
                file=sys.stderr,
            )
        else:
            print(f"Verified installer SHA-256: {actual_exe_sha}")

    out_dir = args.output.resolve()
    if out_dir.exists():
        shutil.rmtree(out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)

    with tempfile.TemporaryDirectory(prefix="starinstaller_extract_") as tmp:
        tmp_path = Path(tmp)
        print(f"Extracting {exe_path.name} with innoextract...")
        subprocess.run(
            [
                "innoextract",
                "--extract",
                "--collisions=rename",
                "--output-dir",
                str(tmp_path),
                str(exe_path),
            ],
            check=True,
        )

        # Verify extracted files and stage cleanly by architecture / component
        expected_map = {e["path"]: e for e in manifest["files"]}
        mismatches = 0
        staged = 0

        for rel, meta in expected_map.items():
            src = tmp_path / rel
            if not src.is_file():
                print(f"Missing expected payload: {rel}", file=sys.stderr)
                mismatches += 1
                continue
            if not args.skip_verify:
                actual_sha = sha256_file(src)
                if actual_sha != meta["sha256"]:
                    print(f"Checksum mismatch for {rel}", file=sys.stderr)
                    mismatches += 1
                    continue

            # Preserve exact extracted hierarchy under payloads/raw/ for direct mapping
            dst = out_dir / rel
            dst.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(src, dst)
            staged += 1

        # Also split dual-architecture sys/ entries into clean payloads/x86/ and payloads/x64/
        x86_dir = out_dir / "sys_x86"
        x64_dir = out_dir / "sys_x64"
        x86_dir.mkdir(exist_ok=True)
        x64_dir.mkdir(exist_ok=True)

        for entry in manifest["files"]:
            rel = entry["path"]
            arch = entry.get("arch")
            if rel.startswith("syswow64/"):
                base_name = rel.split("/", 1)[1].split("$")[0]
                if "d3d12.dll$" in rel:
                    continue
                shutil.copy2(out_dir / rel, x86_dir / base_name)
            elif rel.startswith("sys/") and arch == "x64":
                base_name = rel.split("/", 1)[1].split("$")[0]
                if "d3d12.dll$" in rel:
                    continue
                shutil.copy2(out_dir / rel, x64_dir / base_name)

        print(f"Staged {staged} files into {out_dir}")
        if mismatches:
            print(f"Completed with {mismatches} warning(s)/mismatch(es).", file=sys.stderr)
            return 2

    print("Done! Payloads are ready for Inno Setup (`iscc installer/StarInstaller.iss`).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
