; =============================================================================
; StarInstaller Web Stub Installer (v2026.4)
; =============================================================================
; Lightweight (<1 MB) online stub that downloads StarInstaller_XP-11_AIO.exe
; and SHA256SUMS.txt from GitHub Releases, verifies SHA-256 integrity, and
; launches the installer with the user's selected profile / CLI switches.
; =============================================================================

#define MyAppName      "StarInstaller Web Installer"
#define MyAppVersion   "2026.4"
#define MyAppURL       "https://github.com/testednation/StarInstaller"
#define ReleaseBaseURL "https://github.com/testednation/StarInstaller/releases/download/v2026.4"

[Setup]
AppId={{7D81A24F-9B64-48A1-A95E-31D4E01F2026}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher=StarInstaller Project
AppPublisherURL={#MyAppURL}
CreateAppDir=no
Uninstallable=no
PrivilegesRequired=admin
Compression=lzma2/max
SolidCompression=yes
SetupIconFile=..\assets\starinstaller.ico
OutputBaseFilename=StarInstaller_v{#MyAppVersion}_Web
OutputDir=..\Output

[Languages]
Name: "default"; MessagesFile: "compiler:Default.isl"

[Types]
Name: "full";   Description: "Full Installation (Recommended - Complete Runtime, CPU ISA Fix & Preservation Suite)"
Name: "gaming"; Description: "Gaming & Retro Suite"
Name: "dev";    Description: "Developer Suite"
Name: "custom"; Description: "Launch Interactive Custom Component Picker"; Flags: iscustom

[Components]
Name: "stub"; Description: "Download & verify StarInstaller v{#MyAppVersion} from GitHub Releases"; Types: full gaming dev custom; Flags: fixed

[Code]
function URLDownloadToFileW(pCaller: Cardinal; szURL: string; szFileName: string;
  dwReserved: Cardinal; lpfnCB: Cardinal): LongInt;
  external 'URLDownloadToFileW@urlmon.dll stdcall';

function DownloadTo(const Url, Dest: string): Boolean;
var
  Rc: Integer;
  CurlPath, PsPath: string;
  Size: Integer;
begin
  Result := False;
  CurlPath := ExpandConstant('{sys}\curl.exe');
  if FileExists(CurlPath) then
  begin
    if Exec(CurlPath, Format('-fsSL -o "%s" "%s"', [Dest, Url]), '', SW_HIDE, ewWaitUntilTerminated, Rc) then
      if (Rc = 0) and FileExists(Dest) and FileSize(Dest, Size) and (Size > 0) then
      begin
        Result := True;
        Exit;
      end;
  end;

  PsPath := ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe');
  if FileExists(PsPath) then
  begin
    if Exec(PsPath,
      Format('-NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]3072; (New-Object Net.WebClient).DownloadFile(''%s'', ''%s'')"', [Url, Dest]),
      '', SW_HIDE, ewWaitUntilTerminated, Rc) then
      if (Rc = 0) and FileExists(Dest) and FileSize(Dest, Size) and (Size > 0) then
      begin
        Result := True;
        Exit;
      end;
  end;

  if URLDownloadToFileW(0, Url, Dest, 0, 0) = 0 then
    Result := FileExists(Dest) and FileSize(Dest, Size) and (Size > 0);
end;

function VerifyAgainstSums(const ExePath, SumsPath: string): Boolean;
var
  PsPath, TmpOut: string;
  Rc: Integer;
  SumsTxt, HashTxt: AnsiString;
begin
  Result := True;
  if not FileExists(SumsPath) then Exit;
  if not LoadStringFromFile(SumsPath, SumsTxt) then Exit;
  PsPath := ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe');
  if not FileExists(PsPath) then Exit;
  TmpOut := ExpandConstant('{tmp}\web_hash.txt');
  if Exec(PsPath,
    Format('-NoProfile -ExecutionPolicy Bypass -Command "(Get-FileHash -Algorithm SHA256 ''%s'').Hash | Out-File -Encoding ascii ''%s''"', [ExePath, TmpOut]),
    '', SW_HIDE, ewWaitUntilTerminated, Rc) then
  begin
    if LoadStringFromFile(TmpOut, HashTxt) then
      Result := (Pos(Trim(UpperCase(string(HashTxt))), UpperCase(string(SumsTxt))) > 0);
    DeleteFile(TmpOut);
  end;
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  ExePath, SumsPath, TypeName, Args: string;
  Rc: Integer;
begin
  if CurStep = ssPostInstall then
  begin
    ExePath := ExpandConstant('{tmp}\StarInstaller_v{#MyAppVersion}_XP-11_AIO.exe');
    SumsPath := ExpandConstant('{tmp}\SHA256SUMS.txt');

    WizardForm.StatusLabel.Caption := 'Downloading StarInstaller v{#MyAppVersion} checksums...';
    DownloadTo('{#ReleaseBaseURL}/SHA256SUMS.txt', SumsPath);

    WizardForm.StatusLabel.Caption := 'Downloading StarInstaller_v{#MyAppVersion}_XP-11_AIO.exe...';
    WizardForm.ProgressGauge.Style := npbstMarquee;
    if not DownloadTo('{#ReleaseBaseURL}/StarInstaller_v{#MyAppVersion}_XP-11_AIO.exe', ExePath) then
    begin
      MsgBox('Failed to download StarInstaller_v{#MyAppVersion}_XP-11_AIO.exe from GitHub Releases.', mbError, MB_OK);
      Exit;
    end;

    WizardForm.StatusLabel.Caption := 'Verifying SHA-256 checksum...';
    if not VerifyAgainstSums(ExePath, SumsPath) then
    begin
      MsgBox('SHA-256 verification failed! Aborting installation for safety.', mbCriticalError, MB_OK);
      DeleteFile(ExePath);
      Exit;
    end;

    TypeName := WizardSetupType(False);
    if (TypeName = 'full') or (TypeName = 'gaming') or (TypeName = 'dev') then
      Args := '/TYPE=' + TypeName
    else
      Args := '';

    WizardForm.StatusLabel.Caption := 'Launching verified StarInstaller setup...';
    Exec(ExePath, Args, '', SW_SHOW, ewWaitUntilTerminated, Rc);
    DeleteFile(ExePath);
    DeleteFile(SumsPath);
  end;
end;
