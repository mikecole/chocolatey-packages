$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'star-trek-fleet-command'
  fileType       = 'exe'
  url            = 'https://installer.launcher.xsolla.com/xlauncher-builds/launcher_builds/12715/7082/prod/installer.exe'
  checksum       = '9b3d1ccd361e7d9010c5af485292a9ec8726f655d86c06b3fffb40f2ef9a60b1'
  checksumType   = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
}

if (Get-OSArchitectureWidth -Compare 32) { throw 'Star Trek Fleet Command needs 64-bit Windows' }

# The installer always uses this folder in silent mode
$launcher = Join-Path $env:LOCALAPPDATA 'Star Trek Fleet Command\launcher.exe'
if (Test-Path -LiteralPath $launcher) {
  # The installer does nothing if the folder is in use, and the launcher updates itself
  Write-Host 'Star Trek Fleet Command is already installed. Its launcher updates itself.'
  return
}

Install-ChocolateyPackage @packageArgs

# The installer reports success even if it did nothing
if (-not (Test-Path -LiteralPath $launcher)) { throw "The installer did not install $launcher. Empty that folder if it has files, and try again" }
