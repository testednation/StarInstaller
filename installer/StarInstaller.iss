; =============================================================================
; StarInstaller — Windows XP–11 All-In-One Runtime & Preservation Suite
; =============================================================================
; Reconstructed from StarInstaller_XP-11_AIO.exe (v2026.3, Inno Setup 5.6.0 u)
; Repository: https://github.com/testednation/StarInstaller
;
; Prerequisites to compile:
;   1. Download StarInstaller_XP-11_AIO.exe from GitHub Releases
;   2. Run: python3 scripts/extract_payloads.py StarInstaller_XP-11_AIO.exe
;   3. Compile: iscc installer\StarInstaller.iss
; =============================================================================

#define MyAppName      "StarInstaller"
#define MyAppVersion   "2026.3"
#define MyAppPublisher "StarInstaller Project"
#define MyAppURL       "https://github.com/testednation/StarInstaller"
#define PayloadDir     "..\payloads"

[Setup]
AppId={{9B7E3E56-47D8-4C2E-8E5A-61F7A4D59F01}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppName} {#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}
AppUpdatesURL={#MyAppURL}
DefaultDirName={pf}\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
PrivilegesRequired=admin
ArchitecturesInstallIn64BitMode=x64
Compression=lzma2/ultra64
SolidCompression=yes
OutputBaseFilename=StarInstaller_XP-11_AIO
OutputDir=..\Output
UninstallDisplayIcon={app}\FlashPlayer\flashplayer_32_sa.exe
WizardStyle=classic

[Languages]
Name: "default"; MessagesFile: "compiler:Default.isl"

[Types]
Name: "full";   Description: "Full Installation (Recommended - Complete Runtime & Preservation Suite)"
Name: "gaming"; Description: "Gaming & Retro Suite (VC++, DirectX 9-12, LAV Video Codecs, MSXML, Game Fixes, OpenAL, PhysX, XNA)"
Name: "dev";    Description: "Developer Suite (VC++, .NET 4.8.1, Visual J#, DirectX 12, WSH/VBScript, OpenJDK, Python, WebView2)"
Name: "custom"; Description: "Custom Component Selection"; Flags: iscustom

[Components]
Name: "vcredist";                 Description: "Microsoft Visual C++ Runtimes All-In-One (1998-2022 + MFC42 + UCRT)"; Types: full gaming dev custom
Name: "dotnet";                   Description: "Microsoft .NET Framework 4.8.1 (Decompiled Core CLR v4.0.30319 + BCL + Compilers)"; Types: full dev custom
Name: "vjsharp";                  Description: "Microsoft Visual J# .NET 2.0 Runtime (Legacy Java-to-.NET Engine & Libraries)"; Types: full dev custom
Name: "msxml";                    Description: "Microsoft XML Core Services 4.0 SP3 (Legacy XML Parser for Games & Software)"; Types: full gaming dev custom
Name: "vbscript";                 Description: "Windows Script Host & VBScript Engine Preservation (Windows 11 24H2+ Compatibility Guard)"; Types: full dev custom

Name: "directx";                  Description: "DirectX Complete Graphics Suite"; Types: full gaming dev custom
Name: "directx\dx9";              Description: "DirectX End-User Runtimes (June 2010 Complete D3DX9, D3DX10, D3DX11, XAudio, XInput)"; Types: full gaming dev custom
Name: "directx\dx12";             Description: "DirectX 12 Suite (Native Agility SDK on Win10/11, Custom Port on WinXP/Vista)"; Types: full gaming dev custom
Name: "directx\managed";          Description: "DirectX for Managed Code (.NET 1.1 / 2.0 Managed DirectX Assemblies)"; Types: full gaming dev custom
Name: "directx\d3drm";            Description: "Direct3D Retained Mode (d3drm.dll & d3dxof.dll - fixes 90s DirectX 5/6 games)"; Types: full gaming custom

Name: "lavfilters";               Description: "LAV Filters (DirectShow Audio/Video Splitters & Decoders - Fixes Broken In-Game Cutscenes)"; Types: full gaming custom

Name: "xpgamecompat";             Description: "Windows XP & Retro Game Compatibility Suite (Play XP/98 Games on Win 10/11)"; Types: full gaming custom
Name: "xpgamecompat\directplay";  Description: "DirectPlay Legacy Windows Feature (LAN & Multiplayer for classic 90s/2000s games)"; Types: full gaming custom
Name: "xpgamecompat\indeo";       Description: "Indeo Video 3/4/5 Codecs (Fixes FMV & video crashes in classic 90s/XP games)"; Types: full gaming custom
Name: "xpgamecompat\dropin";      Description: "Retro PC Game Drop-in Toolkit (dgVoodoo2, CDDA winmm, D3DRM, MS-DOS Player, ASPI, GFWL, Controller Bridge, cnc-ddraw, D3D8to9, DSOAL, SC-55 SoundFont)"; Types: full gaming custom
Name: "xpgamecompat\safedisc";    Description: "SafeDisc & SecuROM Compatibility Shim (SafeDiscShim - fixes blocked retail CD games without secdrv.sys)"; Types: full gaming custom

Name: "dos16bit";                 Description: "16-Bit Legacy App & MS-DOS Execution Suite (Run 16-bit Win16/DOS apps)"; Types: full gaming custom
Name: "dos16bit\winevdm";         Description: "WineVDM / OTVDM (Execute 16-bit Windows 3.1/95/98 apps & InstallShield on 64-bit Windows)"; Types: full gaming custom
Name: "dos16bit\ntvdm32";         Description: "Native NTVDM DOS Subsystem (Enable via DISM on 32-bit Windows 10 & 11)"; Types: full gaming custom

Name: "winhlp32";                 Description: "WinHlp32 Help Viewer (.HLP Help Documentation Restoration for Windows 10 & 11)"; Types: full gaming dev custom
Name: "openal";                   Description: "OpenAL 3D Audio Runtime (OpenAL32.dll for PC Games)"; Types: full gaming custom
Name: "vulkan";                   Description: "Vulkan Runtime Loader (Khronos vulkan-1.dll for modern 3D & emulators)"; Types: full gaming custom
Name: "physx";                    Description: "NVIDIA PhysX System Software & Physics Engine"; Types: full gaming custom
Name: "xna";                      Description: "Microsoft XNA Framework 4.0 (Indie PC Games Runtime)"; Types: full gaming custom

Name: "vb";                       Description: "Visual Basic Runtime Suite (VB 1.0 to VB 6.0 Complete Runtimes & Controls)"; Types: full gaming custom
Name: "vb\vb6";                   Description: "Visual Basic 6.0 Core Runtime & Controls (msvbvm60.dll + MSCOMCTL.OCX)"; Types: full gaming custom
Name: "vb\legacy";                Description: "Visual Basic 1.0 - 5.0 Legacy Runtimes (msvbvm50.dll, vb40032, vb40016, vbrun300, vbrun200, vbrun100)"; Types: full gaming custom

Name: "flash";                    Description: "Flash Player Standalone & Ruffle Modern Emulator"; Types: full gaming custom
Name: "flash\ruffle";             Description: "Ruffle Open-Source Flash Emulator (Desktop Player)"; Types: full gaming custom
Name: "flash\player32";           Description: "Adobe Flash Player 32 Standalone Projector"; Types: full gaming custom
Name: "flash\assoc";              Description: "Associate .SWF files with Flash Player & Ruffle"; Types: full gaming custom

Name: "shockwave";                Description: "Macromedia / Adobe Shockwave Director Standalone Projector"; Types: full gaming custom
Name: "shockwave\player";         Description: "Shockwave Director Projector (SPR Standalone Player)"; Types: full gaming custom
Name: "shockwave\assoc";          Description: "Associate .DCR, .DIR, and .DXR files with Shockwave Projector"; Types: full gaming custom

Name: "java";                     Description: "AdoptOpenJDK / Eclipse Temurin Java Runtime (Online Add-on)"; Types: full dev custom
Name: "python";                   Description: "Python Portable Runtime Environment (Online Add-on)"; Types: full dev custom
Name: "webview2";                 Description: "Microsoft Edge WebView2 Runtime (Windows 7 SP1 to 11) (Online Add-on)"; Types: full dev custom

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
; --- Temp 7-Zip extractor for Online Add-ons ---
Source: "{#PayloadDir}\tmp\7z\7z.dll"; DestDir: "{tmp}\7z"; Flags: dontcopy ignoreversion
Source: "{#PayloadDir}\tmp\7z\7z.exe"; DestDir: "{tmp}\7z"; Flags: dontcopy ignoreversion

; --- Visual C++ Runtimes (1998-2022 + MFC42 + UCRT) ---
Source: "{#PayloadDir}\sys_x86\concrt140.dll";              DestDir: "{sys}";      Components: vcredist; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\mfc42.dll";                  DestDir: "{sys}";      Components: vcredist; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\mfc42u.dll";                 DestDir: "{sys}";      Components: vcredist; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\msvcp*.dll";                 DestDir: "{sys}";      Components: vcredist; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\msvcr*.dll";                 DestDir: "{sys}";      Components: vcredist; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\ucrtbase.dll";               DestDir: "{sys}";      Components: vcredist; Check: not IsWin64; Flags: onlyifdoesntexist uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\vcamp*.dll";                 DestDir: "{sys}";      Components: vcredist; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\vccorlib*.dll";              DestDir: "{sys}";      Components: vcredist; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\vcomp*.dll";                 DestDir: "{sys}";      Components: vcredist; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\vcruntime*.dll";             DestDir: "{sys}";      Components: vcredist; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall

Source: "{#PayloadDir}\sys_x86\concrt140.dll";              DestDir: "{syswow64}"; Components: vcredist; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\mfc42.dll";                  DestDir: "{syswow64}"; Components: vcredist; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\mfc42u.dll";                 DestDir: "{syswow64}"; Components: vcredist; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\msvcp*.dll";                 DestDir: "{syswow64}"; Components: vcredist; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\msvcr*.dll";                 DestDir: "{syswow64}"; Components: vcredist; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\ucrtbase.dll";               DestDir: "{syswow64}"; Components: vcredist; Check: IsWin64; Flags: onlyifdoesntexist uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\vcamp*.dll";                 DestDir: "{syswow64}"; Components: vcredist; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\vccorlib*.dll";              DestDir: "{syswow64}"; Components: vcredist; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\vcomp*.dll";                 DestDir: "{syswow64}"; Components: vcredist; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\vcruntime*.dll";             DestDir: "{syswow64}"; Components: vcredist; Check: IsWin64; Flags: ignoreversion uninsneveruninstall

Source: "{#PayloadDir}\sys_x64\concrt140.dll";              DestDir: "{sys}";      Components: vcredist; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x64\mfc42.dll";                  DestDir: "{sys}";      Components: vcredist; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x64\mfc42u.dll";                 DestDir: "{sys}";      Components: vcredist; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x64\msvcp*.dll";                 DestDir: "{sys}";      Components: vcredist; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x64\msvcr*.dll";                 DestDir: "{sys}";      Components: vcredist; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x64\ucrtbase.dll";               DestDir: "{sys}";      Components: vcredist; Check: IsWin64; Flags: onlyifdoesntexist uninsneveruninstall
Source: "{#PayloadDir}\sys_x64\vcamp*.dll";                 DestDir: "{sys}";      Components: vcredist; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x64\vccorlib*.dll";              DestDir: "{sys}";      Components: vcredist; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x64\vcomp*.dll";                 DestDir: "{sys}";      Components: vcredist; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x64\vcruntime*.dll";             DestDir: "{sys}";      Components: vcredist; Check: IsWin64; Flags: ignoreversion uninsneveruninstall

; --- DirectX June 2010 End-User Runtimes ---
Source: "{#PayloadDir}\sys_x86\d3dx*.dll";                  DestDir: "{sys}";      Components: directx\dx9; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\x3daudio*.dll";              DestDir: "{sys}";      Components: directx\dx9; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\xactengine*.dll";            DestDir: "{sys}";      Components: directx\dx9; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\XAudio2_*.dll";              DestDir: "{sys}";      Components: directx\dx9; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\xinput*.dll";                DestDir: "{sys}";      Components: directx\dx9; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall

Source: "{#PayloadDir}\sys_x86\d3dx*.dll";                  DestDir: "{syswow64}"; Components: directx\dx9; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\x3daudio*.dll";              DestDir: "{syswow64}"; Components: directx\dx9; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\xactengine*.dll";            DestDir: "{syswow64}"; Components: directx\dx9; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\XAudio2_*.dll";              DestDir: "{syswow64}"; Components: directx\dx9; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\xinput*.dll";                DestDir: "{syswow64}"; Components: directx\dx9; Check: IsWin64; Flags: ignoreversion uninsneveruninstall

Source: "{#PayloadDir}\sys_x64\d3dx*.dll";                  DestDir: "{sys}";      Components: directx\dx9; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x64\x3daudio*.dll";              DestDir: "{sys}";      Components: directx\dx9; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x64\xactengine*.dll";            DestDir: "{sys}";      Components: directx\dx9; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x64\XAudio2_*.dll";              DestDir: "{sys}";      Components: directx\dx9; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x64\xinput*.dll";                DestDir: "{sys}";      Components: directx\dx9; Check: IsWin64; Flags: ignoreversion uninsneveruninstall

; --- DirectX for Managed Code ---
Source: "{#PayloadDir}\win\Microsoft.NET\DirectX for Managed Code\*"; DestDir: "{win}\Microsoft.NET\DirectX for Managed Code"; Components: directx\managed; Flags: recursesubdirs createallsubdirs ignoreversion
Source: "{#PayloadDir}\sys_x86\microsoft.directx*.dll";     DestDir: "{sys}";      Components: directx\managed; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\microsoft.directx*.dll";     DestDir: "{syswow64}"; Components: directx\managed; Check: IsWin64; Flags: ignoreversion uninsneveruninstall

; --- Direct3D Retained Mode (d3drm.dll & d3dxof.dll) ---
Source: "{#PayloadDir}\app\XPGameFixes\D3DRM\d3drm.dll";    DestDir: "{sys}";      Components: directx\d3drm; Check: not IsWin64; Flags: onlyifdoesntexist uninsneveruninstall
Source: "{#PayloadDir}\app\XPGameFixes\D3DRM\d3dxof.dll";   DestDir: "{sys}";      Components: directx\d3drm; Check: not IsWin64; Flags: onlyifdoesntexist uninsneveruninstall
Source: "{#PayloadDir}\app\XPGameFixes\D3DRM\d3drm.dll";    DestDir: "{syswow64}"; Components: directx\d3drm; Check: IsWin64; Flags: onlyifdoesntexist uninsneveruninstall
Source: "{#PayloadDir}\app\XPGameFixes\D3DRM\d3dxof.dll";   DestDir: "{syswow64}"; Components: directx\d3drm; Check: IsWin64; Flags: onlyifdoesntexist uninsneveruninstall

; --- DirectX 12 Suite (Win10/11 Agility SDK & XP/Vista Shims) ---
Source: "{#PayloadDir}\app\DirectX12\Win10_x86\*";          DestDir: "{sys}";      Components: directx\dx12; Check: IsWindows10Or11 and (not IsWin64); Flags: onlyifdoesntexist uninsneveruninstall
Source: "{#PayloadDir}\app\DirectX12\Win10_x86\*";          DestDir: "{syswow64}"; Components: directx\dx12; Check: IsWindows10Or11 and IsWin64; Flags: onlyifdoesntexist uninsneveruninstall
Source: "{#PayloadDir}\app\DirectX12\Win10_x64\*";          DestDir: "{sys}";      Components: directx\dx12; Check: IsWindows10Or11 and IsWin64; Flags: onlyifdoesntexist uninsneveruninstall
Source: "{#PayloadDir}\app\DirectX12\WinXP_x86\*";          DestDir: "{sys}";      Components: directx\dx12; Check: (not IsWindows10Or11) and (not IsWin64); Flags: onlyifdoesntexist uninsneveruninstall
Source: "{#PayloadDir}\app\DirectX12\WinXP_x86\*";          DestDir: "{syswow64}"; Components: directx\dx12; Check: (not IsWindows10Or11) and IsWin64; Flags: onlyifdoesntexist uninsneveruninstall
Source: "{#PayloadDir}\app\DirectX12\WinXP_x64\*";          DestDir: "{sys}";      Components: directx\dx12; Check: (not IsWindows10Or11) and IsWin64; Flags: onlyifdoesntexist uninsneveruninstall
Source: "{#PayloadDir}\app\DirectX12\*";                    DestDir: "{app}\DirectX12"; Components: directx\dx12; Flags: recursesubdirs createallsubdirs ignoreversion

; --- .NET Framework 4.8.1 Core CLR + Compilers ---
Source: "{#PayloadDir}\win\Microsoft.NET\Framework\v4.0.30319\*";   DestDir: "{win}\Microsoft.NET\Framework\v4.0.30319";   Components: dotnet; Check: not IsWindows10Or11; Flags: recursesubdirs createallsubdirs onlyifdoesntexist uninsneveruninstall
Source: "{#PayloadDir}\win\Microsoft.NET\Framework64\v4.0.30319\*"; DestDir: "{win}\Microsoft.NET\Framework64\v4.0.30319"; Components: dotnet; Check: IsWin64 and (not IsWindows10Or11); Flags: recursesubdirs createallsubdirs onlyifdoesntexist uninsneveruninstall
Source: "{#PayloadDir}\tmp\mscoree_x86.dll";                        DestDir: "{tmp}"; Components: dotnet; Flags: ignoreversion deleteafterinstall
Source: "{#PayloadDir}\tmp\mscoree_x64.dll";                        DestDir: "{tmp}"; Components: dotnet; Check: IsWin64; Flags: ignoreversion deleteafterinstall

; --- Visual J# .NET 2.0 ---
Source: "{#PayloadDir}\win\Microsoft.NET\Framework\v2.0.50727\*"; DestDir: "{win}\Microsoft.NET\Framework\v2.0.50727"; Components: vjsharp; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\vjslib.dll";                 DestDir: "{sys}";      Components: vjsharp; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\vjslib.dll";                 DestDir: "{syswow64}"; Components: vjsharp; Check: IsWin64; Flags: ignoreversion uninsneveruninstall

; --- MSXML 4.0 SP3 ---
Source: "{#PayloadDir}\sys_x86\msxml4.dll";                 DestDir: "{sys}";      Components: msxml; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\msxml4r.dll";                DestDir: "{sys}";      Components: msxml; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\msxml4.dll";                 DestDir: "{syswow64}"; Components: msxml; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\msxml4r.dll";                DestDir: "{syswow64}"; Components: msxml; Check: IsWin64; Flags: ignoreversion uninsneveruninstall

; --- LAV Filters (DirectShow x86 & x64) ---
Source: "{#PayloadDir}\app\LAVFilters\x86\*";               DestDir: "{app}\LAVFilters\x86"; Components: lavfilters; Flags: ignoreversion
Source: "{#PayloadDir}\app\LAVFilters\x64\*";               DestDir: "{app}\LAVFilters\x64"; Components: lavfilters; Check: IsWin64; Flags: ignoreversion

; --- Indeo Video 3/4/5 Codecs ---
Source: "{#PayloadDir}\sys_x86\ir32_32.dll";                DestDir: "{sys}";      Components: xpgamecompat\indeo; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\ir41_qc.dll";                DestDir: "{sys}";      Components: xpgamecompat\indeo; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\ir50_32.dll";                DestDir: "{sys}";      Components: xpgamecompat\indeo; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\ir32_32.dll";                DestDir: "{syswow64}"; Components: xpgamecompat\indeo; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\ir41_qc.dll";                DestDir: "{syswow64}"; Components: xpgamecompat\indeo; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\ir50_32.dll";                DestDir: "{syswow64}"; Components: xpgamecompat\indeo; Check: IsWin64; Flags: ignoreversion uninsneveruninstall

; --- XP & Retro Game Drop-in Toolkit ---
Source: "{#PayloadDir}\app\XPGameFixes\*";                  DestDir: "{app}\XPGameFixes"; Components: xpgamecompat\dropin; Flags: recursesubdirs createallsubdirs ignoreversion

; --- SafeDisc & SecuROM Shim ---
Source: "{#PayloadDir}\sys_x86\drvmgt.dll";                 DestDir: "{sys}";      Components: xpgamecompat\safedisc; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\drvmgt.dll";                 DestDir: "{syswow64}"; Components: xpgamecompat\safedisc; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\tmp\SafeDiscShim.sdb";               DestDir: "{tmp}";      Components: xpgamecompat\safedisc; Flags: ignoreversion deleteafterinstall

; --- WineVDM / OTVDM (16-bit Win16 on 64-bit Windows) ---
Source: "{#PayloadDir}\app\WineVDM\*";                      DestDir: "{app}\WineVDM"; Components: dos16bit\winevdm; Check: IsWin64; Flags: recursesubdirs createallsubdirs ignoreversion

; --- WinHlp32 Standalone Help Viewer ---
Source: "{#PayloadDir}\app\WinHlp32\*";                     DestDir: "{app}\WinHlp32"; Components: winhlp32; Flags: ignoreversion

; --- OpenAL 3D Audio ---
Source: "{#PayloadDir}\sys_x86\OpenAL32.dll";               DestDir: "{sys}";      Components: openal; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\OpenAL32.dll";               DestDir: "{syswow64}"; Components: openal; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x64\OpenAL32.dll";               DestDir: "{sys}";      Components: openal; Check: IsWin64; Flags: ignoreversion uninsneveruninstall

; --- Khronos Vulkan Loader ---
Source: "{#PayloadDir}\sys_x86\vulkan-1.dll";               DestDir: "{sys}";      Components: vulkan; Check: not IsWin64; Flags: onlyifdoesntexist uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\vulkan-1.dll";               DestDir: "{syswow64}"; Components: vulkan; Check: IsWin64; Flags: onlyifdoesntexist uninsneveruninstall
Source: "{#PayloadDir}\sys_x64\vulkan-1.dll";               DestDir: "{sys}";      Components: vulkan; Check: IsWin64; Flags: onlyifdoesntexist uninsneveruninstall

; --- NVIDIA PhysX ---
Source: "{#PayloadDir}\sys_x86\cudart32_65.dll";            DestDir: "{sys}";      Components: physx; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\PhysXDevice.dll";            DestDir: "{sys}";      Components: physx; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\PhysXLoader.dll";            DestDir: "{sys}";      Components: physx; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\PhysXUpdateLoader.dll";      DestDir: "{sys}";      Components: physx; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\cudart32_65.dll";            DestDir: "{syswow64}"; Components: physx; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\PhysXDevice.dll";            DestDir: "{syswow64}"; Components: physx; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\PhysXLoader.dll";            DestDir: "{syswow64}"; Components: physx; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\PhysXUpdateLoader.dll";      DestDir: "{syswow64}"; Components: physx; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x64\cudart64_65.dll";            DestDir: "{sys}";      Components: physx; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x64\PhysXDevice64.dll";          DestDir: "{sys}";      Components: physx; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x64\PhysXLoader64.dll";          DestDir: "{sys}";      Components: physx; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x64\PhysXUpdateLoader64.dll";    DestDir: "{sys}";      Components: physx; Check: IsWin64; Flags: ignoreversion uninsneveruninstall

; --- Microsoft XNA Framework 4.0 ---
Source: "{#PayloadDir}\cf\Microsoft Shared\XNA\Framework\v4.0\*"; DestDir: "{cf}\Microsoft Shared\XNA\Framework\v4.0"; Components: xna; Flags: ignoreversion
Source: "{#PayloadDir}\sys_x86\XnaNative.dll";              DestDir: "{sys}";      Components: xna; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\XnaNative.dll";              DestDir: "{syswow64}"; Components: xna; Check: IsWin64; Flags: ignoreversion uninsneveruninstall

; --- Visual Basic 1.0 - 6.0 Runtimes ---
Source: "{#PayloadDir}\sys_x86\msvbvm60.dll";               DestDir: "{sys}";      Components: vb\vb6; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\msvbvm60.dll";               DestDir: "{syswow64}"; Components: vb\vb6; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\MSCOMCTL.OCX";               DestDir: "{sys}";      Components: vb\vb6; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\MSCOMCTL.OCX";               DestDir: "{syswow64}"; Components: vb\vb6; Check: IsWin64; Flags: ignoreversion uninsneveruninstall

Source: "{#PayloadDir}\sys_x86\MSVBVM50.DLL";               DestDir: "{sys}";      Components: vb\legacy; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\MSVBVM50.DLL";               DestDir: "{syswow64}"; Components: vb\legacy; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\Vb40032.dll";                DestDir: "{sys}";      Components: vb\legacy; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\Vb40032.dll";                DestDir: "{syswow64}"; Components: vb\legacy; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\Vb40016.dll";                DestDir: "{sys}";      Components: vb\legacy; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\Vb40016.dll";                DestDir: "{syswow64}"; Components: vb\legacy; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\Vbrun300.dll";               DestDir: "{sys}";      Components: vb\legacy; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\Vbrun300.dll";               DestDir: "{syswow64}"; Components: vb\legacy; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\VBRUN200.DLL";               DestDir: "{sys}";      Components: vb\legacy; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\VBRUN200.DLL";               DestDir: "{syswow64}"; Components: vb\legacy; Check: IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\VBRUN100.DLL";               DestDir: "{sys}";      Components: vb\legacy; Check: not IsWin64; Flags: ignoreversion uninsneveruninstall
Source: "{#PayloadDir}\sys_x86\VBRUN100.DLL";               DestDir: "{syswow64}"; Components: vb\legacy; Check: IsWin64; Flags: ignoreversion uninsneveruninstall

; --- Flash Player 32, Ruffle, and Shockwave Director ---
Source: "{#PayloadDir}\app\FlashPlayer\flashplayer_32_sa.exe"; DestDir: "{app}\FlashPlayer"; Components: flash\player32; Flags: ignoreversion
Source: "{#PayloadDir}\app\Ruffle\LICENSE.md";                 DestDir: "{app}\Ruffle";      Components: flash\ruffle; Flags: ignoreversion
Source: "{#PayloadDir}\app\Ruffle\README.md";                  DestDir: "{app}\Ruffle";      Components: flash\ruffle; Flags: ignoreversion
Source: "{#PayloadDir}\app\Ruffle\ruffle.exe$0"; DestName: "ruffle.exe"; DestDir: "{app}\Ruffle"; Components: flash\ruffle; Check: not IsWin64; Flags: ignoreversion
Source: "{#PayloadDir}\app\Ruffle\ruffle.exe";   DestName: "ruffle.exe"; DestDir: "{app}\Ruffle"; Components: flash\ruffle; Check: IsWin64; Flags: ignoreversion
Source: "{#PayloadDir}\app\Shockwave\*";                       DestDir: "{app}\Shockwave";   Components: shockwave\player; Flags: ignoreversion

[Icons]
Name: "{group}\Ruffle Flash Player";              Filename: "{app}\Ruffle\ruffle.exe";                   Components: flash\ruffle
Name: "{group}\Adobe Flash Player 32";            Filename: "{app}\FlashPlayer\flashplayer_32_sa.exe";   Components: flash\player32
Name: "{group}\Shockwave Director Player";        Filename: "{app}\Shockwave\SPR.exe";                   Components: shockwave\player
Name: "{group}\XP & Retro Game Compatibility Kit"; Filename: "{app}\XPGameFixes";                        Components: xpgamecompat\dropin
Name: "{group}\WineVDM 16-bit Launcher";          Filename: "{app}\WineVDM\otvdmw.exe";                  Components: dos16bit\winevdm; Check: IsWin64
Name: "{group}\WinHlp32 Help Viewer";             Filename: "{app}\WinHlp32\winhlp32.exe";               Components: winhlp32
Name: "{group}\MS-DOS Player Console";            Filename: "{cmd}"; Parameters: "/K ""cd /d ""{app}\XPGameFixes\MSDOS_Player"""""; Components: xpgamecompat\dropin
Name: "{group}\LAV Video & Audio Filters";        Filename: "{app}\LAVFilters";                          Components: lavfilters

Name: "{commondesktop}\Ruffle Flash Player";      Filename: "{app}\Ruffle\ruffle.exe";                   Components: flash\ruffle;     Tasks: desktopicon
Name: "{commondesktop}\Adobe Flash Player 32";    Filename: "{app}\FlashPlayer\flashplayer_32_sa.exe";   Components: flash\player32;   Tasks: desktopicon
Name: "{commondesktop}\Shockwave Director Player"; Filename: "{app}\Shockwave\SPR.exe";                  Components: shockwave\player; Tasks: desktopicon

[Registry]
; --- .SWF File Associations (Flash Player 32 + Ruffle Context Entry) ---
Root: HKCR; Subkey: ".swf"; ValueType: string; ValueName: ""; ValueData: "ShockwaveFlash.FlashPlayer"; Components: flash\assoc; Flags: uninsdeletevalue
Root: HKCR; Subkey: "ShockwaveFlash.FlashPlayer"; ValueType: string; ValueName: ""; ValueData: "Shockwave Flash Movie"; Components: flash\assoc; Flags: uninsdeletekey
Root: HKCR; Subkey: "ShockwaveFlash.FlashPlayer\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\FlashPlayer\flashplayer_32_sa.exe,0"; Components: flash\assoc
Root: HKCR; Subkey: "ShockwaveFlash.FlashPlayer\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\FlashPlayer\flashplayer_32_sa.exe"" ""%1"""; Components: flash\assoc
Root: HKCR; Subkey: "ShockwaveFlash.FlashPlayer\shell\open_ruffle"; ValueType: string; ValueName: ""; ValueData: "Play with Ruffle Emulator"; Components: flash\assoc
Root: HKCR; Subkey: "ShockwaveFlash.FlashPlayer\shell\open_ruffle\command"; ValueType: string; ValueName: ""; ValueData: """{app}\Ruffle\ruffle.exe"" ""%1"""; Components: flash\assoc

; --- WineVDM / OTVDM NtVdm64 Integration (64-bit Windows) ---
Root: HKLM; Subkey: "SOFTWARE\Microsoft\Windows NT\CurrentVersion\NtVdm64\0OTVDM"; ValueType: string; ValueName: "CommandLine"; ValueData: " --ntvdm64: ""%m"" --ntvdm64-args: %c"; Components: dos16bit\winevdm; Check: IsWin64; Flags: uninsdeletekey
Root: HKLM; Subkey: "SOFTWARE\Microsoft\Windows NT\CurrentVersion\NtVdm64\0OTVDM"; ValueType: string; ValueName: "InternalName"; ValueData: "*"; Components: dos16bit\winevdm; Check: IsWin64
Root: HKLM; Subkey: "SOFTWARE\Microsoft\Windows NT\CurrentVersion\NtVdm64\0OTVDM"; ValueType: string; ValueName: "ProductName"; ValueData: "*"; Components: dos16bit\winevdm; Check: IsWin64
Root: HKLM; Subkey: "SOFTWARE\Microsoft\Windows NT\CurrentVersion\NtVdm64\0OTVDM"; ValueType: string; ValueName: "ProductVersion"; ValueData: "*"; Components: dos16bit\winevdm; Check: IsWin64
Root: HKLM; Subkey: "SOFTWARE\Microsoft\Windows NT\CurrentVersion\NtVdm64\0OTVDM"; ValueType: string; ValueName: "MappedExeName"; ValueData: "{app}\WineVDM\otvdmw.exe"; Components: dos16bit\winevdm; Check: IsWin64

Root: HKLM; Subkey: "SOFTWARE\WOW6432Node\Microsoft\Windows NT\CurrentVersion\NtVdm64\0OTVDM"; ValueType: string; ValueName: "CommandLine"; ValueData: " --ntvdm64: ""%m"" --ntvdm64-args: %c"; Components: dos16bit\winevdm; Check: IsWin64; Flags: uninsdeletekey
Root: HKLM; Subkey: "SOFTWARE\WOW6432Node\Microsoft\Windows NT\CurrentVersion\NtVdm64\0OTVDM"; ValueType: string; ValueName: "InternalName"; ValueData: "*"; Components: dos16bit\winevdm; Check: IsWin64
Root: HKLM; Subkey: "SOFTWARE\WOW6432Node\Microsoft\Windows NT\CurrentVersion\NtVdm64\0OTVDM"; ValueType: string; ValueName: "ProductName"; ValueData: "*"; Components: dos16bit\winevdm; Check: IsWin64
Root: HKLM; Subkey: "SOFTWARE\WOW6432Node\Microsoft\Windows NT\CurrentVersion\NtVdm64\0OTVDM"; ValueType: string; ValueName: "ProductVersion"; ValueData: "*"; Components: dos16bit\winevdm; Check: IsWin64
Root: HKLM; Subkey: "SOFTWARE\WOW6432Node\Microsoft\Windows NT\CurrentVersion\NtVdm64\0OTVDM"; ValueType: string; ValueName: "MappedExeName"; ValueData: "{app}\WineVDM\otvdmw.exe"; Components: dos16bit\winevdm; Check: IsWin64

; --- WinHlp32 .HLP File Association ---
Root: HKCR; Subkey: ".hlp"; ValueType: string; ValueName: ""; ValueData: "hlpfile"; Components: winhlp32
Root: HKCR; Subkey: "hlpfile"; ValueType: string; ValueName: ""; ValueData: "Windows Help File"; Components: winhlp32
Root: HKCR; Subkey: "hlpfile\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\WinHlp32\winhlp32.exe,0"; Components: winhlp32
Root: HKCR; Subkey: "hlpfile\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\WinHlp32\winhlp32.exe"" ""%1"""; Components: winhlp32

; --- SafeDiscShim Compatibility Layer ---
Root: HKLM; Subkey: "SYSTEM\CurrentControlSet\Control\Session Manager\Environment"; ValueType: string; ValueName: "__COMPAT_LAYER"; ValueData: "RedirectDrvMgt"; Components: xpgamecompat\safedisc

; --- Shockwave Director File Associations ---
Root: HKCR; Subkey: ".dcr"; ValueType: string; ValueName: ""; ValueData: "Shockwave.DirectorMovie"; Components: shockwave\assoc; Flags: uninsdeletevalue
Root: HKCR; Subkey: ".dir"; ValueType: string; ValueName: ""; ValueData: "Shockwave.DirectorMovie"; Components: shockwave\assoc; Flags: uninsdeletevalue
Root: HKCR; Subkey: ".dxr"; ValueType: string; ValueName: ""; ValueData: "Shockwave.DirectorMovie"; Components: shockwave\assoc; Flags: uninsdeletevalue
Root: HKCR; Subkey: "Shockwave.DirectorMovie"; ValueType: string; ValueName: ""; ValueData: "Shockwave Director Movie"; Components: shockwave\assoc; Flags: uninsdeletekey
Root: HKCR; Subkey: "Shockwave.DirectorMovie\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\Shockwave\SPR.exe,0"; Components: shockwave\assoc
Root: HKCR; Subkey: "Shockwave.DirectorMovie\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\Shockwave\SPR.exe"" ""%1"""; Components: shockwave\assoc

; --- Windows Script Host & Runtime Detection Keys ---
Root: HKLM; Subkey: "SOFTWARE\Microsoft\Windows Script Host\Settings"; ValueType: dword; ValueName: "Enabled"; ValueData: "1"; Components: vbscript
Root: HKLM; Subkey: "SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\X86"; ValueType: dword; ValueName: "Installed"; ValueData: "1"; Components: vcredist
Root: HKLM; Subkey: "SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\X64"; ValueType: dword; ValueName: "Installed"; ValueData: "1"; Components: vcredist; Check: IsWin64
Root: HKLM; Subkey: "SOFTWARE\Microsoft\DirectX"; ValueType: binary; ValueName: "InstalledVersion"; ValueData: "00 00 00 09 00 00 00 00"; Components: directx\dx9
Root: HKLM; Subkey: "SOFTWARE\Microsoft\XNA\Framework\v4.0"; ValueType: dword; ValueName: "Installed"; ValueData: "1"; Components: xna

; --- Indeo Video 3/4/5 Codec Registration ---
Root: HKLM; Subkey: "SOFTWARE\Microsoft\Windows NT\CurrentVersion\Drivers32"; ValueType: string; ValueName: "VIDC.IV31"; ValueData: "ir32_32.dll"; Components: xpgamecompat\indeo; Check: not IsWin64
Root: HKLM; Subkey: "SOFTWARE\Microsoft\Windows NT\CurrentVersion\Drivers32"; ValueType: string; ValueName: "VIDC.IV32"; ValueData: "ir32_32.dll"; Components: xpgamecompat\indeo; Check: not IsWin64
Root: HKLM; Subkey: "SOFTWARE\Microsoft\Windows NT\CurrentVersion\Drivers32"; ValueType: string; ValueName: "VIDC.IV41"; ValueData: "ir41_qc.dll"; Components: xpgamecompat\indeo; Check: not IsWin64
Root: HKLM; Subkey: "SOFTWARE\Microsoft\Windows NT\CurrentVersion\Drivers32"; ValueType: string; ValueName: "VIDC.IV50"; ValueData: "ir50_32.dll"; Components: xpgamecompat\indeo; Check: not IsWin64

Root: HKLM; Subkey: "SOFTWARE\WOW6432Node\Microsoft\Windows NT\CurrentVersion\Drivers32"; ValueType: string; ValueName: "VIDC.IV31"; ValueData: "ir32_32.dll"; Components: xpgamecompat\indeo; Check: IsWin64
Root: HKLM; Subkey: "SOFTWARE\WOW6432Node\Microsoft\Windows NT\CurrentVersion\Drivers32"; ValueType: string; ValueName: "VIDC.IV32"; ValueData: "ir32_32.dll"; Components: xpgamecompat\indeo; Check: IsWin64
Root: HKLM; Subkey: "SOFTWARE\WOW6432Node\Microsoft\Windows NT\CurrentVersion\Drivers32"; ValueType: string; ValueName: "VIDC.IV41"; ValueData: "ir41_qc.dll"; Components: xpgamecompat\indeo; Check: IsWin64
Root: HKLM; Subkey: "SOFTWARE\WOW6432Node\Microsoft\Windows NT\CurrentVersion\Drivers32"; ValueType: string; ValueName: "VIDC.IV50"; ValueData: "ir50_32.dll"; Components: xpgamecompat\indeo; Check: IsWin64

; --- .NET Framework 4.8.1 Registration (Pre-Windows 10) ---
Root: HKLM; Subkey: "SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full";   ValueType: dword;  ValueName: "Install";       ValueData: "1";          Components: dotnet; Check: not IsWindows10Or11
Root: HKLM; Subkey: "SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full";   ValueType: string; ValueName: "Version";       ValueData: "4.8.09032";  Components: dotnet; Check: not IsWindows10Or11
Root: HKLM; Subkey: "SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full";   ValueType: dword;  ValueName: "Release";       ValueData: "$82348";     Components: dotnet; Check: not IsWindows10Or11
Root: HKLM; Subkey: "SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full";   ValueType: string; ValueName: "TargetVersion"; ValueData: "4.0.0";      Components: dotnet; Check: not IsWindows10Or11
Root: HKLM; Subkey: "SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Client"; ValueType: dword;  ValueName: "Install";       ValueData: "1";          Components: dotnet; Check: not IsWindows10Or11
Root: HKLM; Subkey: "SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Client"; ValueType: string; ValueName: "Version";       ValueData: "4.8.09032";  Components: dotnet; Check: not IsWindows10Or11
Root: HKLM; Subkey: "SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Client"; ValueType: dword;  ValueName: "Release";       ValueData: "$82348";     Components: dotnet; Check: not IsWindows10Or11
Root: HKLM; Subkey: "SOFTWARE\Microsoft\.NETFramework";                     ValueType: string; ValueName: "InstallRoot";   ValueData: "{win}\Microsoft.NET\Framework\"; Components: dotnet; Check: not IsWindows10Or11

Root: HKLM; Subkey: "SOFTWARE\WOW6432Node\Microsoft\NET Framework Setup\NDP\v4\Full";   ValueType: dword;  ValueName: "Install"; ValueData: "1";         Components: dotnet; Check: IsWin64 and (not IsWindows10Or11)
Root: HKLM; Subkey: "SOFTWARE\WOW6432Node\Microsoft\NET Framework Setup\NDP\v4\Full";   ValueType: string; ValueName: "Version"; ValueData: "4.8.09032"; Components: dotnet; Check: IsWin64 and (not IsWindows10Or11)
Root: HKLM; Subkey: "SOFTWARE\WOW6432Node\Microsoft\NET Framework Setup\NDP\v4\Full";   ValueType: dword;  ValueName: "Release"; ValueData: "$82348";    Components: dotnet; Check: IsWin64 and (not IsWindows10Or11)
Root: HKLM; Subkey: "SOFTWARE\WOW6432Node\Microsoft\NET Framework Setup\NDP\v4\Client"; ValueType: dword;  ValueName: "Install"; ValueData: "1";         Components: dotnet; Check: IsWin64 and (not IsWindows10Or11)
Root: HKLM; Subkey: "SOFTWARE\WOW6432Node\Microsoft\NET Framework Setup\NDP\v4\Client"; ValueType: string; ValueName: "Version"; ValueData: "4.8.09032"; Components: dotnet; Check: IsWin64 and (not IsWindows10Or11)
Root: HKLM; Subkey: "SOFTWARE\WOW6432Node\Microsoft\NET Framework Setup\NDP\v4\Client"; ValueType: dword;  ValueName: "Release"; ValueData: "$82348";    Components: dotnet; Check: IsWin64 and (not IsWindows10Or11)

[Run]
; --- Visual Basic COM Registration ---
Filename: "{sys}\regsvr32.exe"; Parameters: "/s ""{sys}\MSCOMCTL.OCX""";      StatusMsg: "Registering Visual Basic controls...";      Components: vb\vb6;    Check: not IsWin64; Flags: runhidden
Filename: "{sys}\regsvr32.exe"; Parameters: "/s ""{syswow64}\MSCOMCTL.OCX"""; StatusMsg: "Registering Visual Basic controls...";      Components: vb\vb6;    Check: IsWin64;     Flags: runhidden
Filename: "{sys}\regsvr32.exe"; Parameters: "/s ""{sys}\msvbvm50.dll""";      StatusMsg: "Registering Visual Basic 5.0 runtime...";   Components: vb\legacy; Check: not IsWin64; Flags: runhidden
Filename: "{sys}\regsvr32.exe"; Parameters: "/s ""{syswow64}\msvbvm50.dll"""; StatusMsg: "Registering Visual Basic 5.0 runtime...";   Components: vb\legacy; Check: IsWin64;     Flags: runhidden

; --- SafeDiscShim SDB Registration ---
Filename: "sdbinst.exe"; Parameters: "-q ""{tmp}\SafeDiscShim.sdb"""; StatusMsg: "Installing SafeDisc compatibility database..."; Components: xpgamecompat\safedisc; Flags: runhidden

; --- MSXML 4.0 COM Registration ---
Filename: "{sys}\regsvr32.exe"; Parameters: "/s ""{sys}\msxml4.dll""";      StatusMsg: "Registering MSXML 4.0 Core Services..."; Components: msxml; Check: not IsWin64; Flags: runhidden
Filename: "{sys}\regsvr32.exe"; Parameters: "/s ""{syswow64}\msxml4.dll"""; StatusMsg: "Registering MSXML 4.0 Core Services..."; Components: msxml; Check: IsWin64;     Flags: runhidden

; --- LAV Filters DirectShow Registration ---
Filename: "{sys}\regsvr32.exe"; Parameters: "/s ""{app}\LAVFilters\x86\LAVSplitter.ax"""; StatusMsg: "Registering LAV Video & Audio splitters..."; Components: lavfilters; Flags: runhidden
Filename: "{sys}\regsvr32.exe"; Parameters: "/s ""{app}\LAVFilters\x86\LAVAudio.ax""";    StatusMsg: "Registering LAV Video & Audio decoders...";  Components: lavfilters; Flags: runhidden
Filename: "{sys}\regsvr32.exe"; Parameters: "/s ""{app}\LAVFilters\x86\LAVVideo.ax""";    StatusMsg: "Registering LAV Video & Audio decoders...";  Components: lavfilters; Flags: runhidden
Filename: "{sys}\regsvr32.exe"; Parameters: "/s ""{app}\LAVFilters\x64\LAVSplitter.ax"""; StatusMsg: "Registering 64-bit LAV filters...";          Components: lavfilters; Check: IsWin64; Flags: runhidden
Filename: "{sys}\regsvr32.exe"; Parameters: "/s ""{app}\LAVFilters\x64\LAVAudio.ax""";    StatusMsg: "Registering 64-bit LAV filters...";          Components: lavfilters; Check: IsWin64; Flags: runhidden
Filename: "{sys}\regsvr32.exe"; Parameters: "/s ""{app}\LAVFilters\x64\LAVVideo.ax""";    StatusMsg: "Registering 64-bit LAV filters...";          Components: lavfilters; Check: IsWin64; Flags: runhidden

; --- VBScript Engine & Modern Windows Feature Preservation ---
Filename: "{sys}\regsvr32.exe"; Parameters: "/s ""{sys}\vbscript.dll""";      StatusMsg: "Registering Windows VBScript engine..."; Components: vbscript; Flags: runhidden
Filename: "{sys}\regsvr32.exe"; Parameters: "/s ""{syswow64}\vbscript.dll"""; StatusMsg: "Registering Windows VBScript engine..."; Components: vbscript; Check: IsWin64; Flags: runhidden
Filename: "dism.exe"; Parameters: "/online /add-capability /capabilityname:VBSCRIPT~~~~0.0.1.0 /norestart"; StatusMsg: "Ensuring VBScript capability is preserved on modern Windows..."; Components: vbscript; Check: IsWindows10Or11; Flags: runhidden
Filename: "dism.exe"; Parameters: "/online /enable-feature /featurename:DirectPlay /all /norestart";        StatusMsg: "Enabling DirectPlay legacy gaming feature...";                   Components: xpgamecompat\directplay; Check: IsWindows10Or11; Flags: runhidden
Filename: "dism.exe"; Parameters: "/online /enable-feature /featurename:NTVDM /all /norestart";             StatusMsg: "Enabling native 32-bit NTVDM DOS subsystem...";                  Components: dos16bit\ntvdm32; Check: IsWindows10Or11 and (not IsWin64); Flags: runhidden

[Code]
const
  HWND_BROADCAST = $FFFF;
  WM_SETTINGCHANGE = $001A;
  SMTO_ABORTIFHUNG = $0002;

function SendMessageTimeoutW(hWnd: LongWord; Msg: LongWord; wParam: LongWord;
  lParam: string; fuFlags: LongWord; uTimeout: LongWord;
  var lpdwResult: LongWord): LongWord;
  external 'SendMessageTimeoutW@user32.dll stdcall';

function URLDownloadToFileW(pCaller: LongWord; szURL: string; szFileName: string;
  dwReserved: LongWord; lpfnCB: LongWord): LongInt;
  external 'URLDownloadToFileW@urlmon.dll stdcall';

function IsWindowsXP: Boolean;
var
  Ver: TWindowsVersion;
begin
  GetWindowsVersionEx(Ver);
  Result := (Ver.Major = 5) and (Ver.Minor >= 1);
end;

function IsWindowsVista: Boolean;
var
  Ver: TWindowsVersion;
begin
  GetWindowsVersionEx(Ver);
  Result := (Ver.Major = 6) and (Ver.Minor = 0);
end;

function IsWindows7OrHigher: Boolean;
var
  Ver: TWindowsVersion;
begin
  GetWindowsVersionEx(Ver);
  Result := (Ver.Major > 6) or ((Ver.Major = 6) and (Ver.Minor >= 1));
end;

function IsWindows10Or11: Boolean;
var
  Ver: TWindowsVersion;
begin
  GetWindowsVersionEx(Ver);
  Result := Ver.Major >= 10;
end;

function GetFriendlyOSName: string;
var
  Ver: TWindowsVersion;
  Arch: string;
begin
  GetWindowsVersionEx(Ver);
  if IsWin64 then
    Arch := '64-bit (x64)'
  else
    Arch := '32-bit (x86)';

  if (Ver.Major = 5) and (Ver.Minor = 1) then
    Result := 'Windows XP (' + Arch + ')'
  else if (Ver.Major = 5) and (Ver.Minor = 2) then
    Result := 'Windows XP 64-bit / Server 2003 (' + Arch + ')'
  else if (Ver.Major = 6) and (Ver.Minor = 0) then
    Result := 'Windows Vista (' + Arch + ')'
  else if (Ver.Major = 6) and (Ver.Minor = 1) then
    Result := 'Windows 7 (' + Arch + ')'
  else if (Ver.Major = 6) and (Ver.Minor = 2) then
    Result := 'Windows 8 (' + Arch + ')'
  else if (Ver.Major = 6) and (Ver.Minor = 3) then
    Result := 'Windows 8.1 (' + Arch + ')'
  else if (Ver.Major >= 10) and (Ver.Build >= 22000) then
    Result := 'Windows 11 (' + Arch + ')'
  else if Ver.Major >= 10 then
    Result := 'Windows 10 (' + Arch + ')'
  else
    Result := Format('Windows %d.%d (%s)', [Ver.Major, Ver.Minor, Arch]);
end;

procedure BroadcastEnvironmentChange;
var
  Res: LongWord;
begin
  SendMessageTimeoutW(HWND_BROADCAST, WM_SETTINGCHANGE, 0, 'Environment',
    SMTO_ABORTIFHUNG, 5000, Res);
end;

procedure AddPathToSystemEnv(const NewDir: string);
var
  OldPath: string;
begin
  if not RegQueryStringValue(HKEY_LOCAL_MACHINE,
    'SYSTEM\CurrentControlSet\Control\Session Manager\Environment', 'Path', OldPath) then
    OldPath := '';

  if Pos(UpperCase(NewDir), UpperCase(OldPath)) = 0 then
  begin
    if (Length(OldPath) > 0) and (OldPath[Length(OldPath)] <> ';') then
      OldPath := OldPath + ';';
    OldPath := OldPath + NewDir;
    RegWriteExpandStringValue(HKEY_LOCAL_MACHINE,
      'SYSTEM\CurrentControlSet\Control\Session Manager\Environment', 'Path', OldPath);
    BroadcastEnvironmentChange;
  end;
end;

procedure SetSystemEnvVariable(const VarName, VarValue: string);
begin
  RegWriteStringValue(HKEY_LOCAL_MACHINE,
    'SYSTEM\CurrentControlSet\Control\Session Manager\Environment', VarName, VarValue);
  BroadcastEnvironmentChange;
end;

function CheckFileNotEmpty(const FilePath: string): Boolean;
var
  Size: Integer;
begin
  Result := FileExists(FilePath) and FileSize(FilePath, Size) and (Size > 0);
end;

function DownloadFileHelper(const Url, DestFile, DisplayName: string): Boolean;
var
  ResultCode: Integer;
  CurlPath, PsPath: string;
begin
  Result := False;
  WizardForm.StatusLabel.Caption := 'Downloading ' + DisplayName + '...';
  WizardForm.ProgressGauge.Style := npbstMarquee;

  CurlPath := ExpandConstant('{sys}\curl.exe');
  if FileExists(CurlPath) then
  begin
    if Exec(CurlPath, Format('-s -L -o "%s" "%s"', [DestFile, Url]), '', SW_HIDE, ewWaitUntilTerminated, ResultCode) then
      if CheckFileNotEmpty(DestFile) then
      begin
        Result := True;
        Exit;
      end;
  end;

  PsPath := ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe');
  if FileExists(PsPath) then
  begin
    if Exec(PsPath,
      Format('-NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; (New-Object Net.WebClient).DownloadFile(''%s'', ''%s'')"', [Url, DestFile]),
      '', SW_HIDE, ewWaitUntilTerminated, ResultCode) then
      if CheckFileNotEmpty(DestFile) then
      begin
        Result := True;
        Exit;
      end;
  end;

  if URLDownloadToFileW(0, Url, DestFile, 0, 0) = 0 then
    Result := CheckFileNotEmpty(DestFile);
end;

function ExtractArchiveHelper(const ArchiveFile, DestDir, DisplayName: string): Boolean;
var
  ResultCode: Integer;
  SevenZip: string;
begin
  Result := False;
  WizardForm.StatusLabel.Caption := 'Extracting ' + DisplayName + '...';
  ExtractTemporaryFile('7z.dll');
  ExtractTemporaryFile('7z.exe');
  SevenZip := ExpandConstant('{tmp}\7z\7z.exe');
  if not FileExists(SevenZip) then
    SevenZip := ExpandConstant('{tmp}\7z.exe');
  if Exec(SevenZip, Format('x "%s" -o"%s" -y', [ArchiveFile, DestDir]), '', SW_HIDE, ewWaitUntilTerminated, ResultCode) then
    Result := (ResultCode = 0);
end;

function FindJavaHomeDir(const BaseDir: string): string;
var
  FindRec: TFindRec;
begin
  Result := BaseDir;
  if FileExists(BaseDir + '\bin\java.exe') then
    Exit;
  if FindFirst(BaseDir + '\*', FindRec) then
  begin
    try
      repeat
        if (FindRec.Attributes and FILE_ATTRIBUTE_DIRECTORY) <> 0 then
        begin
          if (FindRec.Name <> '.') and (FindRec.Name <> '..') then
          begin
            if FileExists(BaseDir + '\' + FindRec.Name + '\bin\java.exe') then
            begin
              Result := BaseDir + '\' + FindRec.Name;
              Exit;
            end;
          end;
        end;
      until not FindNext(FindRec);
    finally
      FindClose(FindRec);
    end;
  end;
end;

procedure InitializeWizard;
var
  PlatformLabel: TLabel;
  I: Integer;
  Cap: string;
begin
  PlatformLabel := TLabel.Create(WizardForm.SelectComponentsPage);
  PlatformLabel.Parent := WizardForm.SelectComponentsPage;
  PlatformLabel.Left := WizardForm.ComponentsList.Left;
  PlatformLabel.Top := WizardForm.ComponentsList.Top + WizardForm.ComponentsList.Height + ScaleY(4);
  PlatformLabel.Width := WizardForm.ComponentsList.Width;
  PlatformLabel.Font.Style := [fsBold];
  PlatformLabel.Caption := 'Detected Platform: ' + GetFriendlyOSName;

  for I := 0 to WizardForm.ComponentsList.Items.Count - 1 do
  begin
    Cap := WizardForm.ComponentsList.ItemCaption[I];
    if (Pos('WebView2', Cap) > 0) and (not IsWindows7OrHigher) then
    begin
      WizardForm.ComponentsList.Checked[I] := False;
      WizardForm.ComponentsList.ItemEnabled[I] := False;
    end;
    if (Pos('WineVDM', Cap) > 0) and (not IsWin64) then
    begin
      WizardForm.ComponentsList.Checked[I] := False;
      WizardForm.ComponentsList.ItemEnabled[I] := False;
    end;
    if (Pos('NTVDM DOS Subsystem', Cap) > 0) and (IsWin64 or (not IsWindows10Or11)) then
    begin
      WizardForm.ComponentsList.Checked[I] := False;
      WizardForm.ComponentsList.ItemEnabled[I] := False;
    end;
  end;
end;

procedure InstallAdoptOpenJDK;
var
  ZipFile, DestDir, Url, JavaHome: string;
begin
  ZipFile := ExpandConstant('{tmp}\openjdk.zip');
  DestDir := ExpandConstant('{pf}\Java\OpenJDK');

  if IsWindowsXP or IsWindowsVista then
    Url := 'https://github.com/adoptium/temurin8-binaries/releases/download/jdk8u392-b08/OpenJDK8U-jre_x86-32_windows_hotspot_8u392b08.zip'
  else if IsWin64 then
    Url := 'https://github.com/adoptium/temurin17-binaries/releases/download/jdk-17.0.10%2B7/OpenJDK17U-jre_x64_windows_hotspot_17.0.10_7.zip'
  else
    Url := 'https://github.com/adoptium/temurin17-binaries/releases/download/jdk-17.0.10%2B7/OpenJDK17U-jre_x86-32_windows_hotspot_17.0.10_7.zip';

  if DownloadFileHelper(Url, ZipFile, 'Adoptium OpenJDK Java Runtime') then
  begin
    if ExtractArchiveHelper(ZipFile, DestDir, 'OpenJDK Java Runtime') then
    begin
      JavaHome := FindJavaHomeDir(DestDir);
      SetSystemEnvVariable('JAVA_HOME', JavaHome);
      AddPathToSystemEnv(JavaHome + '\bin');
    end;
    DeleteFile(ZipFile);
  end;
end;

procedure InstallPythonRuntime;
var
  ArchiveFile, DestDir, Url: string;
  ResultCode: Integer;
begin
  ArchiveFile := ExpandConstant('{tmp}\python.zip');
  DestDir := ExpandConstant('{pf}\Python');

  if IsWindowsXP then
  begin
    Url := 'https://www.python.org/ftp/python/3.4.4/python-3.4.4.msi';
    if DownloadFileHelper(Url, ArchiveFile, 'Python Portable Runtime') then
    begin
      Exec('msiexec.exe', Format('/i "%s" /qn ALLUSERS=1 TARGETDIR="%s"', [ArchiveFile, DestDir]), '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
      AddPathToSystemEnv(DestDir);
      AddPathToSystemEnv(DestDir + '\Scripts');
      DeleteFile(ArchiveFile);
    end;
    Exit;
  end;

  if IsWin64 then
    Url := 'https://www.python.org/ftp/python/3.11.9/python-3.11.9-embed-amd64.zip'
  else
    Url := 'https://www.python.org/ftp/python/3.11.9/python-3.11.9-embed-win32.zip';

  if DownloadFileHelper(Url, ArchiveFile, 'Python Portable Runtime') then
  begin
    if ExtractArchiveHelper(ArchiveFile, DestDir, 'Python Portable Runtime') then
    begin
      AddPathToSystemEnv(DestDir);
      AddPathToSystemEnv(DestDir + '\Scripts');
    end;
    DeleteFile(ArchiveFile);
  end;
end;

procedure InstallWebView2;
var
  SetupExe: string;
  ResultCode: Integer;
begin
  if not IsWindows7OrHigher then
    Exit;
  SetupExe := ExpandConstant('{tmp}\MicrosoftEdgeWebview2Setup.exe');
  if DownloadFileHelper('https://go.microsoft.com/fwlink/p/?LinkId=2124703', SetupExe, 'Microsoft Edge WebView2 Runtime') then
  begin
    WizardForm.StatusLabel.Caption := 'Installing WebView2 Runtime...';
    Exec(SetupExe, '/silent /install', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
    DeleteFile(SetupExe);
  end;
end;

procedure DeployDotNetShims;
begin
  if IsWin64 then
  begin
    if not FileExists(ExpandConstant('{sys}\mscoree.dll')) then
      FileCopy(ExpandConstant('{tmp}\mscoree_x64.dll'), ExpandConstant('{sys}\mscoree.dll'), False);
    if not FileExists(ExpandConstant('{syswow64}\mscoree.dll')) then
      FileCopy(ExpandConstant('{tmp}\mscoree_x86.dll'), ExpandConstant('{syswow64}\mscoree.dll'), False);
  end
  else
  begin
    if not FileExists(ExpandConstant('{sys}\mscoree.dll')) then
      FileCopy(ExpandConstant('{tmp}\mscoree_x86.dll'), ExpandConstant('{sys}\mscoree.dll'), False);
  end;
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssPostInstall then
  begin
    if IsComponentSelected('dotnet') then
      DeployDotNetShims;

    if IsComponentSelected('dos16bit\winevdm') and IsWin64 then
      AddPathToSystemEnv(ExpandConstant('{app}\WineVDM'));

    if IsComponentSelected('xpgamecompat\dropin') then
    begin
      if IsWin64 then
        AddPathToSystemEnv(ExpandConstant('{app}\XPGameFixes\MSDOS_Player\x64'))
      else
        AddPathToSystemEnv(ExpandConstant('{app}\XPGameFixes\MSDOS_Player\x86'));
    end;

    if IsComponentSelected('java') then
      InstallAdoptOpenJDK;

    if IsComponentSelected('python') then
      InstallPythonRuntime;

    if IsComponentSelected('webview2') then
      InstallWebView2;
  end;
end;
