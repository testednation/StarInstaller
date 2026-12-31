#!/usr/bin/env python3
"""
Extract and stage binary payloads from a baseline StarInstaller AIO executable
into the `payloads/` directory layout expected by `installer/StarInstaller.iss`.

Works across both Linux/macOS and Windows (`innoextract` on PATH), handling
component-name collision folders (e.g. `#directx\\dx9`) and dual-architecture
`sys_x86/` + `sys_x64/` splitting cleanly.
"""

import argparse
import hashlib
import json
import os
import shutil
import struct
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


def pe_arch(path: Path):
    try:
        with path.open("rb") as f:
            data = f.read(4096)
        if len(data) < 64 or data[:2] != b"MZ":
            return None
        pe_off = struct.unpack_from("<I", data, 0x3C)[0]
        if pe_off + 6 > len(data) or data[pe_off:pe_off + 4] != b"PE\x00\x00":
            return "16bit"
        mach = struct.unpack_from("<H", data, pe_off + 4)[0]
        return {0x14C: "x86", 0x8664: "x64", 0xAA64: "arm64"}.get(mach, hex(mach))
    except Exception:
        return None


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
        print("Error: `innoextract` is not on PATH.", file=sys.stderr)
        return 1

    if not args.skip_verify and MANIFEST_PATH.is_file():
        manifest = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
        expected_exe_sha = manifest["source_artifact"]["sha256"]
        actual_exe_sha = sha256_file(exe_path)
        if actual_exe_sha != expected_exe_sha:
            print(
                f"Warning: installer SHA-256 differs from manifest baseline:\n"
                f"  Manifest: {expected_exe_sha}\n"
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

        # Pre-create any Windows-backslash component-collision parent dirs (e.g. d3dxof.dll#directx\dx9)
        list_res = subprocess.run(
            ["innoextract", "--list", "--collisions=rename", "--quiet", str(exe_path)],
            capture_output=True,
            text=True,
        )
        for line in list_res.stdout.splitlines():
            if "#" in line and '"' in line:
                for token in line.split('"'):
                    if "#" in token and ("\\" in token or "/" in token):
                        norm = token.replace("\\", "/")
                        parent = (tmp_path / norm).parent
                        parent.mkdir(parents=True, exist_ok=True)

        print(f"Extracting {exe_path.name} with innoextract...")
        subprocess.run(
            [
                "innoextract",
                "--extract",
                "--collisions=rename",
                "--quiet",
                "--output-dir",
                str(tmp_path),
                str(exe_path),
            ],
            check=True,
        )

        # Copy all extracted files cleanly into out_dir
        staged = 0
        x86_dir = out_dir / "sys_x86"
        x64_dir = out_dir / "sys_x64"
        x86_dir.mkdir(exist_ok=True)
        x64_dir.mkdir(exist_ok=True)

        ruffle_x86 = None
        ruffle_x64 = None

        for src in sorted(tmp_path.rglob("*")):
            if not src.is_file():
                continue
            rel = src.relative_to(tmp_path).as_posix()

            # Skip Windows collision-split artifacts like syswow64/d3dxof.dll#directx/dx9
            if "#" in rel:
                continue

            # Normalize dontcopy 7z.dll / 7z.exe into tmp/7z/
            if rel in ("tmp/7z.dll", "tmp/7z.exe"):
                dst = out_dir / "tmp" / "7z" / src.name
            else:
                dst = out_dir / rel
            dst.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(src, dst)
            staged += 1

            # Track Ruffle x86 vs x64 regardless of collision suffix order
            if rel.lower().startswith("app/ruffle/ruffle.exe"):
                a = pe_arch(src)
                if a == "x86":
                    ruffle_x86 = src
                elif a == "x64":
                    ruffle_x64 = src

            # Split dual-architecture system DLLs into sys_x86/ and sys_x64/
            if rel.startswith("syswow64/"):
                base_name = rel.split("/", 1)[1].split("$")[0]
                if "d3d12.dll$" in rel.lower() or base_name.lower() in ("d3d12.dll", "dxgi.dll"):
                    continue
                shutil.copy2(src, x86_dir / base_name)
            elif rel.startswith("sys/"):
                base_name = rel.split("/", 1)[1].split("$")[0]
                if "d3d12.dll$" in rel.lower() or base_name.lower() in ("d3d12.dll", "dxgi.dll"):
                    continue
                a = pe_arch(src)
                if a == "x64":
                    shutil.copy2(src, x64_dir / base_name)
                elif a in ("x86", "16bit") and not (x86_dir / base_name).exists():
                    shutil.copy2(src, x86_dir / base_name)

        # Ensure app/Ruffle/ruffle.exe$0 is x86 and app/Ruffle/ruffle.exe is x64
        if ruffle_x86 is not None:
            (out_dir / "app" / "Ruffle").mkdir(parents=True, exist_ok=True)
            shutil.copy2(ruffle_x86, out_dir / "app" / "Ruffle" / "ruffle.exe$0")
        if ruffle_x64 is not None:
            (out_dir / "app" / "Ruffle").mkdir(parents=True, exist_ok=True)
            shutil.copy2(ruffle_x64, out_dir / "app" / "Ruffle" / "ruffle.exe")

        print(f"Staged {staged} files into {out_dir} (sys_x86={len(list(x86_dir.iterdir()))}, sys_x64={len(list(x64_dir.iterdir()))})")

    print("Done! Payloads are ready for Inno Setup.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
