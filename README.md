<p align="center">
  <img src="assets/starinstaller.png" alt="StarInstaller Icon" width="160" height="160" />
</p>

<h1 align="center">StarInstaller</h1>

<p align="center">
  <strong>All-In-One Windows XP–11 Runtime, CPU ISA Illegal-Instruction Fix, DirectX, Codec &amp; Retro Game Preservation Suite</strong><br/>
  Runs natively on <strong>Windows XP SP3 through Windows 11</strong> (<code>x86</code> &amp; <code>x64</code>), compiled with <strong>Inno Setup 5.6.1 Unicode</strong>.
</p>

<p align="center">
  <a href="https://github.com/testednation/StarInstaller/releases"><img src="https://img.shields.io/github/v/release/testednation/StarInstaller?label=release" alt="Release" /></a>
  <a href="https://github.com/testednation/StarInstaller/actions/workflows/build.yml"><img src="https://github.com/testednation/StarInstaller/actions/workflows/build.yml/badge.svg" alt="Build &amp; Functional Tests" /></a>
  <img src="https://img.shields.io/badge/Windows-XP%20%E2%80%93%2011%20(x86%20%2F%20x64)-0078D6" alt="Windows XP-11" />
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-green" alt="MIT License" /></a>
</p>

---

## Downloads (`v2026.4`)

All binaries are compiled, PE/duplicate-audited, and live-verified on Windows (`0` failures across 31 SEH-guarded DLL loads and 20 CPU ISA emulation tests) in [GitHub Actions](https://github.com/testednation/StarInstaller/actions/workflows/build.yml) and mirrored to [**GitHub Releases (`v2026.4`)**](https://github.com/testednation/StarInstaller/releases/tag/v2026.4) and Google Drive (`Binaries/starinstaller/`).

| Package | Description | Size | SHA-256 |
|---|---|---|---|
| [**`StarInstaller_v2026.4_XP-11_AIO.exe`**](https://github.com/testednation/StarInstaller/releases/download/v2026.4/StarInstaller_v2026.4_XP-11_AIO.exe) | Full offline All-In-One installer (Inno Setup 5.6.1 Unicode, Windows XP–11) | 131.6 MiB | `8da9ed24953e5042370ebd84f7a19c09e93ed26afe717635e4637da5e9218a2c` |
| [**`StarInstaller_v2026.4_Web.exe`**](https://github.com/testednation/StarInstaller/releases/download/v2026.4/StarInstaller_v2026.4_Web.exe) | Lightweight Web Stub installer (downloads & SHA-256 verifies AIO from Releases) | 807 KiB | `5a0cf7f54922b3c86b3418732cdc1f9c352a79bf144659c98061e9c11078a350` |
| [**`StarPatcher_v2026.4_x64.exe`**](https://github.com/testednation/StarInstaller/releases/download/v2026.4/StarPatcher_v2026.4_x64.exe) | Standalone 64-bit Game Patcher, 4GB LAA, PE/ISA Scanner &amp; Diagnostics (SSE2-only) | 501 KiB | `100dbf8666b366b913c902a106057d3b067d7f3041b28741aa6c61ba6dbf5105` |
| [**`StarPatcher_v2026.4_x86.exe`**](https://github.com/testednation/StarInstaller/releases/download/v2026.4/StarPatcher_v2026.4_x86.exe) | Standalone 32-bit Game Patcher &amp; Diagnostics (`/arch:IA32`, XP SP3-safe) | 431 KiB | `1e622537b1e5a986d5affba953f5a33af93575e544438196575314d271e40f8d` |
| [**`SHA256SUMS.txt`**](https://github.com/testednation/StarInstaller/releases/download/v2026.4/SHA256SUMS.txt) | Official SHA-256 checksum manifest | 390 B | — |

---

## Fixing Illegal Instructions (`0xC000001D`) in Apps & Games

If applications crash with `0xC000001D` (`STATUS_ILLEGAL_INSTRUCTION`) on older CPUs (non-AVX / non-AVX2 / pre-Haswell / older VMs) or after installing mismatched runtimes, StarInstaller `v2026.4` solves this across three layers:

1. **Zero Unsafe OS DLL Overwrites:** System-owned DLLs (`mfc42`, `mfc42u`, `msvcp60`, `ucrtbase`, `XAudio2_8/9`, `XInput1_4/9_1_0/Uap`, `d3dxof`) use strict `onlyifdoesntexist`, and VC++/DirectX/Vulkan/OpenAL use version checks so newer system DLLs are never downgraded or mismatched.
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
|---|---|
| **Full Installation** *(Recommended)* | Complete runtime, CPU ISA fix, codec, retro gaming, 16-bit, media player &amp; developer suite |
| **Gaming &amp; Retro Suite** | VC++ AIO, FastRedirect, StarPatcher, DirectX 9–12 &amp; D3DRM, DXVK 3.2.1, DDrawCompat 0.7.2, dgVoodoo2, cnc-ddraw, DSOAL, Xidi 5.0.1, XDead GFWL, ASI Loader, LAV Filters, MSXML 4.0, DirectPlay, SafeDiscShim, WineVDM/NTVDM, WinHlp32, OpenAL, Vulkan, PhysX, XNA 4.0, VB 1–6, Flash/Ruffle, Shockwave |
| **Developer Suite** | VC++ AIO, .NET 4.8.1 / 8 LTS / 10, Visual J# 2.0, MSXML 4.0, WSH/VBScript Guard, FastRedirect, StarPatcher, DirectX 9–12 &amp; Managed DX, WinHlp32, OpenJDK, Python 3.12, WebView2 |
| **Custom** | Pick any individual component; incompatible OS components are automatically disabled |

### Complete Component Matrix (`v2026.4`)

| Component | Key Contents | Arch | Mode | OS Support |
|---|---|---|---|---|
| **Visual C++ AIO (1998–2026)** | `msvcp60`–`140`, `msvcr71`–`120`, `vcruntime140`, `concrt140`, `vcamp`, `vccorlib`, `vcomp`, `mfc42`/`mfc42u`, `ucrtbase` + full `Major`/`Minor`/`Bld`/`Version` &amp; `WOW6432Node` keys | x86 + x64 | Offline | XP – 11 |
| **FastRedirect v2.3.0 (`cpufix\fastredirect`)** | AVX/AVX2/FMA/BMI/SSE4-to-SSE `#UD` CPU ISA Redirect + Legacy Win32 GPU/Dark-Mode Engine | x86 + x64 | Offline | XP SP3 – 11 |
| **StarPatcher (`cpufix\starpatcher`)** | Native Win32 GUI/CLI: PE/ISA scanner, 4GB LAA patcher, 1-click drop-in deployer/rollback, `--diag`, `--verify-dll` | x86 + x64 | Offline | XP SP3 – 11 |
| **DirectX June 2010 (`directx\dx9`)** | `D3DX9_24`–`43`, `D3DX10_33`–`43`, `D3DX11_42`–`43`, `XAudio2_0`–`9`, `XACT2`/`3`, `X3DAudio`, `XInput` | x86 + x64 | Offline | XP – 11 |
| **DirectX 12 (`directx\dx12`)** | App-local Win10/11 Agility SDK (`{app}\DirectX12\`) + XP-only stubs (never touches Win7–11 `System32`) | x86 + x64 | Offline | XP – 11 |
| **Managed DirectX (`directx\managed`)** | `.NET 1.1 / 2.0` `Microsoft.DirectX*.dll` assemblies | x86 | Offline | XP – 11 |
| **Direct3D Retained Mode (`directx\d3drm`)** | `d3drm.dll` &amp; `d3dxof.dll` (1990s DirectX 5/6 games) | x86 | Offline | XP – 11 |
| **.NET Framework 4.8.1 (`dotnet`)** | Core CLR `v4.0.30319` + BCL + Compilers + `mscoree.dll` shims | x86 + x64 | Offline | Pre-Win10 |
| **.NET 8 LTS &amp; .NET 10 Desktop (`dotnet8`/`dotnet10`)** | Official Microsoft Windows Desktop Runtimes | x86 / x64 | Online | Win7 SP1 – 11 |
| **Visual J# .NET 2.0 (`vjsharp`)** | `vjc.exe`, `vjsc.dll`, `vjslib.dll`, `vjsnativ.dll`, `vjswfc.dll` | x86 | Offline | XP – 11 |
| **MSXML 4.0 SP3 (`msxml`)** | `msxml4.dll` + `msxml4r.dll` (explicit 32-bit COM registration) | x86 | Offline | XP – 11 |
| **WSH &amp; VBScript Guard (`vbscript`)** | Re-registers `vbscript.dll`, enables WSH, preserves Win11 24H2+ `VBSCRIPT` FoD via DISM | x86 + x64 | Offline | XP – 11 |
| **LAV Filters (`lavfilters`)** | DirectShow `LAVSplitter.ax`, `LAVVideo.ax`, `LAVAudio.ax` + SxS `LAVFilters.Dependencies.manifest` + clean unregister | x86 + x64 | Offline | XP – 11 |
| **Retro Game Drop-in Kit (`xpgamecompat\dropin`)** | [**15-Tool Drop-in Toolkit**](docs/XP_GAME_FIXES.md): **DXVK 3.2.1**, **DDrawCompat 0.7.2**, **dgVoodoo2**, **cnc-ddraw** + GLSL shaders, **d3d8to9**, **DSOAL**, **Xidi 5.0.1**, **XDead + XLivelessAddon** (GFWL), **Ultimate-ASI-Loader**, **ogg-winmm**, **FrogASPI**, **D3DRM**, **MS-DOS Player**, **Roland SC-55.sf2**, **SafeDiscRun.cmd** | x86 + x64 | Offline | XP – 11 |
| **SafeDiscShim (`xpgamecompat\safedisc`)** | `SafeDiscShim.sdb` + `drvmgt.dll` + per-game `SafeDiscRun.cmd` (zero global `__COMPAT_LAYER` pollution) | x86 | Offline | Win7 – 11 |
| **16-Bit Legacy &amp; MS-DOS (`dos16bit`)** | **WineVDM / OTVDM** (`NtVdm64` for x64) &amp; native 32-bit **NTVDM** DISM enabler | x64 / x86 | Offline | Win7 – 11 |
| **WinHlp32 (`winhlp32`)** | Standalone patched `winhlp32.exe` + `.hlp` file association | x86 | Offline | Vista – 11 |
| **OpenAL / Vulkan / PhysX / XNA 4.0** | `OpenAL32.dll`, `vulkan-1.dll`, NVIDIA PhysX (`x86`/`x64`), XNA Framework 4.0 | x86 + x64 | Offline | XP – 11 |
| **Visual Basic 1.0 – 6.0 (`vb`)** | `msvbvm60.dll`, `MSCOMCTL.OCX`, `MSVBVM50.DLL`, `Vb40032`, `Vb40016`, `Vbrun300`, `VBRUN200`, `VBRUN100` | x86 | Offline | XP – 11 |
| **Flash, Ruffle &amp; Shockwave** | **Ruffle** (`x86`/`x64`), **Flash Player 32** Standalone, **Shockwave Projector (`SPR.exe`)** + file associations | x86 + x64 | Offline | XP – 11 |
| **Eclipse Temurin OpenJDK (`java`)** | Temurin 8 (XP/Vista), Temurin 17 (Win7+ x86), **Temurin 21.0.13 LTS GA** (Win7+ x64) | x86 / x64 | Online | XP – 11 |
| **Python Portable (`python`)** | Python 3.4.4 MSI (XP) or **Python 3.12.8 Embeddable** with `import site` auto-enabled | x86 / x64 | Online | XP – 11 |
| **Edge WebView2 (`webview2`)** | Official Evergreen Bootstrapper (`/silent /install`) | x86 / x64 | Online | Win7 SP1 – 11 |

---

## Silent & Unattended Installation

```bat
:: Full silent install (no UI, no reboot)
StarInstaller_v2026.4_XP-11_AIO.exe /VERYSILENT /SUPPRESSMSGBOXES /NORESTART

:: Gaming & Retro preset (includes FastRedirect, StarPatcher, DXVK, DDrawCompat, Xidi, GFWL)
StarInstaller_v2026.4_XP-11_AIO.exe /VERYSILENT /TYPE=gaming /NORESTART

:: Custom component subset
StarInstaller_v2026.4_XP-11_AIO.exe /VERYSILENT /COMPONENTS="vcredist,cpufix,directx\dx9,lavfilters,dos16bit\winevdm" /NORESTART
```

---

## Repository Structure

```text
StarInstaller/
├── .github/workflows/build.yml   # Windows CI: compile StarPatcher + AIO + Web + functional tests + release
├── assets/
│   ├── starinstaller.png         # Transparent 512x512 icon artwork
│   └── starinstaller.ico         # Multi-resolution Windows icon (16..256px)
├── installer/
│   ├── StarInstaller.iss         # Full AIO Inno Setup 5.6.1 Unicode / 6.x script
│   └── StarInstaller_Web.iss     # SHA-256-verified Web Stub installer
├── src/starpatcher/
│   ├── starpatcher.cpp           # Zero-dependency Win32 C++ GUI/CLI (LAA, PE/ISA, drop-in, --diag, --verify-dll)
│   └── starpatcher.rc            # Embedded Win32 icon & version metadata resource
├── scripts/
│   ├── extract_payloads.py       # Unpacks baseline payloads with SHA-256 & collision handling
│   ├── stage_v2026_4_payloads.py # Overlays DXVK, DDrawCompat, Xidi, XDead, FastRedirect, LAV manifests, StarPatcher
│   └── audit_payloads.py         # Automated PE arch, duplicate DLL & SxS manifest CI audit
├── tests/
│   └── functional_test.ps1       # Live Windows silent install, SEH LoadLibraryW (0xC000001D), FastRedirect cpu-test & uninstall tests
├── configs/                      # Extracted INI/CONF/INF/REG/manifest configs, GLSL shaders & READMEs
├── docs/
│   ├── XP_GAME_FIXES.md          # Usage guide for the retro game drop-in toolkit
│   └── IMPROVEMENTS.md           # Technical audit & roadmap
├── manifests/
│   ├── payloads.json             # Baseline payload SHA-256 & PE manifest
│   └── SHA256SUMS.txt            # Verified v2026.4 release checksums
├── CHANGELOG.md
├── LICENSE
└── README.md
```

---

## Automated Verification & Functional Testing

Every release build in GitHub Actions (`windows-latest`) executes:
1. **`scripts/audit_payloads.py`** — blocks builds on any PE architecture mismatch (`x86` vs `x64`), mispackaged duplicate DLL (`xlive.dll == dinput8.dll`), or missing SxS manifest (`LAVFilters.Dependencies.manifest`).
2. **`tests/functional_test.ps1`** — silently installs `StarInstaller_v2026.4_XP-11_AIO.exe`, runs SEH/VEH-guarded `LoadLibraryExW` across 31 x64 & x86 DLLs and DirectShow `.ax` filters (explicitly failing on `0xC000001D` Illegal Instruction or SxS Error `14001`), executes `fastredirect cpu-test` (20/20 x64 & x86 `#UD` AVX/AVX2/FMA/BMI/SSE4 emulation checks), tests `StarPatcher` (`--diag`, `--inspect`, `--laa`, `--apply`, `--rollback`), verifies `ruffle.exe --version`, validates registry keys (and zero global `__COMPAT_LAYER` pollution), and confirms clean silent uninstallation.
