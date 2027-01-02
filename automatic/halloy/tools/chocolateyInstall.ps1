$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has Halloy for 64-bit Windows only.' }

$packageArgs = @{
  packageName    = 'halloy'
  fileType       = 'exe'
  url64bit       = 'https://github.com/squidowl/halloy/releases/download/2026.10.1/halloy-installer.exe'
  checksum64     = 'd0061a1e4253d2cc6e0fa62cf43bf5c9b9303f84426aaa7d3ea4099c6bb48c98'
  checksumType64 = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0)
  softwareName   = 'Halloy*'
}

# The app can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+' } | ForEach-Object { [version] $Matches[0] } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '2026.10.1' -and -not $env:ChocolateyForce) {
  Write-Host "Halloy $installed is already installed."
  return
}

# Versions before 2026.10 were an MSI for all users. The new installer asks whether to remove that, which nobody would see
$keys | Where-Object { $_.WindowsInstaller -eq 1 -and $_.Publisher -eq 'Squidowl' -and $_.PSChildName -match '^\{[0-9A-F-]{36}\}$' } | ForEach-Object {
  Write-Host "Removing the older Halloy $($_.DisplayVersion). Your settings stay."
  Uninstall-ChocolateyPackage -PackageName 'halloy' -FileType 'msi' -SilentArgs "$($_.PSChildName) /qn /norestart" -ValidExitCodes @(0, 1605, 1614, 1641, 3010) -File ''
}

Install-ChocolateyPackage @packageArgs
