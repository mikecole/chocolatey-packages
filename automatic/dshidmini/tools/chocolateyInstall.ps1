$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'DsHidMini is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'dshidmini'
  fileType       = 'msi'
  url64bit       = 'https://github.com/nefarius/DsHidMini/releases/download/setup-v3.28.0/Nefarius_DsHidMini_Drivers_x64_arm64_v3.28.0.msi'
  checksum64     = '3ec1dd2044ac87a1dde0f333569f292827f49c1382b6f620723b3c46153782ad'
  checksumType64 = 'sha256'
  # A silent install opens a web page afterwards, unless it thinks that it has its own window
  silentArgs     = "/qn /norestart WIXSHARP_MANAGED_UI_HANDLE=0 /l*v `"$env:TEMP\dshidmini.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 1641, 3010)
  softwareName   = 'Nefarius DsHidMini Driver*'
}

# The app can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+' } | ForEach-Object { [version] $Matches[0] } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '3.28.0' -and -not $env:ChocolateyForce) {
  Write-Host "DsHidMini $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
