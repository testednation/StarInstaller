================================================================================
WINDOWS XP & RETRO PC GAME COMPATIBILITY DROP-IN TOOLKIT
================================================================================

HOW TO FIX OLD GAMES ON WINDOWS 10 / 11:

1. 3DFX GLIDE & DIRECTX 1-9 HIGH-DEFINITION GRAPHICS (dgVoodoo 2):
   - For 3dfx Glide games (Tomb Raider, Diablo II, Unreal): Copy Glide.dll,
     Glide2x.dll, or Glide3x.dll from "dgVoodoo2\3Dfx\x86" into the game folder.
   - For DirectX 1-9 games: Copy DDraw.dll, D3DImm.dll, D3D8.dll, or D3D9.dll
     from "dgVoodoo2\MS\x86" into the game folder.
   - Run dgVoodooCpl.exe inside the game folder to set 4K resolution, MSAA,
     anisotropic filtering, and remove old resolution limits.

2. GAMES FOR WINDOWS - LIVE (GFWL) BYPASS (xliveless):
   - Games: Fallout 3, GTA IV (original), Resident Evil 5, Street Fighter IV,
     Dirt 2, Batman: Arkham Asylum (original), Section 8, etc.
   - Copy "xlive.dll" from "GFWL_xliveless" into the game directory next to
     the game .exe.
   - Permanently eliminates the broken GFWL sign-in prompt and restores local
     saving functionality.

3. MODERN CONTROLLER FIX (DirectInput to XInput):
   - Classic games that do not detect modern Xbox One / Series or PlayStation
     controllers through DirectInput.
   - Copy "dinput8.dll" from "DirectInput_to_XInput\x86" into the game folder.

4. DIRECTDRAW (DirectX 1 to 7) 2D GAMES (Age of Empires, C&C, Fallout 1/2, Diablo):
   - Copy the files from "cnc-ddraw_DirectDraw" directly into the game folder
     next to the main game .exe file. This enables high-FPS hardware rendering,
     windowed mode, and fixes black screen / color distortion bugs.

5. DIRECT3D 8 GAMES (GTA 3, Vice City, Mafia, Max Payne, Halo Custom Edition):
   - Copy "d3d8.dll" from "D3D8to9_DirectX8" into the game folder next to the game .exe.
   - Translates DirectX 8 into modern Direct3D 9, fixing stutter, 30 FPS locks,
     and enabling ReShade / high refresh rate displays.

6. 3D HARDWARE AUDIO & EAX RESTORATION (DirectSound 3D):
   - Copy "dsound.dll" and "dsoal-aldrv.dll" from "DSOAL_DirectSound3D_x86" (or x64)
     into the game folder.
   - Restores hardware 3D spatial surround sound and EAX 1.0 - 5.0 reverb
     through modern OpenAL Soft with headphone HRTF.

7. ROLAND SC-55 GENERAL MIDI SOUNDFONT:
   - File: "SoundFont_Roland_SC55\Roland_SC55.sf2"
   - Studio-grade Roland Sound Canvas soundfont. Point your MIDI synth (BASSMIDI,
     OmniMIDI, VirtualMIDISynth, DOSBox, or SCUMMVM) to this file for authentic
     90s soundtrack reproduction.

8. MS-DOS COMMAND-LINE APPLICATION PLAYER (msdos.exe):
   - Location: "MSDOS_Player\x64\msdos.exe" (or "x86\msdos.exe")
   - Runs 16-bit DOS executables directly inside modern Windows command prompts
     (cmd.exe and PowerShell) without starting a virtual machine.
   - Example: msdos.exe mytool.exe arg1 arg2

9. ASPI CD-AUDIO LAYER (wnaspi32.dll & FrogASPI SCSI bridge):
   - Games: Classic Windows 95/98/XP games that access CD-ROM Redbook audio via ASPI.
   - Copy "ASPI_CDAudio\wnaspi32.dll" next to your game executable.
   - Modern drop-in ASPI emulation layer that talks directly to optical and virtual
     drives on Windows 10 and Windows 11.

10. DIRECT3D RETAINED MODE (d3drm.dll & d3dxof.dll):
   - Games: 1990s DirectX 5/6 games (LEGO Island, Shadows of the Empire, Grim Fandango,
     Outlaws, Sonic R, etc.) that fail with "d3drm.dll was not found".
   - Copy "D3DRM\d3drm.dll" and "D3DRM\d3dxof.dll" directly into your game folder.

11. CD-ROM CDDA AUDIO EMULATOR (winmm.dll OGG wrapper):
   - Games: Classic games (Quake, Tomb Raider 1/2, Rayman 2, Carmageddon 2, Interstate '76)
     that played background music as raw CD-DA audio tracks.
   - Copy files from "CDDA_Audio_winmm" next to the game .exe and place your ripped
     audio tracks as "track02.ogg", "track03.ogg", etc. in a "music" folder.

12. SAFEDISC & SECUROM COMPATIBILITY SHIM (SafeDiscShim):
   - Fixes retail CD games blocked by Windows 10/11's removal of secdrv.sys.
   - Automatically registered system-wide during StarInstaller setup.

================================================================================
