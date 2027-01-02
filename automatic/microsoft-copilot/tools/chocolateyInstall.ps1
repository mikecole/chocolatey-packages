$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has Microsoft Copilot for 64-bit Windows only.' }
if ('ARM64' -in $env:PROCESSOR_ARCHITECTURE, $env:PROCESSOR_ARCHITEW6432) { throw 'This package has Microsoft Copilot for Intel and AMD processors only, not for ARM.' }

$packageArgs = @{
  packageName    = 'microsoft-copilot'
  fileType       = 'msi'
  url64bit       = 'https://download.microsoft.com/download/e63db72c-25b4-4b7f-b847-319fa74cc370/CopilotStableEnterpriseX64.msi'
  checksum64     = '28fd634329b7414eaef7042fb12db31fa3bba5e2317a144d0a79eb3eeca128ac'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\microsoft-copilot.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 1641, 3010)
  softwareName   = 'Copilot'
}

# The app can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+' } | ForEach-Object { [version] $Matches[0] } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '159.0.4402.78' -and -not $env:ChocolateyForce) {
  Write-Host "Microsoft Copilot $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs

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
