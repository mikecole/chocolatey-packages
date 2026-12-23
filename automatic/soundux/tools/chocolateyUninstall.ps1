$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Soundux*'
if ($keys.Count -eq 0) {
  Write-Warning 'Soundux is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

$packageArgs = @{
  packageName    = 'soundux'
  fileType       = 'exe'
  file           = $keys[0].UninstallString.Trim('"')
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART'
  validExitCodes = @(0)
}

Uninstall-ChocolateyPackage @packageArgs
