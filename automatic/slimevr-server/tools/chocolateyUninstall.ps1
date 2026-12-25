$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
. (Join-Path $toolsDir 'helpers.ps1')

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'SlimeVR Server.lnk'
if (Test-Path $shortcut) { Remove-Item $shortcut -Force }

$firewall = Join-Path $toolsDir 'SlimeVR\firewall_uninstall.bat'
if (Test-Path $firewall) { cmd.exe /c "`"$firewall`" < nul" | Out-Null }

$steamVR = Get-SteamVRFolder
if ($steamVR) {
  $driver = Join-Path $steamVR 'drivers\slimevr'
  try { if (Test-Path $driver) { Remove-Item $driver -Recurse -Force } }
  catch { Write-Warning "Could not remove the SteamVR driver. Close SteamVR and delete $driver" }
}
