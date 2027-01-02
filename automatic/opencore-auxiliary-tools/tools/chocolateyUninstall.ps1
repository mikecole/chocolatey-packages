$ErrorActionPreference = 'Stop'

Remove-Item -LiteralPath (Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'OpenCore Auxiliary Tools.lnk') -Force -ErrorAction SilentlyContinue

# The app links .plist files to itself when it starts. Remove that again, but only if it still leads to this package's folder
$folder = [regex]::Escape((Split-Path -Parent $MyInvocation.MyCommand.Definition))
foreach ($classes in 'HKLM:\Software\Classes', 'HKCU:\Software\Classes') {
  $command = "$((Get-ItemProperty -LiteralPath "$classes\OCAuxiliaryTools\shell\open\command" -ErrorAction SilentlyContinue).'(default)')"
  if ($command -match $folder) { Remove-Item -LiteralPath "$classes\OCAuxiliaryTools" -Recurse -Force }

  $type = Get-Item -LiteralPath "$classes\.plist" -ErrorAction SilentlyContinue
  $icon = "$((Get-ItemProperty -LiteralPath "$classes\.plist\DefaultIcon" -ErrorAction SilentlyContinue).'(default)')"
  if (-not $type -or $icon -notmatch $folder) { continue }
  Remove-Item -LiteralPath "$classes\.plist\DefaultIcon" -Recurse -Force
  if ($type.GetValue('') -eq 'QtiASL') { $type.OpenSubKey('', $true).DeleteValue('', $false) }
  $type = Get-Item -LiteralPath "$classes\.plist"
  if ($type.ValueCount -eq 0 -and $type.SubKeyCount -eq 0) { Remove-Item -LiteralPath "$classes\.plist" -Force }
}
