$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Copilot'
if ($keys.Count -eq 0) {
  Write-Warning 'Microsoft Copilot is already uninstalled'
  return # x
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return # x
}

# A running app keeps its files in use
$folder = "$($keys[0].InstallLocation)".TrimEnd('\')
if ($folder) {
  $running = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
  if ($running) {
    Write-Warning 'Closing Microsoft Copilot.'
    $running | Stop-Process -Force -ErrorAction SilentlyContinue
    $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
  }
}

Uninstall-ChocolateyPackage -PackageName 'microsoft-copilot' -FileType 'msi' -SilentArgs "$($keys[0].PSChildName) /qn /norestart" -ValidExitCodes @(0, 1605, 1614, 1641, 3010)

$ErrorActionPreference = 'Continue'
Write-Host '--- DIAG'
Start-Sleep -Seconds 20
foreach ($root in 'HKLM:\SOFTWARE\WOW6432Node', 'HKLM:\SOFTWARE', 'HKCU:\SOFTWARE') {
  foreach ($k in 'Clients', 'ClientState') {
    Get-ItemProperty "$root\Microsoft\EdgeUpdate\$k\{C50565E9-CCCF-44B4-BA15-5AC5C6569197}" -ErrorAction SilentlyContinue | Format-List * -Force | Out-String -Width 400 | Write-Host
  }
  Get-ChildItem "$root\Microsoft\Windows\CurrentVersion\Uninstall" -ErrorAction SilentlyContinue | Get-ItemProperty | Where-Object { $_.DisplayName -like '*Copilot*' } | Format-List * | Out-String -Width 400 | Write-Host
}
Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\copilotapp.exe' -ErrorAction SilentlyContinue | Format-List * | Out-String -Width 400 | Write-Host
Get-AppxPackage | Where-Object { $_.Name -match 'Copilot|OfficeHub' } | Select-Object Name, Version, InstallLocation, SignatureKind | Format-List | Out-String -Width 300 | Write-Host
Get-AppxProvisionedPackage -Online | Where-Object { $_.DisplayName -match 'Copilot|OfficeHub' } | Select-Object DisplayName, Version | Out-String | Write-Host
Get-ChildItem "$env:ProgramFiles\Microsoft\*Copilot*", "${env:ProgramFiles(x86)}\Microsoft\*Copilot*" -Recurse -Depth 2 -ErrorAction SilentlyContinue | ForEach-Object { Write-Host $_.FullName }
Get-ChildItem "$env:ProgramData\Microsoft\Windows\Start Menu", "$env:APPDATA\Microsoft\Windows\Start Menu", 'C:\Users\*\Desktop' -Recurse -Filter '*opilot*' -ErrorAction SilentlyContinue | ForEach-Object { Write-Host $_.FullName }
Get-StartApps | Where-Object { $_.Name -match 'Copilot' } | Out-String -Width 300 | Write-Host
curl.exe -sIL 'https://go.microsoft.com/fwlink/?linkid=2370805' | Select-String '^HTTP|^Location|Length' | Out-String -Width 300 | Write-Host
Get-Process *copilot*, *edgeupdate* -ErrorAction SilentlyContinue | Select-Object Name, Path | Out-String -Width 300 | Write-Host
Write-Host '--- END'
