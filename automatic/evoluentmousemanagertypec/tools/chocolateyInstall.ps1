$ErrorActionPreference = 'Stop'

if (Get-UninstallRegistryKey -SoftwareName 'Evoluent Mouse Manager*' | Where-Object { [version] $_.DisplayVersion -gt [version] '6.0.3.0' }) {
  throw 'A newer Evoluent Mouse Manager, for VerticalMouse 4 and D, is installed. Uninstall it first: the two cannot be installed together.'
}

$packageArgs = @{
  packageName    = 'evoluentmousemanagertypec'
  fileType       = 'msi'
  url            = 'https://evoluent.com/download/EvoSetup-6.0.3.0.msi'
  checksum       = 'd04f5327010c285cbffe7f6ae0173e1a52fa66591ad45c28c77505a6835c848d'
  checksumType   = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$(Join-Path $env:TEMP 'evoluentmousemanagertypec.MsiInstall.log')`""
  validExitCodes = @(0, 3010, 1641)
  softwareName   = 'Evoluent Mouse Manager*'
}

Install-ChocolateyPackage @packageArgs
