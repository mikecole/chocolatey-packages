$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'BatteryHub.lnk'
if (Test-Path $shortcut) { Remove-Item $shortcut -Force }

# Added by BatteryHub's own "start with Windows" setting. Only remove entries that start this copy.
$run = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
$exe = Join-Path $toolsDir 'BatteryHub.exe'
foreach ($name in 'BatteryHub', 'BatteryHubRust') {
  $command = (Get-ItemProperty $run -Name $name -ErrorAction SilentlyContinue).$name
  if ($command -and $command.IndexOf($exe, [StringComparison]::OrdinalIgnoreCase) -ge 0) { Remove-ItemProperty $run -Name $name }
}
