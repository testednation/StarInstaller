# Changelog

## [2026.3] - 2026-12-02

Initial archived release mirrored from Google Drive (`StarInstaller_XP-11_AIO.exe`, 121.1 MiB compressed / 697.9 MiB uncompressed across 790 extracted payload entries).

### Included Components
- **Visual C++ AIO (1998–2022)** + MFC42 + UCRT (`x86` & `x64`)
- **Microsoft .NET Framework 4.8.1** Core CLR `v4.0.30319` + BCL + Compilers + `mscoree.dll` shim deployment
- **Microsoft Visual J# .NET 2.0** runtime & compiler (`vjc.exe`, `vjslib.dll`, `vjsc.dll`, `vjswfc.dll`)
- **MSXML 4.0 SP3** (`msxml4.dll`, `msxml4r.dll`)
- **Windows Script Host & VBScript** preservation guard (including Windows 11 24H2+ DISM FoD capability)
- **DirectX Complete Suite**: June 2010 End-User Runtimes (`D3DX9`/`10`/`11`, `XAudio2`, `XACT`, `XInput`, `X3DAudio`), DirectX 12 (Win10/11 Agility SDK + XP/Vista stubs), Managed DirectX 1.1/2.0, Direct3D Retained Mode (`d3drm.dll` + `d3dxof.dll`)
- **LAV Filters** (`x86` & `x64` DirectShow Splitters, Video & Audio decoders)
- **Windows XP & Retro Game Compatibility Suite**: DirectPlay DISM enabler, Indeo 3/4/5 codec entries, SafeDiscShim (`SafeDiscShim.sdb` + `drvmgt.dll`), and the 12-tool **XPGameFixes** drop-in toolkit (`dgVoodoo2`, `cnc-ddraw` + GLSL shaders, `d3d8to9`, `DSOAL`, `D3DRM`, `ogg-winmm`, `FrogASPI`, `MS-DOS Player`, `Roland SC-55` SoundFont, `GFWL`, `DirectInput-to-XInput`)
- **16-bit Legacy & MS-DOS Execution**: WineVDM / OTVDM (`NtVdm64` integration for 64-bit Windows) and native 32-bit NTVDM DISM enabler
- **WinHlp32** standalone `.hlp` viewer + `.hlp` association
- **3D & Game Runtimes**: OpenAL (`OpenAL32.dll`), Khronos Vulkan Loader (`vulkan-1.dll`), NVIDIA PhysX (`x86`/`x64`), Microsoft XNA Framework 4.0
- **Visual Basic 1.0–6.0** complete runtimes (`VBRUN100`–`msvbvm60.dll` + `MSCOMCTL.OCX`)
- **Legacy Web Media Players**: Ruffle (`x86` & `x64`), Adobe Flash Player 32 Standalone Projector, Shockwave Director Projector (`SPR.exe`) with `.swf`/`.dcr`/`.dir`/`.dxr` file associations
- **Online Add-ons**: Eclipse Temurin OpenJDK (8u392 on XP/Vista, 17.0.10 on Win7+), Python Portable (3.4.4 MSI on XP, 3.11.9 embeddable on Win7+), Microsoft Edge WebView2 Runtime (Win7 SP1–11)
