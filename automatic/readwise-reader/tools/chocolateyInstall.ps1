$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has Readwise Reader for 64-bit Windows only.' }

$packageArgs = @{
  packageName    = 'readwise-reader'
  fileType       = 'exe'
  url64bit       = 'https://github.com/readwiseio/reader-desktop-releases/releases/download/reader-desktop-v0.1.3269/Reader_0.1.3269_x64-setup.exe'
  checksum64     = 'd68517c91e2f7b236eee2bb3e4fcdd1455a5cfd7ad6a47450a7c5d0c90dfe51f'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Reader'
}

# The app can be newer than this package
# Other programs are called Reader too
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName | Where-Object { $_.Publisher -match 'readwise' -or $_.InstallLocation -like "*$env:LOCALAPPDATA\Reader*" }
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+' } | ForEach-Object { [version] $Matches[0] } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '0.1.3269' -and -not $env:ChocolateyForce) {
  Write-Host "Readwise Reader $installed is already installed."
  return
}

# The installer can't replace files that are in use
$running = Get-Process | Where-Object { $_.Path -like "$env:LOCALAPPDATA\Reader\*" }
if ($running) {
  Write-Warning 'Closing Readwise Reader.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Install-ChocolateyPackage @packageArgs
