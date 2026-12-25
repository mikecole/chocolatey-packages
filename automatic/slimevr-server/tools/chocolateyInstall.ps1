$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
. (Join-Path $toolsDir 'helpers.ps1')

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'SlimeVR Server is only available for 64-bit Windows.' }

# The publisher's installer has no silent mode. This does the same steps: the server, its own copy of Java,
# the firewall rules and, when SteamVR is installed, the driver for it.
$server = @{
  packageName    = 'slimevr-server'
  unzipLocation  = Join-Path $toolsDir 'SlimeVR'
  url64bit       = 'https://github.com/SlimeVR/SlimeVR-Server/releases/download/v21.1.0/SlimeVR-win64.zip'
  checksum64     = '44e6ba40bd4f15205648818e318f50ed8f049b3b80d577a227aeef08f4d8c100'
  checksumType64 = 'sha256'
}
$java = @{
  packageName    = 'slimevr-server-java'
  unzipLocation  = Join-Path $toolsDir 'java'
  url64bit       = 'https://github.com/adoptium/temurin17-binaries/releases/download/jdk-17.0.21.1%2B2/OpenJDK17U-jre_x64_windows_hotspot_17.0.21.1_2.zip'
  checksum64     = '739d8f2fd286dc2736d55cc8c9260980baefd275ad48cda242335bb0f08e0795'
  checksumType64 = 'sha256'
}
$driver = @{
  packageName    = 'slimevr-server-driver'
  unzipLocation  = Join-Path $toolsDir 'driver'
  url64bit       = 'https://github.com/SlimeVR/SlimeVR-OpenVR-Driver/releases/download/v6.0.0/slimevr-openvr-driver-win64.zip'
  checksum64     = '6b86598f1f9285014c89447e6b82c3ef59dae428127437fd06d5b8e1054d632b'
  checksumType64 = 'sha256'
}

# An earlier version's files must not mix with the new ones
$server, $java, $driver | ForEach-Object { if (Test-Path $_.unzipLocation) { Remove-Item $_.unzipLocation -Recurse -Force } }

Install-ChocolateyZipPackage @server
$exe = Join-Path $server.unzipLocation 'SlimeVR.exe'
if (-not (Test-Path $exe)) { throw "$exe not found in the archive" }

# SlimeVR looks for Java in its jre folder first
Install-ChocolateyZipPackage @java
$jre = Get-ChildItem $java.unzipLocation -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'bin\java.exe') } | Select-Object -First 1
if (-not $jre) { throw 'java.exe not found in the Java archive' }
Move-Item $jre.FullName (Join-Path $server.unzipLocation 'jre')
Remove-Item $java.unzipLocation -Recurse -Force -ErrorAction SilentlyContinue

# No shims, just a Start menu shortcut. Search only this folder: the java folder can still be in use for
# a moment, for example by an antivirus program, and then reading it fails.
Get-ChildItem $server.unzipLocation -Filter '*.exe' -Recurse | ForEach-Object { New-Item "$($_.FullName).ignore" -ItemType File -Force | Out-Null }
$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'SlimeVR Server.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe -WorkingDirectory $server.unzipLocation

# The trackers connect over the network. The publisher's script skips rules that exist already.
Write-Host 'Adding the firewall rules for the trackers'
cmd.exe /c "`"$(Join-Path $server.unzipLocation 'firewall.bat')`" < nul" | Out-Null

$steamVR = Get-SteamVRFolder
if ($steamVR) {
  Install-ChocolateyZipPackage @driver
  $target = Join-Path $steamVR 'drivers\slimevr'
  try {
    if (Test-Path $target) { Remove-Item $target -Recurse -Force }
    Copy-Item (Join-Path $driver.unzipLocation 'slimevr') $target -Recurse
    Write-Host "Installed the SteamVR driver to $target"
  } catch {
    Write-Warning "The SteamVR driver could not be installed: $_"
    Write-Warning 'Close SteamVR, then run: choco install slimevr-server --force'
  }
  Remove-Item $driver.unzipLocation -Recurse -Force
} else {
  Write-Warning 'SteamVR was not found, so its driver was not installed. If you install SteamVR later, run: choco install slimevr-server --force'
}
