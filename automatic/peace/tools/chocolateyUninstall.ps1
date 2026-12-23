$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

# Only the exe: Equalizer APO's config folder also holds the user's configurations
$exe = Get-Content (Join-Path $toolsDir 'installed-files.txt') -Encoding UTF8 | Select-Object -First 1
if ($exe -and (Test-Path -LiteralPath $exe)) { Remove-Item -LiteralPath $exe -Force }

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Peace.lnk'
if (Test-Path $shortcut) { Remove-Item $shortcut -Force }

# Peace itself adds a desktop shortcut on its first run, and more (also in Startup) if the user asks for them
$shell = New-Object -ComObject WScript.Shell
foreach ($folder in 'DesktopDirectory', 'Startup') {
  $path = [Environment]::GetFolderPath($folder)
  if (-not $path) { continue }
  Get-ChildItem -LiteralPath $path -Filter 'Peace*.lnk' -File -ErrorAction SilentlyContinue |
    Where-Object { $exe -and $shell.CreateShortcut($_.FullName).TargetPath -eq $exe } |
    Remove-Item -Force
}

Write-Host "Your Peace configurations were left in Equalizer APO's config folder. If Peace is still equalizing, remove its 'Include: peace.txt' line from config.txt there."
