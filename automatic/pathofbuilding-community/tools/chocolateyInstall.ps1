$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'pathofbuilding-community'
  fileType       = 'exe'
  url            = 'https://github.com/PathOfBuildingCommunity/PathOfBuilding/releases/download/v2.69.1/PathOfBuildingCommunity-Setup.exe'
  checksum       = 'dc20c0aa87cdba8c31485c5c988d560524103801eb2e09ebf5a2d711c448ac93'
  checksumType   = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Path of Building Community'
}

# The app updates itself, so it can be newer than this package
$manifest = "$env:APPDATA\Path of Building Community\manifest.xml"
$installed = if ((Test-Path -LiteralPath $manifest) -and (Get-Content -LiteralPath $manifest -Raw) -match '<Version[^>]*\snumber="(\d+(\.\d+)+)"') { [version] $Matches[1] }
if ($installed -and $installed -ge [version] '2.69.1' -and -not $env:ChocolateyForce) {
  Write-Host "Path of Building Community $installed is already installed."
  return
}

# The installer can't replace files that are in use
$running = Get-Process | Where-Object { $_.Path -like "$env:APPDATA\Path of Building Community\*" }
if ($running) {
  Write-Warning 'Closing Path of Building Community.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Install-ChocolateyPackage @packageArgs
