$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Mister Download Manager is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'misterdownloadmanager'
  fileType       = 'exe'
  url64bit       = 'https://github.com/anefzaoui/misterdownloadmanager/releases/download/v0.6.1/MisterDownloadManager-0.6.1-setup.exe'
  checksum64     = 'f459d0f181af30eeff4e6d21de6fc1f7a16a0ee0714e7953e48ed53c8a863e37'
  checksumType64 = 'sha256'
  # Without /ALLUSERS it is installed for the current user only. !startup: don't start it with Windows
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /ALLUSERS /MERGETASKS="!startup"'
  validExitCodes = @(0)
  softwareName   = 'Mister Download Manager'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '0.6.1' -and -not $env:ChocolateyForce) {
  Write-Host "Mister Download Manager $installed is already installed."
  return
}

# Update a copy that is installed for the current user only where it is, instead of adding a second one
if ($keys | Where-Object { $_.PSPath -match 'HKEY_CURRENT_USER' }) { $packageArgs.silentArgs = $packageArgs.silentArgs -replace '/ALLUSERS', '/CURRENTUSER' }

Install-ChocolateyPackage @packageArgs
