<#
.SYNOPSIS
    Permanently fixes the Soundcraft USB Audio driver "Code 52 / Windows cannot
    verify the digital signature" error on Windows 11 (Ui24R, Signature MTK, and
    other models using the Soundcraft Multi-channel USB Audio driver).

.DESCRIPTION
    HARMAN/Soundcraft ships the Multi-channel USB Audio driver with a code-signing
    catalog from 2015 and NO embedded signature on the kernel-mode .sys files.
    Recent Windows 10/11 updates reject that old catalog for kernel-mode loading,
    so the device fails with Device Manager Code 52.

    This script creates a self-signed code-signing certificate ON YOUR OWN MACHINE,
    trusts it locally, and embeds a signature into the Soundcraft .sys driver files
    so the kernel will load them. It does NOT disable driver signature enforcement
    globally (unlike the common "F7 at boot" trick), so it is more targeted/safer.

    REQUIREMENTS (already true on most affected setups):
      * Secure Boot OFF  (test-signed/self-signed kernel drivers require this)
      * Test signing ON  (bcdedit /set testsigning on)  -> "Test Mode" watermark
    The script reports these and tells you the exact commands if they are missing.

.PARAMETER Revert
    Removes the self-signed certificate from the trusted stores. After reverting,
    reinstall the official Soundcraft driver to restore the original (unsigned) files.

.NOTES
    Author: community fix. Use at your own risk. The signed driver is the original
    HARMAN binary; only a local signature is added. Re-run this after any Soundcraft
    driver reinstall/update (it reuses the same certificate).

.EXAMPLE
    Right-click PowerShell -> Run as administrator, then:
    powershell -ExecutionPolicy Bypass -File .\Fix-SoundcraftDriver.ps1
#>
[CmdletBinding()]
param([switch]$Revert)

$ErrorActionPreference = 'Stop'
$CertSubject = 'CN=Soundcraft Self-Sign (community fix)'

# ---------- Self-elevate ----------
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
            ).IsInRole([Security.Principal.WindowsBuiltinRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "Elevating (UAC prompt)..." -ForegroundColor Yellow
    $argList = @('-NoProfile','-ExecutionPolicy','Bypass','-File',"`"$PSCommandPath`"")
    if ($Revert) { $argList += '-Revert' }
    Start-Process powershell -Verb RunAs -ArgumentList $argList
    return
}

function Write-Step($m){ Write-Host "`n==> $m" -ForegroundColor Cyan }
function Write-Ok($m){ Write-Host "    [OK] $m" -ForegroundColor Green }
function Write-Warn2($m){ Write-Host "    [!]  $m" -ForegroundColor Yellow }

# ---------- Revert path ----------
if ($Revert) {
    Write-Step "Reverting: removing the self-signed certificate from trusted stores"
    foreach ($loc in 'Cert:\LocalMachine\My','Cert:\LocalMachine\Root','Cert:\LocalMachine\TrustedPublisher') {
        Get-ChildItem $loc | Where-Object { $_.Subject -eq $CertSubject } | ForEach-Object {
            Remove-Item $_.PSPath -Force; Write-Ok "Removed from $loc"
        }
    }
    Write-Warn2 "Now reinstall the official Soundcraft driver to restore the original files."
    return
}

# ---------- Environment checks ----------
Write-Step "Checking environment (Secure Boot / Test signing)"
try { $sb = Confirm-SecureBootUEFI } catch { $sb = $null }
if ($sb -eq $true) {
    Write-Warn2 "Secure Boot is ON. Self-signed kernel drivers will NOT load."
    Write-Warn2 "Disable Secure Boot in your UEFI/BIOS, then re-run this script."
}
$bcd = bcdedit /enum '{current}' | Out-String
if ($bcd -notmatch 'testsigning\s+Yes') {
    Write-Warn2 "Test signing is OFF. Enabling it now (takes effect after reboot):"
    bcdedit /set testsigning on | Out-Null
    Write-Warn2 "Run:  bcdedit /set testsigning on   then REBOOT, then re-run this script."
} else { Write-Ok "Test signing is ON." }

# ---------- Locate driver .sys files ----------
Write-Step "Locating Soundcraft driver files"
$targets = New-Object System.Collections.Generic.List[string]
Get-CimInstance Win32_SystemDriver |
    Where-Object { $_.PathName -match 'soundcraft' } |
    ForEach-Object { $p = $_.PathName -replace '^\\\?\?\\',''; if (Test-Path $p) { $targets.Add($p) } }
foreach ($g in 'C:\Windows\System32\drivers\Soundcraft*.sys',
               'C:\Program Files\Harman Pro\Soundcraft\Multi-channel USB Audio\Soundcraft*.sys') {
    Get-ChildItem $g -ErrorAction SilentlyContinue | ForEach-Object { $targets.Add($_.FullName) }
}
Get-ChildItem 'C:\Windows\System32\DriverStore\FileRepository' -Directory -Filter '*soundcraft*' -ErrorAction SilentlyContinue |
    ForEach-Object { Get-ChildItem $_.FullName -Recurse -Include *.sys -ErrorAction SilentlyContinue |
        ForEach-Object { $targets.Add($_.FullName) } }
$targets = $targets | Sort-Object -Unique
if (-not $targets) { throw "No Soundcraft driver .sys files found. Install the Soundcraft Multi-channel USB Audio driver first." }
$targets | ForEach-Object { Write-Host "    - $_" }

# ---------- Certificate ----------
Write-Step "Creating / reusing local code-signing certificate"
$cert = Get-ChildItem Cert:\LocalMachine\My | Where-Object { $_.Subject -eq $CertSubject } | Select-Object -First 1
if (-not $cert) {
    $cert = New-SelfSignedCertificate -Type CodeSigningCert -Subject $CertSubject `
        -CertStoreLocation Cert:\LocalMachine\My -KeyUsage DigitalSignature `
        -KeyAlgorithm RSA -KeyLength 2048 -HashAlgorithm SHA256 -NotAfter (Get-Date).AddYears(10)
    Write-Ok "Created certificate $($cert.Thumbprint)"
} else { Write-Ok "Reusing certificate $($cert.Thumbprint)" }
$pub = [System.Security.Cryptography.X509Certificates.X509Certificate2]::new($cert.Export('Cert'))
foreach ($store in 'Root','TrustedPublisher') {
    $s = [System.Security.Cryptography.X509Certificates.X509Store]::new($store,'LocalMachine')
    $s.Open('ReadWrite'); $s.Add($pub); $s.Close(); Write-Ok "Trusted in LocalMachine\$store"
}

# ---------- Stop / disable device, sign, re-enable ----------
Write-Step "Disabling Soundcraft device + stopping services"
Get-PnpDevice -Class SoundcraftUSBAudio_SetupClass -ErrorAction SilentlyContinue |
    ForEach-Object { try { Disable-PnpDevice -InstanceId $_.InstanceId -Confirm:$false } catch {} }
Get-Service -Name 'SoundcraftUSBAudio*' -ErrorAction SilentlyContinue | Stop-Service -Force -ErrorAction SilentlyContinue
Start-Sleep 2

Write-Step "Signing driver files"
foreach ($f in $targets) {
    takeown /f "$f" *>$null
    icacls  "$f" /grant "*S-1-5-32-544:F" *>$null
    $r = Set-AuthenticodeSignature -FilePath $f -Certificate $cert -HashAlgorithm SHA256
    if ($r.Status -eq 'Valid') { Write-Ok "$([IO.Path]::GetFileName($f)) -> Valid" }
    else { Write-Warn2 "$([IO.Path]::GetFileName($f)) -> $($r.Status)" }
}

Write-Step "Re-enabling device"
Get-PnpDevice -Class SoundcraftUSBAudio_SetupClass -ErrorAction SilentlyContinue |
    ForEach-Object { try { Enable-PnpDevice -InstanceId $_.InstanceId -Confirm:$false } catch {} }
pnputil /scan-devices *>$null
Start-Sleep 3

# ---------- Verify ----------
Write-Step "Result"
$ok = $true
Get-PnpDevice -Class SoundcraftUSBAudio_SetupClass -ErrorAction SilentlyContinue | ForEach-Object {
    $p = ($_ | Get-PnpDeviceProperty -KeyName 'DEVPKEY_Device_ProblemCode' -ErrorAction SilentlyContinue).Data
    $color = if ($_.Status -eq 'OK') { 'Green' } elseif ($_.Status -eq 'Unknown') { 'DarkGray' } else { $ok=$false; 'Red' }
    Write-Host ("    {0} | Status={1} | Problem={2}" -f $_.FriendlyName, $_.Status, $p) -ForegroundColor $color
}
if ($ok) {
    Write-Host "`nDONE. If the device still shows an error, REBOOT once and it should load." -ForegroundColor Green
} else {
    Write-Host "`nIf still failing: confirm Secure Boot is OFF and Test signing is ON, then REBOOT and re-run." -ForegroundColor Yellow
}
