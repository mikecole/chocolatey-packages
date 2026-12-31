$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Moonfin is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'moonfin'
  fileType       = 'exe'
  url64bit       = 'https://github.com/Moonfin-Client/Moonfin-Core/releases/download/3.2.0/Moonfin_Windows_v3.2.0.exe'
  checksum64     = '85b39f6c57c0c6034196052bcfb1a703a6429a7bb5e657d6f168d7abe9c892ec'
  checksumType64 = 'sha256'
  silentArgs     = '/ALLUSERS /VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0)
  softwareName   = 'Moonfin*'
}

$urlArm64      = 'https://github.com/Moonfin-Client/Moonfin-Core/releases/download/3.2.0/Moonfin_WindowsARM64_v3.2.0.exe'
$checksumArm64 = 'c44d79531c52a83d00c2dd0e0a1a93775f9f6497725022bef4d7e28016e0a0bd'

# 12 is ARM64
if (@(Get-CimInstance Win32_Processor)[0].Architecture -eq 12) {
  $packageArgs.url64bit   = $urlArm64
  $packageArgs.checksum64 = $checksumArm64
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '3.2.0' -and -not $env:ChocolateyForce) {
  Write-Host "Moonfin $installed is already installed."
  return
}

# Update a copy that is installed for the current user only where it is, instead of adding a second one
if ($keys | Where-Object { $_.PSPath -match 'HKEY_CURRENT_USER' }) { $packageArgs.silentArgs = $packageArgs.silentArgs -replace '/ALLUSERS', '/CURRENTUSER' }

# The installer can't replace files that are in use
$running = Get-Process Moonfin -ErrorAction SilentlyContinue
if ($running) {
  Write-Warning 'Closing Moonfin.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Install-ChocolateyPackage @packageArgs
