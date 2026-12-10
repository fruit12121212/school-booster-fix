# School Work Booster (학교 업무 부스터) - browser connection repair
# Registers the native-messaging host "kr.edufine.booster.desktop" for Chrome and Edge
# at a real (non-virtualized) location. Safe to run repeatedly.
# Usage:  powershell -NoProfile -ExecutionPolicy Bypass -File fix-booster.ps1 [-CheckOnly]
param([switch]$CheckOnly)
$ErrorActionPreference = 'Stop'
$HostName = 'kr.edufine.booster.desktop'
$RegKeys  = @(
  "HKCU:\Software\Google\Chrome\NativeMessagingHosts\$HostName",
  "HKCU:\Software\Microsoft\Edge\NativeMessagingHosts\$HostName"
)

# 1. Find the installed package
$pkg = Get-AppxPackage | Where-Object { $_.Name -eq '055EAB5B.2038188C544B' } | Select-Object -First 1
if (-not $pkg) { Write-Host '[FAIL] School Work Booster package is not installed.'; exit 1 }
Write-Host "[OK] Package $($pkg.PackageFamilyName) v$($pkg.Version)"

# 2. Manifest the app wrote into its own virtualized folder (source of truth)
$src = Join-Path $env:LOCALAPPDATA "Packages\$($pkg.PackageFamilyName)\LocalCache\Local\EdufineBooster\desktop\$HostName.json"
if (Test-Path $src) {
  $m = Get-Content $src -Raw -Encoding UTF8 | ConvertFrom-Json
  Write-Host "[OK] App manifest found: $src"
} else {
  Write-Host '[WARN] App manifest not found (start the app once first). Using built-in defaults.'
  $m = [pscustomobject]@{
    name = $HostName; description = 'Edufine Booster desktop helper'
    path = Join-Path $env:LOCALAPPDATA 'Microsoft\WindowsApps\edufinebooster.exe'; type = 'stdio'
    allowed_origins = @('chrome-extension://ijbjhnlljfaipjccedmcpfppplmhigbl/',
                        'chrome-extension://daneghlppfgfiefcknpcmkehanbkfcpp/',
                        'chrome-extension://ajbagmfncbglhfgmejhcbkgmkfbfdgmm/')
  }
}
if (-not (Test-Path $m.path)) { Write-Host "[FAIL] Host executable missing: $($m.path) (reinstall the app)"; exit 1 }
Write-Host "[OK] Host executable: $($m.path)"

# 3. Current registration state
$dst = Join-Path $env:USERPROFILE "EdufineBooster\$HostName.json"
foreach ($k in $RegKeys) {
  $v = if (Test-Path $k) { (Get-ItemProperty $k).'(default)' } else { $null }
  $ok = $v -and (Test-Path $v)
  Write-Host ("[{0}] {1} => {2}" -f ($(if ($ok) {'OK'} else {'MISSING'})), $k, $v)
}
if ($CheckOnly) { exit 0 }

# 4. Write manifest to a real folder outside AppData and register it
New-Item -ItemType Directory -Force -Path (Split-Path $dst) | Out-Null
[IO.File]::WriteAllText($dst, ($m | ConvertTo-Json -Compress), (New-Object Text.UTF8Encoding $false))
foreach ($k in $RegKeys) {
  New-Item -Path $k -Force | Out-Null
  Set-ItemProperty -Path $k -Name '(default)' -Value $dst
  Write-Host "[FIXED] $k => $dst"
}
Write-Host 'Done. Reload the K-Edufine tab (or restart the browser) and reopen the Booster panel.'
