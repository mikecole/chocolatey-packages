$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition
$folder = "$(Get-Content -LiteralPath (Join-Path $tools 'folder.txt') -Encoding UTF8 -ErrorAction SilentlyContinue)".Trim()
if (-not $folder) { $folder = Join-Path (Get-ToolsLocation) 'LunaTranslator' }

# Close a running LunaTranslator, which keeps its files in use
$running = Get-Process | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Closing LunaTranslator.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

$programs = [Environment]::GetFolderPath('CommonPrograms')
Remove-Item "$programs\LunaTranslator.lnk", "$programs\LunaTranslator (Admin).lnk" -Force -ErrorAction SilentlyContinue

# It opens lunatranslator: links, and would leave them pointing to it
$link = 'HKCU:\Software\Classes\lunatranslator'
$command = Get-Item -LiteralPath "$link\shell\open\command" -ErrorAction SilentlyContinue
if ($command -and $command.GetValue('') -like "*$folder\*") { Remove-Item -LiteralPath $link -Recurse -Force }

# Remove the program, but not the user's settings and translations
foreach ($name in 'LICENSES', 'LunaTranslator', 'files', 'LunaTranslator.exe', 'LunaTranslator_admin.exe', 'LunaTranslator_debug.bat') {
  $item = Join-Path $folder $name
  if (Test-Path -LiteralPath $item) { Remove-Item -LiteralPath $item -Recurse -Force }
}
if (Test-Path -LiteralPath $folder) {
  if (Get-ChildItem -LiteralPath $folder -Force) { Write-Warning "Your settings are still in $folder" } else { Remove-Item -LiteralPath $folder -Force }
}
