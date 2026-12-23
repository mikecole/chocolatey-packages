$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

$startMenu = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'WinPython'
if (Test-Path $startMenu) { Remove-Item $startMenu -Recurse -Force }

$appDir = Get-Content (Join-Path $toolsDir 'install-dir.txt') -Encoding UTF8 | Select-Object -First 1
if (-not $appDir -or -not (Test-Path -LiteralPath $appDir)) {
  Write-Warning 'WinPython is already uninstalled'
  return
}

# Remove what came in the zip. Anything else in the folder is the user's.
foreach ($name in 'python', 'scripts', 'wheelhouse', 'license.txt', 'notebooks\docs\README.txt') {
  $path = Join-Path $appDir $name
  if (Test-Path -LiteralPath $path) { Remove-Item -LiteralPath $path -Recurse -Force }
}
Get-ChildItem -LiteralPath $appDir -Filter '*.exe' -File | Remove-Item -Force

if (Get-ChildItem -LiteralPath $appDir -Recurse -Force -File) {
  Write-Warning "Your own files were left in $appDir. Delete that folder if you no longer need them."
} else {
  Remove-Item -LiteralPath $appDir -Recurse -Force
}
