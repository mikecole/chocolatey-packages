$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Brave Origin is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'brave-origin'
  fileType       = 'exe'
  url64bit       = 'https://github.com/brave/brave-browser/releases/download/v1.101.68/BraveOriginStandaloneSilentSetup.exe'
  checksum64     = '7d89b34819bd45f7aa324741c70d6ea42dfa1c483b6fbcb878fde423165251ed'
  checksumType64 = 'sha256'
  silentArgs     = ''
  validExitCodes = @(0)
  softwareName   = 'Brave Origin'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
# Windows shows the version with the one of Chromium in front, such as 159.1.101.68
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+\.(\d+\.\d+\.\d+)$' } | ForEach-Object { [version] $Matches[1] } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '1.101.68' -and -not $env:ChocolateyForce) {
  Write-Host "Brave Origin $installed is already installed."
  return
}

# The installer can't replace files that are in use
$running = Get-Process | Where-Object { $_.Path -like "$env:LOCALAPPDATA\BraveSoftware\Brave-Origin\*" }
if ($running) {
  Write-Warning 'Closing Brave Origin.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Install-ChocolateyPackage @packageArgs
