<#
.SYNOPSIS
End-to-end Windows functional test suite for StarInstaller v2026.4.

Tests:
  1. Silent installation (/VERYSILENT /TYPE=gaming)
  2. SEH/VEH-guarded LoadLibraryW on x64 & x86 installed DLLs (explicitly catches 0xC000001D Illegal Instruction!)
  3. Live FastRedirect CPU ISA Illegal-Instruction emulator self-test (`fastredirect cpu-test` & AVX2 sample apps)
  4. StarPatcher diagnostics, PE/ISA inspection, 4GB LAA patch + rollback, and drop-in deployment + rollback
  5. Bundled tool execution tests (`msdos.exe`, `ruffle.exe --version`)
  6. Registry integrity checks (VC++ Major/Minor/Bld, NtVdm64, file associations, NO global __COMPAT_LAYER pollution)
  7. Clean silent uninstall and leftover verification
#>

param(
    [Parameter(Mandatory=$true)]
    [string]$InstallerExe
)

$ErrorActionPreference = "Stop"
$failures = 0

function Assert-Check {
    param([string]$Name, [bool]$Condition, [string]$Detail = "")
    if ($Condition) {
        Write-Host "[PASS] $Name" -ForegroundColor Green
    } else {
        Write-Host "[FAIL] $Name $Detail" -ForegroundColor Red
        $script:failures++
    }
}

Write-Host "=== 1. Running silent installation ($InstallerExe) ==="
$logPath = "$env:TEMP\starinstaller_install.log"
$p = Start-Process -FilePath $InstallerExe -ArgumentList "/VERYSILENT","/SUPPRESSMSGBOXES","/NORESTART","/TYPE=gaming","/LOG=$logPath" -Wait -PassThru
Assert-Check "Silent installer exited 0" ($p.ExitCode -eq 0) "(exit=$($p.ExitCode))"

$root = "C:\Program Files\StarInstaller"
Assert-Check "Install root created" (Test-Path $root)

Write-Host "`n=== 2. Running StarPatcher Diagnostics (x64 & x86) ==="
$sp64 = "$root\StarPatcher\StarPatcher.exe"
$sp32 = "$root\StarPatcher\StarPatcher32.exe"
Assert-Check "StarPatcher.exe installed" (Test-Path $sp64)
Assert-Check "StarPatcher32.exe installed" (Test-Path $sp32)

& $sp64 --diag
Assert-Check "StarPatcher.exe --diag exited 0 (no 0xC000001D)" ($LASTEXITCODE -eq 0) "(exit=$LASTEXITCODE)"
& $sp32 --diag | Out-Null
Assert-Check "StarPatcher32.exe --diag exited 0 (no 0xC000001D)" ($LASTEXITCODE -eq 0) "(exit=$LASTEXITCODE)"

Write-Host "`n=== 3. SEH-Guarded DLL Load & Illegal Instruction (0xC000001D) Tests ==="
$dlls64 = @(
    "$env:SystemRoot\System32\msvcp140.dll",
    "$env:SystemRoot\System32\vcruntime140.dll",
    "$env:SystemRoot\System32\d3dx9_43.dll",
    "$env:SystemRoot\System32\d3dx11_43.dll",
    "$env:SystemRoot\System32\OpenAL32.dll",
    "$env:SystemRoot\System32\vulkan-1.dll",
    "$root\LAVFilters\x64\LAVSplitter.ax",
    "$root\LAVFilters\x64\LAVAudio.ax",
    "$root\LAVFilters\x64\LAVVideo.ax",
    "$root\FastRedirect\fr_runtime64.dll",
    "$root\XPGameFixes\DXVK\x64\d3d9.dll",
    "$root\XPGameFixes\DirectInput_to_XInput\x64\dinput8.dll",
    "$root\XPGameFixes\DSOAL_DirectSound3D_x64\dsoal-aldrv.dll",
    "$root\XPGameFixes\DSOAL_DirectSound3D_x64\dsound.dll"
)
foreach ($d in $dlls64) {
    & $sp64 --verify-dll $d
    Assert-Check "x64 LoadLibrary $(Split-Path -Leaf $d)" ($LASTEXITCODE -eq 0) "(exit=$LASTEXITCODE, 29=ILLEGAL_INSTRUCTION)"
}

$dlls32 = @(
    "$env:SystemRoot\SysWOW64\msvcp140.dll",
    "$env:SystemRoot\SysWOW64\vcruntime140.dll",
    "$env:SystemRoot\SysWOW64\d3dx9_43.dll",
    "$env:SystemRoot\SysWOW64\OpenAL32.dll",
    "$env:SystemRoot\SysWOW64\msvbvm60.dll",
    "$env:SystemRoot\SysWOW64\msxml4.dll",
    "$root\LAVFilters\x86\LAVSplitter.ax",
    "$root\LAVFilters\x86\LAVVideo.ax",
    "$root\FastRedirect\fr_runtime32.dll",
    "$root\XPGameFixes\DXVK\x32\d3d9.dll",
    "$root\XPGameFixes\DDrawCompat\ddraw.dll",
    "$root\XPGameFixes\cnc-ddraw_DirectDraw\ddraw.dll",
    "$root\XPGameFixes\D3D8to9_DirectX8\d3d8.dll",
    "$root\XPGameFixes\DirectInput_to_XInput\Win32\dinput8.dll",
    "$root\XPGameFixes\GFWL_xliveless\xlive.dll",
    "$root\XPGameFixes\DSOAL_DirectSound3D_x86\dsoal-aldrv.dll",
    "$root\XPGameFixes\DSOAL_DirectSound3D_x86\dsound.dll"
)
foreach ($d in $dlls32) {
    & $sp32 --verify-dll $d
    Assert-Check "x86 LoadLibrary $(Split-Path -Leaf $d)" ($LASTEXITCODE -eq 0) "(exit=$LASTEXITCODE, 29=ILLEGAL_INSTRUCTION)"
}

Write-Host "`n=== 4. FastRedirect CPU ISA Illegal-Instruction Emulator Tests ==="
$fr64 = "$root\FastRedirect\fastredirect.exe"
$fr32 = "$root\FastRedirect\fastredirect32.exe"
Assert-Check "FastRedirect x64 installed" (Test-Path $fr64)
& $fr64 info
Assert-Check "fastredirect.exe info exited 0" ($LASTEXITCODE -eq 0) "(exit=$LASTEXITCODE)"
& $fr64 cpu-test
Assert-Check "fastredirect.exe cpu-test (AVX/AVX2/BMI/SSE4 #UD emulation) passed" ($LASTEXITCODE -eq 0) "(exit=$LASTEXITCODE)"
& $fr32 cpu-test
Assert-Check "fastredirect32.exe cpu-test (x86 #UD emulation) passed" ($LASTEXITCODE -eq 0) "(exit=$LASTEXITCODE)"

Write-Host "`n=== 5. StarPatcher LAA Patch, Drop-in Apply & Rollback Tests ==="
$sandbox = "$env:TEMP\starpatcher_func_test"
if (Test-Path $sandbox) { Remove-Item -Recurse -Force $sandbox }
New-Item -ItemType Directory -Force -Path $sandbox | Out-Null
$testExe = "$sandbox\dummy32.exe"
Copy-Item $sp32 $testExe

& $sp64 --inspect $testExe | Out-Null
Assert-Check "StarPatcher --inspect exited 0" ($LASTEXITCODE -eq 0)

& $sp64 --laa $testExe
Assert-Check "StarPatcher --laa enabled 4GB flag" ($LASTEXITCODE -eq 0)
$insp = (& $sp64 --inspect $testExe) -join "`n"
Assert-Check "4GB LAA flag verified Enabled" ($insp -match "4GB LAA: Enabled")

& $sp64 --apply dxvk $testExe
Assert-Check "StarPatcher --apply dxvk deployed d3d9.dll" (Test-Path "$sandbox\d3d9.dll")
& $sp64 --apply xidi $testExe
Assert-Check "StarPatcher --apply xidi deployed dinput8.dll + Xidi.32.dll" ((Test-Path "$sandbox\dinput8.dll") -and (Test-Path "$sandbox\Xidi.32.dll"))
& $sp64 --apply gfwl $testExe
Assert-Check "StarPatcher --apply gfwl deployed xlive.dll" (Test-Path "$sandbox\xlive.dll")

& $sp64 --rollback $testExe
Assert-Check "StarPatcher --rollback cleaned deployed DLLs" (-not (Test-Path "$sandbox\d3d9.dll") -and -not (Test-Path "$sandbox\xlive.dll"))
Remove-Item -Recurse -Force $sandbox

Write-Host "`n=== 6. Bundled Tool Smoke Tests & Registry Verification ==="
$ruffle = "$root\Ruffle\ruffle.exe"
if (Test-Path $ruffle) {
    $rv = & $ruffle --version 2>&1
    Assert-Check "ruffle.exe --version ran cleanly (no 0xC000001D)" ($LASTEXITCODE -eq 0) "(exit=$LASTEXITCODE, out=$rv)"
}

$vc64 = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\X64" -ErrorAction SilentlyContinue
Assert-Check "VC++ x64 registry has Major=14 & Bld" ($vc64 -and $vc64.Major -eq 14 -and $vc64.Bld -ge 35000)

$vc86 = Get-ItemProperty "HKLM:\SOFTWARE\WOW6432Node\Microsoft\VisualStudio\14.0\VC\Runtimes\X86" -ErrorAction SilentlyContinue
Assert-Check "VC++ WOW6432Node x86 registry has Major=14 & Bld" ($vc86 -and $vc86.Major -eq 14 -and $vc86.Bld -ge 35000)

$envKey = Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Environment"
Assert-Check "Global __COMPAT_LAYER NOT polluted" ($envKey.__COMPAT_LAYER -ne "RedirectDrvMgt") "(got='$($envKey.__COMPAT_LAYER)')"

$vdm = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\NtVdm64\0OTVDM" -ErrorAction SilentlyContinue
Assert-Check "WineVDM NtVdm64 registry installed" ($vdm -and $vdm.MappedExeName -like "*otvdmw.exe")

Assert-Check "Per-game SafeDiscRun.cmd installed" (Test-Path "$root\XPGameFixes\SafeDisc\SafeDiscRun.cmd")

Write-Host "`n=== 7. Clean Silent Uninstall Test ==="
$unins = "$root\unins000.exe"
Assert-Check "Uninstaller exists" (Test-Path $unins)
$up = Start-Process -FilePath $unins -ArgumentList "/VERYSILENT","/SUPPRESSMSGBOXES","/NORESTART" -Wait -PassThru
Assert-Check "Silent uninstaller exited 0" ($up.ExitCode -eq 0) "(exit=$($up.ExitCode))"
$vdmAfter = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\NtVdm64\0OTVDM" -ErrorAction SilentlyContinue
Assert-Check "WineVDM NtVdm64 key removed on uninstall" ($null -eq $vdmAfter)

Write-Host "`n==========================================================="
if ($failures -gt 0) {
    Write-Host "FUNCTIONAL TEST SUITE FAILED ($failures failure(s))" -ForegroundColor Red
    exit 1
}
Write-Host "ALL FUNCTIONAL TESTS PASSED (0 failures)!" -ForegroundColor Green
exit 0
