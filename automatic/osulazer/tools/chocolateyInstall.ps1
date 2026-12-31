$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'osu!(lazer) is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'osulazer'
  fileType       = 'exe'
  url64bit       = 'https://github.com/ppy/osu/releases/download/2026.1231.0-lazer/install.exe'
  checksum64     = '2a1939f482e52004b188e0b2f6d9f0ee880f2eb9b84c0d7517ad3a679388950a'
  checksumType64 = 'sha256'
  silentArgs     = '--silent'
  validExitCodes = @(0)
  softwareName   = 'osu!*'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\osulazer' -ErrorAction SilentlyContinue
$installed = $keys | Where-Object { $_.DisplayVersion -match '^(\d+(\.\d+)+)' } | ForEach-Object { [version] $Matches[1] } | Select-Object -First 1
if ($installed -and $installed -ge [version] '2026.1231.0' -and -not $env:ChocolateyForce) {
  Write-Host "osu!(lazer) $installed is already installed."
  return
}

# The installer can't replace files that are in use
$running = Get-Process | Where-Object { $_.Path -like "$env:LOCALAPPDATA\osulazer\*" }
if ($running) {
  Write-Warning 'Closing osu!(lazer).'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Install-ChocolateyPackage @packageArgs
