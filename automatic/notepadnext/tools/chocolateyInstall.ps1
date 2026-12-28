$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Notepad Next is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'notepadnext'
  fileType       = 'exe'
  url64bit       = 'https://github.com/dail8859/NotepadNext/releases/download/v0.15/NotepadNext-v0.15-Installer.exe'
  checksum64     = 'e867a0809a5b99272f60e2207852165e3d7939656157784d648fec7acfef3d1e'
  checksumType64 = 'sha256'
  silentArgs     = '/allusers /S'
  validExitCodes = @(0)
  softwareName   = 'Notepad Next*'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '0.15' -and -not $env:ChocolateyForce) {
  Write-Host "Notepad Next $installed is already installed."
  return
}

# Update a copy that is installed for the current user only where it is, instead of adding a second one
if ($keys | Where-Object { $_.PSPath -match 'HKEY_CURRENT_USER' }) { $packageArgs.silentArgs = $packageArgs.silentArgs -replace '/allusers', '/currentuser' }

# The installer can't replace files that are in use, and closing the app could lose changes that aren't saved
if (Get-Process 'NotepadNext' -ErrorAction SilentlyContinue) { throw 'Notepad Next is running. Save your files, close Notepad Next and try again.' }

# The installer starts the uninstaller of the previous version without waiting for it, and that can delete the new files. Without
# this value it doesn't start it, and only empties the folder itself
$keys | Remove-ItemProperty -Name 'QuietUninstallString' -ErrorAction SilentlyContinue

Install-ChocolateyPackage @packageArgs
