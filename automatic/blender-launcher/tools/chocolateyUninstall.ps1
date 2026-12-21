$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Blender Launcher.lnk'
if (Test-Path $shortcut) { Remove-Item $shortcut -Force }

# When it runs, Blender Launcher adds itself to the current user's Apps & features list.
# Remove that entry if it points at this package's copy.
$arpKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\VictorIX.BlenderLauncher'
if (Test-Path $arpKey) {
  $location = (Get-ItemProperty $arpKey).InstallLocation
  if ($location -and ($location.TrimEnd('\') -eq $toolsDir.TrimEnd('\'))) {
    Remove-Item $arpKey -Recurse -Force
  }
}
