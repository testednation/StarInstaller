# StarInstaller

**All-In-One Windows XP–11 Runtime, CPU ISA Illegal-Instruction Fix, DirectX, Codec & Retro Game Preservation Suite**

[![Release](https://img.shields.io/github/v/release/testednation/StarInstaller?label=release)](https://github.com/testednation/StarInstaller/releases)
[![Build & Functional Tests](https://github.com/testednation/StarInstaller/actions/workflows/build.yml/badge.svg)](https://github.com/testednation/StarInstaller/actions/workflows/build.yml)
[![Platform](https://img.shields.io/badge/Windows-XP%20%E2%80%93%2011%20(x86%20%2F%20x64)-0078D6)](#complete-component-matrix-v20264)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

StarInstaller packs every essential legacy and modern Windows runtime, DirectX library, DirectShow codec, 16-bit execution engine, classic web projector, retro PC game compatibility wrapper, and **CPU ISA illegal-instruction (`0xC000001D`) mitigation toolkit** into a single **offline-first Inno Setup 5.6.1 Unicode installer** (plus a `<1 MB` verified Web Stub installer).

> **Downloads:** Grab **`StarInstaller_XP-11_AIO.exe`** (offline AIO), **`StarInstaller_Web.exe`** (<1 MB verified web stub), or standalone **`StarPatcher.exe` / `StarPatcher32.exe`** from [**GitHub Releases (`v2026.4`)**](https://github.com/testednation/StarInstaller/releases).

---

## Fixing Illegal Instructions (`0xC000001D`) in Apps & Games

If apps crash with `0xC000001D` (`STATUS_ILLEGAL_INSTRUCTION`) on older CPUs (non-AVX / non-AVX2 / pre-Haswell / older VMs) or after installing mismatched runtimes, StarInstaller `v2026.4` addresses this at three layers:

1. **Zero Unsafe OS DLL Overwrites:** System-owned DLLs (`mfc42`, `msvcp60`, `ucrtbase`, `XAudio2_8/9`, `XInput1_4/9_1_0`) use strict `onlyifdoesntexist`, and VC++/DirectX/Vulkan/OpenAL use version checks so newer system DLLs are never downgraded or mismatched.
2. **Bundled [FastRedirect v2.3.0](https://github.com/testednation/fastredirect) (`cpufix\fastredirect`):** Runs modern AVX / AVX2 / FMA3 / BMI1 / BMI2 / F16C / SSE4.1 / SSE4.2 / POPCNT / LZCNT / TZCNT / MOVBE binaries on older SSE-only CPUs via an in-process `#UD` Vectored Exception Handler:
   ```bat
   fastredirect launch --avx-redirect=spoof "C:\Path\To\ModernApp.exe"
   fastredirect cpu-test
   ```
3. **Bundled `StarPatcher` (`cpufix\starpatcher`):** Native zero-dependency Win32 C++ GUI + CLI compiled with strict baseline ISA (`/arch:IA32` on x86, SSE2-only on x64):
   ```bat
   StarPatcher.exe --diag                          :: Check CPU ISA & all installed runtimes
   StarPatcher.exe --inspect "C:\Game\game.exe"    :: Scan PE imports, 4GB LAA & AVX/SSE4 risk
   StarPatcher.exe --laa "C:\Game\game.exe"        :: Enable 4GB Large Address Aware (+ .bak)
   StarPatcher.exe --apply dxvk "C:\Game\game.exe" :: 1-click drop-in deploy (+ rollback)
   StarPatcher.exe --verify-dll "C:\Path\foo.dll"  :: SEH-guarded LoadLibraryW (catches 0xC000001D)
   ```

---

## Features & Included Components

### Installation Profiles

| Profile | Description |
|---------|-------------|
| **Full Installation** *(Recommended)* | Complete runtime, CPU ISA fix, codec, retro gaming, 16-bit, media player & developer suite |
| **Gaming & Retro Suite** | VC++ AIO, FastRedirect, StarPatcher, DirectX 9–12 & D3DRM, DXVK 3.2.1, DDrawCompat 0.7.2, dgVoodoo2, cnc-ddraw, DSOAL, Xidi 5.0.1, XDead GFWL, ASI Loader, LAV Filters, MSXML 4.0, DirectPlay, SafeDiscShim, WineVDM/NTVDM, WinHlp32, OpenAL, Vulkan, PhysX, XNA 4.0, VB 1–6, Flash/Ruffle, Shockwave |
| **Developer Suite** | VC++ AIO, .NET 4.8.1 / 8 LTS / 10, Visual J# 2.0, MSXML 4.0, WSH/VBScript Guard, FastRedirect, StarPatcher, DirectX 9–12 & Managed DX, WinHlp32, OpenJDK, Python 3.12, WebView2 |
| **Custom** | Pick any individual component; incompatible OS components are automatically disabled |

---

### Complete Component Matrix (`v2026.4`)

| Component | Key Contents | Arch | Mode | OS Support |
|-----------|--------------|------|------|------------|
| **Visual C++ AIO (1998–2026)** | `msvcp60`–`140`, `msvcr71`–`120`, `vcruntime140`, `concrt140`, `vcamp`, `vccorlib`, `vcomp`, `mfc42`/`mfc42u`, `ucrtbase` + full `Major`/`Minor`/`Bld`/`Version` registry keys | x86 + x64 | Offline | XP – 11 |
| **FastRedirect v2.3.0 (`cpufix\fastredirect`)** | AVX/AVX2/FMA/BMI/SSE4-to-SSE `#UD` CPU ISA Redirect + Legacy Win32 GPU/Dark-Mode Engine | x86 + x64 | Offline | XP SP3 – 11 |
| **StarPatcher (`cpufix\starpatcher`)** | Native Win32 GUI/CLI: PE/ISA scanner, 4GB LAA patcher, 1-click drop-in deployer/rollback, `--diag`, `--verify-dll` | x86 + x64 | Offline | XP SP3 – 11 |
| **DirectX June 2010 (`directx\dx9`)** | `D3DX9_24`–`43`, `D3DX10_33`–`43`, `D3DX11_42`–`43`, `XAudio2_0`–`9`, `XACT2`/`3`, `X3DAudio`, `XInput` | x86 + x64 | Offline | XP – 11 |
| **DirectX 12 (`directx\dx12`)** | App-local Win10/11 Agility SDK (`{app}\DirectX12\`) + XP-only stubs (never touches Win7/8/8.1/10/11 `System32`) | x86 + x64 | Offline | XP – 11 |
| **Managed DirectX (`directx\managed`)** | `.NET 1.1 / 2.0` `Microsoft.DirectX*.dll` assemblies | x86 | Offline | XP – 11 |
| **Direct3D Retained Mode (`directx\d3drm`)** | `d3drm.dll` & `d3dxof.dll` (1990s DirectX 5/6 games) | x86 | Offline | XP – 11 |
| **.NET Framework 4.8.1 (`dotnet`)** | Core CLR `v4.0.30319` + BCL + Compilers + `mscoree.dll` shims | x86 + x64 | Offline | Pre-Win10 |
| **.NET 8 LTS & .NET 10 Desktop (`dotnet8`/`dotnet10`)** | Official Microsoft Windows Desktop Runtimes | x86 / x64 | Online | Win7 SP1 – 11 |
| **Visual J# .NET 2.0 (`vjsharp`)** | `vjc.exe`, `vjsc.dll`, `vjslib.dll`, `vjsnativ.dll`, `vjswfc.dll` | x86 | Offline | XP – 11 |
| **MSXML 4.0 SP3 (`msxml`)** | `msxml4.dll` + `msxml4r.dll` (explicit 32-bit COM registration) | x86 | Offline | XP – 11 |
| **WSH & VBScript Guard (`vbscript`)** | Re-registers `vbscript.dll`, enables WSH, preserves Win11 24H2+ `VBSCRIPT` FoD via DISM | x86 + x64 | Offline | XP – 11 |
| **LAV Filters (`lavfilters`)** | DirectShow `LAVSplitter.ax`, `LAVVideo.ax`, `LAVAudio.ax` + clean unregister on uninstall | x86 + x64 | Offline | XP – 11 |
| **Retro Game Drop-in Kit (`xpgamecompat\dropin`)** | [**15-Tool Drop-in Toolkit**](docs/XP_GAME_FIXES.md): **DXVK 3.2.1**, **DDrawCompat 0.7.2**, **dgVoodoo2**, **cnc-ddraw** + GLSL shaders, **d3d8to9**, **DSOAL**, **Xidi 5.0.1** (DirectInput→XInput), **XDead + XLivelessAddon** (GFWL), **Ultimate-ASI-Loader**, **ogg-winmm**, **FrogASPI**, **D3DRM**, **MS-DOS Player**, **Roland SC-55.sf2**, **SafeDiscRun.cmd** | x86 + x64 | Offline | XP – 11 |
| **SafeDiscShim (`xpgamecompat\safedisc`)** | `SafeDiscShim.sdb` + `drvmgt.dll` + per-game `SafeDiscRun.cmd` (zero global `__COMPAT_LAYER` pollution) | x86 | Offline | Win7 – 11 |
| **16-Bit Legacy & MS-DOS (`dos16bit`)** | **WineVDM / OTVDM** (`NtVdm64` for x64) & native 32-bit **NTVDM** DISM enabler | x64 / x86 | Offline | Win7 – 11 |
| **WinHlp32 (`winhlp32`)** | Standalone patched `winhlp32.exe` + `.hlp` file association | x86 | Offline | Vista – 11 |
| **OpenAL / Vulkan / PhysX / XNA 4.0** | `OpenAL32.dll`, `vulkan-1.dll`, NVIDIA PhysX (`x86`/`x64`), XNA Framework 4.0 | x86 + x64 | Offline | XP – 11 |
| **Visual Basic 1.0 – 6.0 (`vb`)** | `msvbvm60.dll`, `MSCOMCTL.OCX`, `MSVBVM50.DLL`, `Vb40032`, `Vb40016`, `Vbrun300`, `VBRUN200`, `VBRUN100` | x86 | Offline | XP – 11 |
| **Flash, Ruffle & Shockwave** | **Ruffle** (`x86`/`x64`), **Flash Player 32** Standalone, **Shockwave Projector (`SPR.exe`)** + file associations | x86 + x64 | Offline | XP – 11 |
| **Eclipse Temurin OpenJDK (`java`)** | Temurin 8 (XP/Vista), Temurin 17 (Win7+ x86), **Temurin 21.0.13 LTS GA** (Win7+ x64) | x86 / x64 | Online | XP – 11 |
| **Python Portable (`python`)** | Python 3.4.4 MSI (XP) or **Python 3.12.8 Embeddable** with `import site` auto-enabled | x86 / x64 | Online | XP – 11 |
| **Edge WebView2 (`webview2`)** | Official Evergreen Bootstrapper (`/silent /install`) | x86 / x64 | Online | Win7 SP1 – 11 |

---

## Silent & Unattended Installation

```bat
:: Full silent install (no UI, no reboot)
StarInstaller_XP-11_AIO.exe /VERYSILENT /SUPPRESSMSGBOXES /NORESTART

:: Gaming & Retro preset (includes FastRedirect, StarPatcher, DXVK, DDrawCompat, Xidi, GFWL)
StarInstaller_XP-11_AIO.exe /VERYSILENT /TYPE=gaming /NORESTART

:: Custom component subset
StarInstaller_XP-11_AIO.exe /VERYSILENT /COMPONENTS="vcredist,cpufix,directx\dx9,lavfilters,dos16bit\winevdm" /NORESTART
```

---

## Repository Structure

```text
StarInstaller/
├── .github/workflows/build.yml   # Windows CI: compile StarPatcher + AIO + Web + functional tests + release
├── installer/
│   ├── StarInstaller.iss         # Full AIO Inno Setup 5.6.1 Unicode / 6.x script
│   └── StarInstaller_Web.iss     # <1 MB SHA-256-verified Web Stub installer
├── src/starpatcher/
│   └── starpatcher.cpp           # Zero-dependency Win32 C++ GUI/CLI (LAA, PE/ISA, drop-in, --diag, --verify-dll)
├── scripts/
│   ├── extract_payloads.py       # Unpacks baseline payloads with SHA-256 check
│   ├── stage_v2026_4_payloads.py # Overlays DXVK, DDrawCompat, Xidi, XDead, FastRedirect, StarPatcher
│   └── audit_payloads.py         # Automated PE arch, duplicate DLL & required file CI audit
├── tests/
│   └── functional_test.ps1       # Live Windows silent install, SEH LoadLibraryW (0xC000001D), FastRedirect cpu-test & uninstall tests
├── configs/                      # Extracted INI/CONF/INF/REG configs, GLSL shaders & READMEs
├── docs/
│   ├── XP_GAME_FIXES.md          # Usage guide for the retro game drop-in toolkit
│   └── IMPROVEMENTS.md           # Technical audit & roadmap
├── manifests/
│   ├── payloads.json             # Baseline payload SHA-256 & PE manifest
│   └── SHA256SUMS.txt            # Release binary checksums
├── CHANGELOG.md
├── LICENSE
└── README.md
```

---

## Automated Verification & Functional Testing

Every build in GitHub Actions (`windows-latest`) runs:
1. **`scripts/audit_payloads.py`** — blocks builds on any PE architecture mismatch (`x86` vs `x64`), mispackaged duplicate DLL (`xlive.dll == dinput8.dll`), or missing required payload.
2. **`tests/functional_test.ps1`** — silently installs `StarInstaller_XP-11_AIO.exe`, runs SEH-guarded `LoadLibraryW` across 29 x64 & x86 DLLs (failing immediately on `0xC000001D` Illegal Instruction), executes `fastredirect cpu-test` (x64 & x86 `#UD` AVX/AVX2/BMI/SSE4 emulation), tests `StarPatcher` (`--diag`, `--inspect`, `--laa`, `--apply`, `--rollback`), verifies `ruffle.exe --version`, checks registry integrity, and verifies clean silent uninstallation.
