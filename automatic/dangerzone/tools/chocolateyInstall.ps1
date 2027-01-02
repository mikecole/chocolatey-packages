$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has Dangerzone for 64-bit Windows only.' }

$packageArgs = @{
  packageName    = 'dangerzone'
  fileType       = 'msi'
  url64bit       = 'https://github.com/freedomofpress/dangerzone/releases/download/v0.11.2/Dangerzone-0.11.2.msi'
  checksum64     = 'c0a97efde36d3197183999844bd6d135ba6cb0cfc0a818543a65f4d4c6f56696'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\dangerzone.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 1641, 3010)
  softwareName   = 'Dangerzone*'
}

# The app can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+' } | ForEach-Object { [version] $Matches[0] } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '0.11.2' -and -not $env:ChocolateyForce) {
  Write-Host "Dangerzone $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
