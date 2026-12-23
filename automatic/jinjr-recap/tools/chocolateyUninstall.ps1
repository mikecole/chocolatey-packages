$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Jinjr Recap*'
if ($keys.Count -eq 0) {
  Write-Warning 'Jinjr Recap is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

$packageArgs = @{
  packageName    = 'jinjr-recap'
  fileType       = 'exe'
  file           = $keys[0].UninstallString.Trim('"')
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART'
  validExitCodes = @(0)
}

Uninstall-ChocolateyPackage @packageArgs
