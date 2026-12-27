$ErrorActionPreference = 'Stop'

foreach ($name in 'MuJoCo Simulate', 'MuJoCo Studio') {
  $shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) "$name.lnk"
  if (Test-Path -LiteralPath $shortcut) { Remove-Item -LiteralPath $shortcut -Force }
}
