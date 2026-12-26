$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'btop4win is only available for 64-bit Windows.' }

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$packageArgs = @{
  packageName    = 'btop4win'
  url64bit       = 'https://github.com/aristocratos/btop4win/releases/download/v1.0.5/btop4win-x64.zip'
  checksum64     = '8275899f02ddc82523f23356836a427c9bba996ca17ef24057a1020dbcd3e951'
  checksumType64 = 'sha256'
  unzipLocation  = $toolsDir
}

# The download has its own settings file, which would replace the user's
$settings = Join-Path $toolsDir 'btop4win\btop.conf'
$saved = if (Test-Path -LiteralPath $settings) { [IO.File]::ReadAllBytes($settings) }

Install-ChocolateyZipPackage @packageArgs

if ($saved) { [IO.File]::WriteAllBytes($settings, $saved) }

# Chocolatey already makes the btop4win command
Install-BinFile -Name 'btop' -Path (Join-Path $toolsDir 'btop4win\btop4win.exe')
