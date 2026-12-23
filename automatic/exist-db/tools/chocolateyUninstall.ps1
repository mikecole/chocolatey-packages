$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
. (Join-Path $toolsDir 'helpers.ps1')

Assert-NotRunning 'uninstall'

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'eXist-db Launcher.lnk'
if (Test-Path $shortcut) { Remove-Item $shortcut -Force }

# Remove only what the package installed, and keep configuration files the user has changed
$installed = Get-Installed
foreach ($path in $installed.Keys) {
  $target = Join-Path $appDir $path
  if (-not (Test-Path -LiteralPath $target)) { continue }
  if ($path -like 'etc\*' -and (Get-Hash $target) -ne $installed[$path]) { continue }
  Remove-Item -LiteralPath $target -Force
}
if (Test-Path -LiteralPath $manifest) { Remove-Item -LiteralPath $manifest -Force }

if (Test-Path -LiteralPath $appDir) {
  # Clear the folders that are now empty, deepest first
  Get-ChildItem -LiteralPath $appDir -Recurse -Directory -Force | Sort-Object { $_.FullName.Length } -Descending |
    Where-Object { -not (Get-ChildItem -LiteralPath $_.FullName -Force) } | Remove-Item -Force

  if (Get-ChildItem -LiteralPath $appDir -Force) {
    Write-Warning "Your databases, logs and changed settings were left in $appDir. Delete that folder if you no longer need them."
  } else {
    Remove-Item -LiteralPath $appDir -Force
  }
}
