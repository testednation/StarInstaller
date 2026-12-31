#!/usr/bin/env python3
"""
Stage v2026.4 overlays on top of a baseline extracted StarInstaller `payloads/` tree:
  - Moves mispackaged Ultimate-ASI-Loader to `app/XPGameFixes/ASI_Loader/`
  - Installs genuine Xidi v5.0.1 into `app/XPGameFixes/DirectInput_to_XInput/`
  - Installs genuine XDead (`xlive.dll`) + XLivelessAddon into `app/XPGameFixes/GFWL_xliveless/`
  - Installs DXVK v3.2.1 (`x32` & `x64`) into `app/XPGameFixes/DXVK/`
  - Installs DDrawCompat v0.7.2 into `app/XPGameFixes/DDrawCompat/`
  - Installs FastRedirect v2.3.0 (AVX/AVX2-to-SSE CPU ISA Redirect + GPU engine) into `app/FastRedirect/`
  - Stages compiled `StarPatcher.exe` & `StarPatcher32.exe` into `app/StarPatcher/`
  - Adds per-game `SafeDiscRun.cmd` launcher into `app/XPGameFixes/SafeDisc/`
"""

import argparse
import shutil
import tarfile
import zipfile
from pathlib import Path


def copy_file(src: Path, dst: Path):
    dst.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(src, dst)


def main() -> int:
    parser = argparse.ArgumentParser(description="Overlay v2026.4 updates onto staged payloads/.")
    parser.add_argument("--payloads", type=Path, required=True, help="Path to staged payloads/")
    parser.add_argument("--upstream", type=Path, required=True, help="Directory with downloaded upstream archives")
    parser.add_argument("--starpatcher-dir", type=Path, required=True, help="Directory with StarPatcher.exe & StarPatcher32.exe")
    args = parser.parse_args()

    payloads = args.payloads.resolve()
    up = args.upstream.resolve()
    sp = args.starpatcher_dir.resolve()
    xpgf = payloads / "app" / "XPGameFixes"

    # 1. Move old Ultimate-ASI-Loader DLLs from DirectInput_to_XInput into dedicated ASI_Loader/
    old_dinput = xpgf / "DirectInput_to_XInput"
    asi_dir = xpgf / "ASI_Loader"
    if (old_dinput / "x86" / "dinput8.dll").is_file():
        copy_file(old_dinput / "x86" / "dinput8.dll", asi_dir / "x86" / "dinput8.dll")
    if (old_dinput / "x64" / "dinput8.dll").is_file():
        copy_file(old_dinput / "x64" / "dinput8.dll", asi_dir / "x64" / "dinput8.dll")
    (asi_dir / "README_ASI_LOADER.txt").write_text(
        "Ultimate-ASI-Loader (ThirteenAG)\r\n"
        "================================\r\n"
        "Universal proxy DLL (dinput8.dll) for loading .asi game patches and mods.\r\n"
        "Copy x86\\dinput8.dll (32-bit games) or x64\\dinput8.dll (64-bit games)\r\n"
        "into your game directory alongside a scripts\\ or plugins\\ folder.\r\n",
        encoding="utf-8",
    )

    # 2. Replace DirectInput_to_XInput with genuine Xidi v5.0.1
    if old_dinput.exists():
        shutil.rmtree(old_dinput)
    xidi_zip = next(up.glob("Xidi-*.zip"))
    with zipfile.ZipFile(xidi_zip) as zf:
        for member in zf.namelist():
            if member.endswith("/"):
                continue
            parts = member.split("/", 1)
            rel = parts[1] if len(parts) > 1 else parts[0]
            if rel.startswith(("Win32/", "x64/")) or rel in ("LICENSE", "README.md"):
                dst = old_dinput / rel
                dst.parent.mkdir(parents=True, exist_ok=True)
                dst.write_bytes(zf.read(member))
    (old_dinput / "README_DINPUT.txt").write_text(
        "Xidi v5.0.1 — DirectInput / WinMM to XInput Controller Bridge\r\n"
        "=============================================================\r\n"
        "For 32-bit games: Copy Win32\\dinput8.dll (or dinput.dll / winmm.dll),\r\n"
        "Win32\\Xidi.32.dll, and Win32\\Xidi.HookModule.32.dll into the game folder.\r\n"
        "For 64-bit games: Copy files from x64\\ instead.\r\n",
        encoding="utf-8",
    )

    # 3. Replace GFWL_xliveless with genuine XDead (xlive.dll) + XLivelessAddon
    gfwl_dir = xpgf / "GFWL_xliveless"
    if gfwl_dir.exists():
        shutil.rmtree(gfwl_dir)
    gfwl_dir.mkdir(parents=True, exist_ok=True)
    xdead_zip = next(up.glob("xdead-*.zip"))
    with zipfile.ZipFile(xdead_zip) as zf:
        for member in zf.namelist():
            if member.lower().endswith("xlive.dll"):
                (gfwl_dir / "xlive.dll").write_bytes(zf.read(member))
    xla_zip = up / "XLivelessAddon.zip"
    if xla_zip.is_file():
        with zipfile.ZipFile(xla_zip) as zf:
            for member in zf.namelist():
                if not member.endswith("/"):
                    dst = gfwl_dir / "XLivelessAddon" / member
                    dst.parent.mkdir(parents=True, exist_ok=True)
                    dst.write_bytes(zf.read(member))
    (gfwl_dir / "README_GFWL.txt").write_text(
        "Games for Windows - LIVE (GFWL) Bypass — XDead + XLivelessAddon\r\n"
        "===============================================================\r\n"
        "Copy xlive.dll into the game directory next to the game .exe to bypass\r\n"
        "Games for Windows - LIVE sign-in and restore offline saves.\r\n"
        "(Optional GTA IV / ASI plugin extras are in XLivelessAddon\\.)\r\n",
        encoding="utf-8",
    )

    # 4. Add DXVK v3.2.1 (D3D8/9/10/11 -> Vulkan)
    dxvk_dir = xpgf / "DXVK"
    if dxvk_dir.exists():
        shutil.rmtree(dxvk_dir)
    dxvk_tar = next(up.glob("dxvk-*.tar.gz"))
    with tarfile.open(dxvk_tar, "r:gz") as tf:
        for member in tf.getmembers():
            if not member.isfile():
                continue
            parts = member.name.split("/", 1)
            rel = parts[1] if len(parts) > 1 else parts[0]
            if rel.startswith(("x32/", "x64/")) and rel.lower().endswith(".dll"):
                dst = dxvk_dir / rel
                dst.parent.mkdir(parents=True, exist_ok=True)
                with tf.extractfile(member) as src_f:
                    dst.write_bytes(src_f.read())
    (dxvk_dir / "README_DXVK.txt").write_text(
        "DXVK v3.2.1 — Direct3D 8/9/10/11 to Vulkan Translation Layer\r\n"
        "============================================================\r\n"
        "Copy the matching DLL(s) from x32\\ (32-bit games) or x64\\ (64-bit games)\r\n"
        "next to the game executable to fix stutter and boost FPS on modern GPUs.\r\n",
        encoding="utf-8",
    )

    # 5. Add DDrawCompat v0.7.2
    ddc_dir = xpgf / "DDrawCompat"
    if ddc_dir.exists():
        shutil.rmtree(ddc_dir)
    ddc_dir.mkdir(parents=True, exist_ok=True)
    ddc_zip = next(up.glob("DDrawCompat-*.zip"))
    with zipfile.ZipFile(ddc_zip) as zf:
        for member in zf.namelist():
            if member.lower().endswith("ddraw.dll"):
                (ddc_dir / "ddraw.dll").write_bytes(zf.read(member))
    (ddc_dir / "README_DDRAWCOMPAT.txt").write_text(
        "DDrawCompat v0.7.2 — DirectDraw & GDI Compatibility Wrapper\r\n"
        "===========================================================\r\n"
        "Copy ddraw.dll next to the game executable to resolve palette corruption,\r\n"
        "frame pacing issues, and black screens in classic 1995-2003 2D/3D games.\r\n",
        encoding="utf-8",
    )

    # 6. Add FastRedirect v2.3.0 (AVX/AVX2-to-SSE CPU ISA Redirect & Legacy GPU Engine)
    fr_dir = payloads / "app" / "FastRedirect"
    if fr_dir.exists():
        shutil.rmtree(fr_dir)
    fr_zip = next(up.glob("FastRedirect-Portable-*.zip"))
    with zipfile.ZipFile(fr_zip) as zf:
        for member in zf.namelist():
            if member.endswith("/"):
                continue
            dst = fr_dir / member
            dst.parent.mkdir(parents=True, exist_ok=True)
            dst.write_bytes(zf.read(member))

    # 7. Stage StarPatcher.exe & StarPatcher32.exe
    sp_dst = payloads / "app" / "StarPatcher"
    copy_file(sp / "StarPatcher.exe", sp_dst / "StarPatcher.exe")
    copy_file(sp / "StarPatcher32.exe", sp_dst / "StarPatcher32.exe")

    # 8. Add per-game SafeDiscRun.cmd (replaces unsafe machine-wide __COMPAT_LAYER)
    sd_dir = xpgf / "SafeDisc"
    sd_dir.mkdir(parents=True, exist_ok=True)
    (sd_dir / "SafeDiscRun.cmd").write_text(
        "@echo off\r\n"
        "if \"%~1\"==\"\" (\r\n"
        "  echo Usage: Drag and drop a SafeDisc-protected game .exe onto SafeDiscRun.cmd\r\n"
        "  echo    or: SafeDiscRun.cmd \"C:\\Path\\To\\Game.exe\" [args]\r\n"
        "  pause\r\n"
        "  exit /b 1\r\n"
        ")\r\n"
        "set \"__COMPAT_LAYER=RedirectDrvMgt\"\r\n"
        "start \"\" /D \"%~dp1\" \"%~1\" %2 %3 %4 %5 %6 %7 %8 %9\r\n",
        encoding="utf-8",
    )

    # 9. Add missing LAVFilters.Dependencies.manifest (fixes Win32 SxS Error 14001 on regsvr32/LoadLibrary!)
    repo_root = Path(__file__).resolve().parent.parent
    for arch in ("x86", "x64"):
        man_src = repo_root / "configs" / "LAVFilters" / arch / "LAVFilters.Dependencies.manifest"
        if man_src.is_file():
            copy_file(man_src, payloads / "app" / "LAVFilters" / arch / "LAVFilters.Dependencies.manifest")

    print("Successfully staged all v2026.4 overlays!")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
