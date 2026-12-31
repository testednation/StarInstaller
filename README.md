# StarInstaller

**All-In-One Windows XP–11 Runtime, Framework, DirectX, Codec & Retro Game Preservation Suite**

[![Release](https://img.shields.io/github/v/release/testednation/StarInstaller?label=release)](https://github.com/testednation/StarInstaller/releases)
[![Platform](https://img.shields.io/badge/Windows-XP%20%E2%80%93%2011%20(x86%20%2F%20x64)-0078D6)](#os-compatibility)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

StarInstaller packs every essential legacy and modern Windows runtime, DirectX library, DirectShow codec, 16-bit execution engine, classic web projector, and retro PC game compatibility wrapper into a single **offline-first Inno Setup installer** (~121 MB compressed / ~698 MB uncompressed) with optional online developer add-ons.

> **Pre-built Installer:** Download **`StarInstaller_XP-11_AIO.exe`** directly from [**GitHub Releases (`v2026.3`)**](https://github.com/testednation/StarInstaller/releases/tag/v2026.3) along with `SHA256SUMS.txt`.

---

## Features & Included Components

### Installation Profiles

| Profile | Description |
|---------|-------------|
| **Full Installation** *(Recommended)* | Complete runtime, codec, retro gaming, 16-bit, media player & developer suite |
| **Gaming & Retro Suite** | VC++ AIO, DirectX 9–12 & D3DRM, LAV Filters, MSXML 4.0, XP Game Fixes (DirectPlay, Indeo, SafeDiscShim, 12-tool Drop-in Kit), WineVDM/NTVDM, WinHlp32, OpenAL, Vulkan, PhysX, XNA 4.0, VB 1–6, Flash/Ruffle, Shockwave |
| **Developer Suite** | VC++ AIO, .NET 4.8.1, Visual J# 2.0, MSXML 4.0, WSH/VBScript Guard, DirectX 9–12 & Managed DX, WinHlp32, OpenJDK, Python Portable, WebView2 |
| **Custom** | Pick any individual component; incompatible OS components are automatically grayed out based on detected Windows version and architecture |

---

### Complete Component Matrix (`v2026.3`)

| Component | Key Contents | Arch | Mode | OS Support |
|-----------|--------------|------|------|------------|
| **Visual C++ AIO (1998–2022)** | `msvcp60`–`140`, `msvcr71`–`120`, `vcruntime140`, `concrt140`, `vcamp`, `vccorlib`, `vcomp`, `mfc42`/`mfc42u`, `ucrtbase` | x86 + x64 | Offline | XP – 11 |
| **DirectX June 2010 (`directx\dx9`)** | Full `D3DX9_24`–`43`, `D3DX10_33`–`43`, `D3DX11_42`–`43`, `XAudio2_0`–`9`, `XACT2`/`3`, `X3DAudio`, `XAPOFX`, `XInput` | x86 + x64 | Offline | XP – 11 |
| **DirectX 12 (`directx\dx12`)** | Win10/11 Agility SDK (`D3D12Core`, `D3D12`, `DXCore`, `D3DCompiler_47`, `d3d12SDKLayers`) + XP/Vista stubs | x86 + x64 | Offline | XP – 11 |
| **Managed DirectX (`directx\managed`)** | `.NET 1.1 / 2.0` `Microsoft.DirectX*.dll` assemblies | x86 | Offline | XP – 11 |
| **Direct3D Retained Mode (`directx\d3drm`)** | `d3drm.dll` & `d3dxof.dll` (fixes 1990s DirectX 5/6 games) | x86 | Offline | XP – 11 |
| **.NET Framework 4.8.1 (`dotnet`)** | Core CLR `v4.0.30319` + BCL + `csc`/`vbc`/`MSBuild` + `mscoree.dll` shims | x86 + x64 | Offline | Pre-Win10 |
| **Visual J# .NET 2.0 (`vjsharp`)** | `vjc.exe`, `vjsc.dll`, `vjslib.dll`, `vjsnativ.dll`, `vjswfc.dll` | x86 | Offline | XP – 11 |
| **MSXML 4.0 SP3 (`msxml`)** | `msxml4.dll` + `msxml4r.dll` (COM-registered) | x86 | Offline | XP – 11 |
| **WSH & VBScript Guard (`vbscript`)** | Re-registers `vbscript.dll`, enables WSH, preserves Windows 11 24H2+ `VBSCRIPT` FoD via DISM | x86 + x64 | Offline | XP – 11 |
| **LAV Filters (`lavfilters`)** | DirectShow `LAVSplitter.ax`, `LAVVideo.ax`, `LAVAudio.ax` + FFmpeg/QuickSync/libbluray | x86 + x64 | Offline | XP – 11 |
| **XP & Retro Game Compatibility** | DirectPlay DISM enabler, Indeo 3/4/5 registry entries, **SafeDiscShim** (`SafeDiscShim.sdb` + `drvmgt.dll`), and the [**12-Tool XPGameFixes Drop-in Toolkit**](docs/XP_GAME_FIXES.md) (`dgVoodoo2`, `cnc-ddraw` + GLSL shaders, `d3d8to9`, `DSOAL`, `ogg-winmm`, `FrogASPI`, `D3DRM`, `MS-DOS Player`, `Roland SC-55.sf2`, etc.) | x86 + x64 | Offline | XP – 11 |
| **16-Bit Legacy & MS-DOS (`dos16bit`)** | **WineVDM / OTVDM** (`NtVdm64` integration for 64-bit Windows) & native 32-bit **NTVDM** DISM enabler | x64 / x86 | Offline | Win7 – 11 |
| **WinHlp32 (`winhlp32`)** | Standalone patched `winhlp32.exe` + `.hlp` file association | x86 | Offline | Vista – 11 |
| **OpenAL (`openal`)** | `OpenAL32.dll` 3D audio runtime | x86 + x64 | Offline | XP – 11 |
| **Vulkan Loader (`vulkan`)** | Khronos `vulkan-1.dll` runtime loader | x86 + x64 | Offline | Win7 – 11 |
| **NVIDIA PhysX (`physx`)** | `PhysXDevice`, `PhysXLoader`, `PhysXUpdateLoader`, `cudart*_65` | x86 + x64 | Offline | XP – 11 |
| **Microsoft XNA 4.0 (`xna`)** | `Microsoft.Xna.Framework*.dll` + `XnaNative.dll` | x86 | Offline | XP – 11 |
| **Visual Basic 1.0 – 6.0 (`vb`)** | `msvbvm60.dll`, `MSCOMCTL.OCX`, `MSVBVM50.DLL`, `Vb40032`, `Vb40016`, `Vbrun300`, `VBRUN200`, `VBRUN100` | x86 | Offline | XP – 11 |
| **Flash & Ruffle (`flash`)** | **Ruffle** desktop emulator (`x86` & `x64`), **Adobe Flash Player 32** Standalone Projector, `.swf` association + *"Play with Ruffle Emulator"* context menu | x86 + x64 | Offline | XP – 11 |
| **Shockwave Director (`shockwave`)** | Shockwave Projector (`SPR.exe`) + `.dcr` / `.dir` / `.dxr` associations | x86 | Offline | XP – 11 |
| **Eclipse Temurin OpenJDK (`java`)** | Temurin 8 (XP/Vista) or Temurin 17 (Win7+), sets `JAVA_HOME` & `PATH` | x86 / x64 | Online | XP – 11 |
| **Python Portable (`python`)** | Python 3.4.4 MSI (XP) or Python 3.11.9 Embeddable (Win7+), adds to `PATH` | x86 / x64 | Online | XP – 11 |
| **Edge WebView2 (`webview2`)** | Official Evergreen Bootstrapper (`/silent /install`) | x86 / x64 | Online | Win7 SP1 – 11 |

---

## Silent & Unattended Installation

StarInstaller supports standard Inno Setup command-line switches for automated OS deployment, MDT, or WinPE post-install scripts:

```bat
:: Full silent install (no UI, no reboot)
StarInstaller_XP-11_AIO.exe /VERYSILENT /SUPPRESSMSGBOXES /NORESTART

:: Install only the Gaming & Retro preset
StarInstaller_XP-11_AIO.exe /VERYSILENT /TYPE=gaming /NORESTART

:: Install specific components (example: VC++, DirectX 9, LAV Filters, WineVDM)
StarInstaller_XP-11_AIO.exe /VERYSILENT /COMPONENTS="vcredist,directx\dx9,lavfilters,dos16bit\winevdm" /NORESTART
```

---

## Star* Ecosystem Integration

StarInstaller installs to `C:\Program Files\StarInstaller\` by default and integrates with companion tools:
- **[FastRedirect](https://github.com/testednation/fastredirect)** auto-discovers `StarInstaller\WineVDM\otvdmw.exe` (16-bit Win16 delegation) and `StarInstaller\XPGameFixes\dgVoodoo2\`.
- **`MS-DOS Player`** (`msdos.exe`) and **`WineVDM`** are automatically added to the system `PATH` when selected.

---

## Repository Structure

```text
StarInstaller/
├── installer/
│   └── StarInstaller.iss         # Complete reconstructed Inno Setup build script
├── configs/                      # Extracted INI/CONF/INF/REG configs, GLSL shaders & READMEs
│   ├── LAVFilters/
│   ├── Ruffle/
│   ├── Shockwave/
│   ├── WineVDM/
│   ├── WinHlp32/
│   └── XPGameFixes/
├── docs/
│   ├── XP_GAME_FIXES.md          # Usage guide for the 12-tool retro game drop-in kit
│   └── IMPROVEMENTS.md           # Technical audit of v2026.3 bugs & v2026.4+ roadmap
├── manifests/
│   ├── payloads.json             # Complete SHA-256 + PE architecture manifest (790 files)
│   └── SHA256SUMS.txt            # Release binary checksum
├── scripts/
│   └── extract_payloads.py       # Unpacks & verifies binary payloads from Release EXE
├── CHANGELOG.md
├── LICENSE
└── README.md
```

> Large third-party binary payloads (~698 MB uncompressed) are intentionally excluded from Git history and distributed via [**GitHub Releases**](https://github.com/testednation/StarInstaller/releases).

---

## Building From Source

1. **Download the baseline payload installer** (`StarInstaller_XP-11_AIO.exe`) from [GitHub Releases](https://github.com/testednation/StarInstaller/releases/tag/v2026.3).
2. **Stage and verify payloads** (requires Python 3.8+ and [`innoextract`](https://constexpr.org/innoextract/)):
   ```bash
   python3 scripts/extract_payloads.py path/to/StarInstaller_XP-11_AIO.exe
   ```
   This verifies the SHA-256 of the executable and all 790 extracted files against [`manifests/payloads.json`](manifests/payloads.json) and populates `payloads/`.
3. **Compile with Inno Setup** (5.6+ Unicode or 6.x):
   ```bat
   iscc installer\StarInstaller.iss
   ```
   The compiled executable is written to `Output\StarInstaller_XP-11_AIO.exe`.

---

## Known Issues & Planned Improvements

During the `v2026.3` repository migration and binary audit, several concrete bugs and upgrade opportunities were identified — see [**`docs/IMPROVEMENTS.md`**](docs/IMPROVEMENTS.md) for the full breakdown. Highlights:

- **Bug Fixes (`v2026.4`)**:
  - Replace mispackaged `xlive.dll` and `dinput8.dll` (currently both are Ultimate-ASI-Loader) with genuine **xliveless** and **Xidi** (`DirectInput`→`XInput`).
  - Bundle the missing `ir*_original.dll` targets needed by the Indeo 3/4/5 wrapper DLLs.
  - Restrict XP `d3d12.dll`/`dxgi.dll` stubs strictly to Windows XP (not Win 7/8/8.1), and keep Win10/11 Agility SDK app-local.
  - Stop setting `__COMPAT_LAYER=RedirectDrvMgt` globally in machine environment variables.
  - Add full VC++ registry version keys (`Major`/`Minor`/`Bld`/`Rbld` + `WOW6432Node`) and missing DirectX `XAPOFX1_1`–`1_5.dll`.
  - Update Temurin/Python URLs, verify download SHA-256 hashes, fix Win7 PowerShell TLS 1.2 & XP HTTPS downloads, and enable `pip` on embeddable Python.
- **Planned Additions**:
  - **DXVK** (D3D8/9/10/11 → Vulkan), **DDrawCompat**, **4GB/LAA Patcher**, **.NET 8/10 Desktop Runtime**, **VC++ 2005/2008 SxS manifests**, **VirtualMIDISynth** auto-wired to `Roland_SC55.sf2`, a native Win32 **Game Drop-in Patcher GUI**, and a **Web/Stub installer** variant.

---

## Verification (`v2026.3`)

```text
SHA-256 (StarInstaller_XP-11_AIO.exe):
d683bb654f446b79b82e1dfe25c902df974a4ee20668b1c8b20de5a6734ad67e
Size: 126,848,695 bytes (121.0 MiB, Inno Setup 5.6.1 Unicode — Windows XP–11)
```
