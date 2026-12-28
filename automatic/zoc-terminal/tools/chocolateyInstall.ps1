$ErrorActionPreference = 'Stop'

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
. "$toolsDir\helpers.ps1"
Assert-ZocClosed

$packageArgs = @{
  packageName    = 'zoc-terminal'
  url64bit       = 'https://www.emtec.com/downloads/zoc/zoc9052_x64.exe'
  checksum64     = 'ec9b8dbb85d41ace2029d648de90d4f0a413201b4fe21deb208844972f9c97c6'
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
