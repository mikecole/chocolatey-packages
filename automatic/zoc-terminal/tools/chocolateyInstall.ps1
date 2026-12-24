$ErrorActionPreference = 'Stop'

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
. "$toolsDir\helpers.ps1"
Assert-ZocClosed

$packageArgs = @{
  packageName    = 'zoc-terminal'
  url64bit       = 'https://www.emtec.com/downloads/zoc/zoc9051_x64.exe'
  checksum64     = '99a6cc5ef1ff72e04dd0f147302207381659ccbbf9ddde15c683d25c6c4d0062'
  checksumType64 = 'sha256'
  fileFullPath   = "$toolsDir\zocsetup.exe"
}

Get-ChocolateyWebFile @packageArgs

# The setup's built-in silent mode (/zocdefaultsilentsetup) stops at the data folder page, so silentsetup.ini
# answers its pages instead. The setup reads that file from the folder that it is in.
try {
  Push-Location $toolsDir
  $installArgs = @{
    packageName    = 'zoc-terminal'
    fileType       = 'exe'
    file           = "$toolsDir\zocsetup.exe"
    silentArgs     = '/silentsetup'
    validExitCodes = @(0)
  }
  Install-ChocolateyInstallPackage @installArgs
} finally {
  Pop-Location
  Remove-Item "$toolsDir\zocsetup.exe" -Force -ErrorAction SilentlyContinue
}

if (-not (Get-ZocKey)) { throw 'ZOC did not install' }
