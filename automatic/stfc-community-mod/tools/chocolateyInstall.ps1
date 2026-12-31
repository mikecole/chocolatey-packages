$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition
. "$tools\helpers.ps1"

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'STFC Community Mod is only available for 64-bit Windows.' }

# --- Find the game ---
$usual = 'C:\Games\Star Trek Fleet Command\Star Trek Fleet Command\default\game'
$remembered = Get-RememberedFolder
$pp = Get-PackageParameters
$help = "choco install stfc-community-mod --params `"'/GameFolder:D:\Path\To\game'`""

if ($pp.GameFolder) {
  $folder = "$($pp.GameFolder)".Trim('"', "'", ' ').TrimEnd('\')
  if (-not [IO.Path]::IsPathRooted($folder) -or -not (Test-Path -LiteralPath (Join-Path $folder 'prime.exe'))) {
    throw "There is no prime.exe in $folder. /GameFolder has to be the full path of the folder with the game's prime.exe."
  }
} else {
  $folder = @($remembered, $usual) | Where-Object { $_ -and (Test-Path -LiteralPath (Join-Path $_ 'prime.exe')) } | Select-Object -First 1
  if (-not $folder) {
    throw ("Star Trek Fleet Command was not found in $((@($remembered, $usual) | Where-Object { $_ } | Select-Object -Unique) -join ' or '). " +
      "Install the game first, with its launcher. If it is in another folder, give the one with prime.exe: $help")
  }
}
Write-Host "Game folder: $folder"
Assert-GameClosed $folder

$file = Join-Path $folder 'version.dll'
$exists = Test-Path -LiteralPath $file
if ($exists -and -not (Test-ModFile $file)) {
  throw "$file is not from STFC Community Mod, so it was left alone. Move it away if you don't need it, and try again."
}

# --- Install the mod ---
# A newer one, such as a beta version, is from the user
$package = [version] $env:ChocolateyPackageVersion
if ($package.Revision -lt 0) { $package = [version] "$package.0" }
if ($exists -and -not $env:ChocolateyForce -and (Get-ModVersion $file) -gt $package) {
  Write-Host "STFC Community Mod $(Get-ModVersion $file) is already installed, which is newer than this package. Leaving it as it is."
  Set-RememberedFolder $folder
  return
}

$unpacked = Join-Path $tools 'unpacked'
$packageArgs = @{
  packageName    = 'stfc-community-mod'
  fileFullPath   = Join-Path $tools 'stfc-community-mod.zip'
  url64bit       = 'https://github.com/STFC-Mod/mod/releases/download/v2.0.0/stfc-community-mod.zip'
  checksum64     = 'bfed3932b79603e85b8724fc1d507a689f27d5cd4f8f03bb74d870ef28714c91'
  checksumType64 = 'sha256'
}
Get-ChocolateyWebFile @packageArgs
Get-ChocolateyUnzip -FileFullPath $packageArgs.fileFullPath -Destination $unpacked -PackageName $packageArgs.packageName
Remove-Item -LiteralPath $packageArgs.fileFullPath -Force

$new = Join-Path $unpacked 'version.dll'
if (-not (Test-ModFile $new)) { throw 'The download has unexpected contents' }
$hash = (Get-FileHash -LiteralPath $new -Algorithm SHA256).Hash

if ($exists -and -not $env:ChocolateyForce -and (Get-ModVersion $file) -eq (Get-ModVersion $new) -and
    (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -ne $hash) {
  # The project shares fixed files on Discord after game updates, and they can have the same version number
  Write-Warning "$file has the same version as this package, but is a different file, such as a hotfix from Discord. It was left alone. To replace it: choco install stfc-community-mod --force"
} else {
  Assert-GameClosed $folder
  Copy-Item -LiteralPath $new -Destination $file -Force
  if (-not (Test-Path -LiteralPath $file) -or (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -ne $hash) {
    throw "$file is missing or different after copying it. A virus scanner may have blocked it."
  }
  Write-Host "Installed $file. Start the game as usual to use the mod."
}
Remove-Item -LiteralPath $unpacked -Recurse -Force

Set-RememberedFolder $folder
if ($remembered -and $remembered -ne $folder -and (Test-ModFile (Join-Path $remembered 'version.dll'))) {
  Write-Warning "The mod is also still in $remembered. This package no longer updates or removes it there."
}
