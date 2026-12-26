$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Comfy Desktop is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'comfyui-desktop'
  fileType       = 'exe'
  url64bit       = 'https://download.todesktop.com/241130tqe9q3y/Comfy%20Desktop%20Setup%201.4.0%20-%20Build%202612235e8f4sqz4-x64.exe'
  checksum64     = '16d44e2171111a7af57bbd9d51b9b827b18bd7b8371cc55bd3384892bccd3b81094fcc3cb1ef39fe4ba39fd6555d2be629413820cc783f6a6f623943276d7c7b'
  checksumType64 = 'sha512'
  silentArgs     = '/S /currentuser'
  validExitCodes = @(0)
  softwareName   = 'Comfy *'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName | Where-Object { $_.Publisher -like 'Comfy Org*' }
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '1.4.0' -and -not $env:ChocolateyForce) {
  Write-Host "Comfy Desktop $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
