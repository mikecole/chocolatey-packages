$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Everywhere is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'everywhere'
  fileType       = 'exe'
  url64bit       = 'https://github.com/Sylinko/Everywhere/releases/download/v0.9.0/Everywhere-Windows-x64-Setup-v0.9.0.exe'
  checksum64     = '31dca35f8c17d124d2950e4f3f1d24f7faa2f34c48bac27f9d3098f2d145b153'
  checksumType64 = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0)
  softwareName   = 'Everywhere'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '0.9.0' -and -not $env:ChocolateyForce) {
  Write-Host "Everywhere $installed is already installed."
  return
}

# The installer can't replace files that are in use
$running = Get-Process | Where-Object { $_.Path -like "$env:ProgramFiles\Everywhere\*" }
if ($running) {
  Write-Warning 'Closing Everywhere.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Install-ChocolateyPackage @packageArgs
