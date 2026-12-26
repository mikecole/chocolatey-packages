$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$installer = Join-Path $toolsDir 'opencodecs_0.85.17777.exe'

# The installer is in the package: see VERIFICATION.txt
$packageArgs = @{
  packageName    = 'opencodecs'
  fileType       = 'exe'
  file           = $installer
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Xiph.Org Open Codecs*'
}

Install-ChocolateyInstallPackage @packageArgs
Remove-Item $installer -Force -ErrorAction SilentlyContinue
