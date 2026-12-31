# Changelog

## [2026.4] - 2026-12-30

Major reliability, illegal-instruction (`0xC000001D`) mitigation, retro-gaming upgrade, and CI functional testing release.

### Illegal Instruction (`0xC000001D`) Fixes & CPU Compatibility
- **Integrated FastRedirect v2.3.0** (`cpufix\fastredirect`): Hardware-independent AVX / AVX2 / FMA3 / BMI1 / BMI2 / F16C / SSE4.1 / SSE4.2 / POPCNT / LZCNT / TZCNT / MOVBE → SSE CPU ISA Redirect engine (`--avx-redirect=spoof`) plus legacy Win32 GPU translator, compiled strictly for XP SP3 – Windows 11 with zero AVX requirements.
- **New Companion Tool: `StarPatcher.exe` & `StarPatcher32.exe`** (`cpufix\starpatcher`): Zero-dependency native Win32 C++ GUI + CLI compiled with strict baseline ISA (`/arch:IA32` on x86, SSE2-only on x64):
  - PE import & static CPU ISA risk scanner (`--inspect`)
  - 4GB Large Address Aware patcher with PE checksum recalculation & backup (`--laa` / `--unlaa`)
  - One-click drop-in deployer & rollback (`--apply` / `--rollback`)
  - System runtime & CPU ISA health check (`--diag`)
  - SEH/VEH-guarded `LoadLibraryW` verifier (`--verify-dll`) that explicitly detects `0xC000001D` illegal instructions
- **Eliminated Unsafe OS DLL Overwrites (`Flags: ignoreversion`)**: OS-owned DLLs (`mfc42`, `mfc42u`, `msvcp60`, `ucrtbase`, `XAudio2_8/9`, `XInput1_4/9_1_0/Uap`, `d3dxof`) are now strictly `onlyifdoesntexist`, and VC++/DirectX/OpenAL/Vulkan/PhysX use version-safe checks so newer system DLLs are never downgraded.

### Critical Bug Fixes
- **Fixed LAV Filters Side-by-Side registration (`Win32 Error 14001`)**: Restored missing `LAVFilters.Dependencies.manifest` in both `LAVFilters\x86\` and `LAVFilters\x64\` (caught by the new live Windows functional test suite — previously every `LAV*.ax` silently failed to load/register).
- **Replaced mispackaged `GFWL_xliveless\xlive.dll`** (previously Ultimate-ASI-Loader) with genuine **XDead** (`xlive.dll`) + **XLivelessAddon**.
- **Replaced mispackaged `DirectInput_to_XInput\dinput8.dll`** (previously Ultimate-ASI-Loader) with genuine **Xidi v5.0.1** (`Win32` & `x64`: `dinput8.dll`, `dinput.dll`, `winmm.dll`, `Xidi.*.dll`).
- **Moved Ultimate-ASI-Loader** to its own dedicated `XPGameFixes\ASI_Loader\` directory (`x86` & `x64`).
- **Fixed DirectX 12 deployment**: XP stubs are now strictly gated to `IsWindowsXP` (never dropped onto Vista/7/8/8.1); Win10/11 Agility SDK stays strictly app-local under `{app}\DirectX12\`.
- **Fixed SafeDiscShim**: Removed machine-wide `HKLM\...\Environment\__COMPAT_LAYER=RedirectDrvMgt` overwrite; added per-game `XPGameFixes\SafeDisc\SafeDiscRun.cmd` launcher and clean `sdbinst -u` uninstall.
- **Fixed Indeo 3/4/5**: Guarded wrapper installation with `HasIndeoOriginal()` so clean Win10/11 systems never receive broken forwarded-export stubs (LAV Video Decoder handles fallback).
- **Fixed VC++ Registry Detection**: Added complete `Major`, `Minor`, `Bld`, `Rbld`, `Version`, and `WOW6432Node` keys.
- **Fixed Online Add-ons**: Updated Temurin to **21.0.13.1+2 GA** (x64), updated Python Portable to **3.12.8** with automatic `import site` enabling in `python312._pth`, added **.NET 8 LTS** & **.NET 10** Desktop Runtimes, fixed Windows 7 PowerShell 2.0 TLS 1.2 (`[Net.SecurityProtocolType]3072`), and added SHA-256 verification helper.
- **Fixed 32-bit `regsvr32.exe` & Clean Uninstallation**: Explicit `{syswow64}\regsvr32.exe` on x64, full `[UninstallRun]` for LAV Filters & SafeDiscShim, and automatic `PATH` cleanup on uninstall.

### New Additions
- **DXVK v3.2.1** (`XPGameFixes\DXVK\x32` & `x64`: `d3d8`, `d3d9`, `d3d10core`, `d3d11`, `dxgi`)
- **DDrawCompat v0.7.2** (`XPGameFixes\DDrawCompat\ddraw.dll`)
- **Web Stub Installer** (`StarInstaller_Web.exe`, <1 MB with SHA-256 verification)
- **Automated Payload Audit (`scripts/audit_payloads.py`)** and **Live Windows Functional Test Suite (`tests/functional_test.ps1`)** verified in GitHub Actions on `windows-latest`.

---

## [2026.3] - 2026-12-02

Initial archived release mirrored from Google Drive (`StarInstaller_XP-11_AIO.exe`, Inno Setup 5.6.x Unicode).
