$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Duet Display'
if ($keys.Count -eq 0) {
  Write-Warning 'Duet Display is already uninstalled'
  return
}
[array] $codes = $keys | ForEach-Object { if ("$($_.PSChildName) $($_.UninstallString)" -match '\{[0-9A-F]{8}(-[0-9A-F]{4}){3}-[0-9A-F]{12}\}') { $Matches[0] } } | Select-Object -Unique
if ($codes.Count -ne 1) { throw "Expected one install of Duet Display but found: $($keys.DisplayName -join ', ')" }

$packageArgs = @{
  packageName    = 'duetdisplay'
  fileType       = 'msi'
  silentArgs     = "$($codes[0]) /qn /norestart"
  validExitCodes = @(0, 1605, 1614, 1641, 3010)
}

Uninstall-ChocolateyPackage @packageArgs
