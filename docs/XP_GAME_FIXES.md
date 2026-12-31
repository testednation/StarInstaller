# Windows XP & Retro PC Game Compatibility Drop-in Toolkit

Installed to `C:\Program Files\StarInstaller\XPGameFixes\` (or `C:\Program Files (x86)\...` on 32-bit systems).

Most tools in this directory are **per-game drop-ins**: copy the relevant DLL(s) next to the game's `.exe` instead of placing them globally in `System32`.

## Quick Reference

| # | Folder | Target API / Issue | What to Copy Into the Game Folder |
|---|--------|--------------------|-----------------------------------|
| 1 | `dgVoodoo2\` | 3dfx Glide 1–3, DirectDraw, Direct3D 1–9 | `3Dfx\x86\Glide*.dll` or `MS\x86\DDraw.dll`, `D3DImm.dll`, `D3D8.dll`, `D3D9.dll` + `dgVoodooCpl.exe` |
| 2 | `cnc-ddraw_DirectDraw\` | 2D DirectDraw (DX 1–7) — *C&C, Age of Empires, Fallout 1/2, Diablo* | `ddraw.dll`, `ddraw.ini`, `cnc-ddraw config.exe`, `Shaders\` |
| 3 | `D3D8to9_DirectX8\` | Direct3D 8 — *GTA III/VC, Mafia, Max Payne, Halo CE* | `d3d8.dll` (translates DX8 → DX9) |
| 4 | `D3DRM\` | Direct3D Retained Mode (DX 5/6) — *LEGO Island, Grim Fandango, Outlaws, Sonic R* | `d3drm.dll`, `d3dxof.dll` (also optionally installed system-wide) |
| 5 | `DSOAL_DirectSound3D_x86\` / `_x64\` | DirectSound3D & EAX 1.0–5.0 hardware audio | `dsound.dll`, `dsoal-aldrv.dll`, `alsoft.ini` |
| 6 | `CDDA_Audio_winmm\` | CD-ROM Redbook CDDA music (*Quake, Tomb Raider 1/2, Rayman 2*) | `winmm.dll`, `winmm.ini` + `Music\Track02.ogg`, `Track03.ogg`, … |
| 7 | `ASPI_CDAudio\` | Legacy ASPI CD-ROM SCSI access (FrogASPI) | `wnaspi32.dll` (+ `scsiserv32.exe` / `scsiserv64.exe` helper) |
| 8 | `SoundFont_Roland_SC55\` | Authentic 1990s General MIDI music | Point VirtualMIDISynth / OmniMIDI / BASSMIDI / DOSBox / ScummVM to `Roland_SC55.sf2` |
| 9 | `MSDOS_Player\` | Run 16-bit MS-DOS CLI tools inside `cmd.exe` / PowerShell | Added to `PATH` automatically: `msdos.exe mytool.exe [args]` |
| 10 | `GFWL_xliveless\` | Games for Windows - LIVE bypass (*Fallout 3, GTA IV, RE5, Batman AA*) | `xlive.dll` *(see `docs/IMPROVEMENTS.md` — currently ships Ultimate-ASI-Loader; replace with true `xliveless` in `v2026.4`)* |
| 11 | `DirectInput_to_XInput\` | Modern Xbox/PS controller mapping for legacy DirectInput games | `dinput8.dll` *(see `docs/IMPROVEMENTS.md` — currently ships Ultimate-ASI-Loader; replace with `XInputPlus` / `dinputto8` in `v2026.4`)* |
| 12 | *(System-wide)* SafeDiscShim | Retail CD games blocked by Windows 10/11 removal of `secdrv.sys` | Automatically installed via `sdbinst.exe -q SafeDiscShim.sdb` + `drvmgt.dll` |

## Ecosystem Auto-Discovery

Other Star* tools detect StarInstaller automatically:
- **[FastRedirect](https://github.com/testednation/fastredirect)** automatically locates `C:\Program Files\StarInstaller\WineVDM\otvdmw.exe` (for 16-bit Win16 delegation) and `C:\Program Files\StarInstaller\XPGameFixes\dgVoodoo2\` (for legacy DirectX/Glide diagnostics).
