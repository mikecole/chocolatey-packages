$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition
$folder = "$(Get-Content -LiteralPath (Join-Path $tools 'folder.txt') -Encoding UTF8 -ErrorAction SilentlyContinue)".Trim()
if (-not $folder) { $folder = Join-Path (Get-ToolsLocation) 'HMCL' }
$program = Join-Path $folder 'HMCL.exe'

# Close a running HMCL. It runs in Java, which keeps the program file in use
$running = @(Get-Process java, javaw, HMCL -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowTitle -like 'Hello Minecraft! Launcher*' -or $_.Path -eq $program })
if ($running) {
  Write-Warning 'Closing HMCL.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\Hello Minecraft! Launcher.lnk" -Force -ErrorAction SilentlyContinue
if (Test-Path -LiteralPath $program) { Remove-Item -LiteralPath $program -Force }

# Java libraries that HMCL downloads again when it needs them
$libraries = Join-Path $folder '.hmcl\dependencies'
if (Test-Path -LiteralPath $libraries) { Remove-Item -LiteralPath $libraries -Recurse -Force }

# Leave the user's settings and games
if (Test-Path -LiteralPath $folder) {
  Get-ChildItem -LiteralPath $folder -Recurse -Directory -Force | Sort-Object { $_.FullName.Length } -Descending |
    Where-Object { -not (Get-ChildItem -LiteralPath $_.FullName -Force) } | ForEach-Object { Remove-Item -LiteralPath $_.FullName -Force }
  if (Get-ChildItem -LiteralPath $folder -Force) { Write-Warning "Your settings and games are still in $folder" } else { Remove-Item -LiteralPath $folder -Force }
}
