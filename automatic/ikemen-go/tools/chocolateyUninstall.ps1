$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition
$folder = "$(Get-Content -LiteralPath (Join-Path $tools 'folder.txt') -Encoding UTF8 -ErrorAction SilentlyContinue)".Trim()
if (-not $folder) { $folder = Join-Path (Get-ToolsLocation) 'Ikemen-GO' }

# Close a running Ikemen GO. Windows can keep the program file locked for a moment after that
$program = Join-Path $folder 'Ikemen_GO.exe'
for ($i = 0; Test-Path -LiteralPath $program; $i++) {
  $running = Get-Process Ikemen_GO -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $program }
  if ($running) {
    Write-Warning 'Closing Ikemen GO.'
    $running | Stop-Process -Force -ErrorAction SilentlyContinue
    $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
  }
  try { Remove-Item -LiteralPath $program -Force } catch { if ($i -ge 15) { throw } else { Start-Sleep -Seconds 1 } }
}

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\Ikemen GO.lnk" -Force -ErrorAction SilentlyContinue

# Remove the files of the engine, but not those that the user added or changed
foreach ($line in Get-Content -LiteralPath (Join-Path $tools 'files.txt') -Encoding UTF8) {
  $hash, $name = $line -split ' ', 2
  $file = Join-Path $folder $name
  if ((Test-Path -LiteralPath $file) -and (Get-FileHash -LiteralPath $file).Hash -eq $hash) { Remove-Item -LiteralPath $file -Force }
}
if (Test-Path -LiteralPath $folder) {
  Get-ChildItem -LiteralPath $folder -Recurse -Directory -Force | Sort-Object { $_.FullName.Length } -Descending |
    Where-Object { -not (Get-ChildItem -LiteralPath $_.FullName -Force) } | ForEach-Object { Remove-Item -LiteralPath $_.FullName -Force }
  if (Get-ChildItem -LiteralPath $folder -Force) { Write-Warning "Your own files are still in $folder" } else { Remove-Item -LiteralPath $folder -Force }
}
