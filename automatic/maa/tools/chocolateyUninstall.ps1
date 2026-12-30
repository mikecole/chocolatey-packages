$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition
$folder = "$(Get-Content -LiteralPath (Join-Path $tools 'folder.txt') -Encoding UTF8 -ErrorAction SilentlyContinue)".Trim()
if (-not $folder) { $folder = Join-Path (Get-ToolsLocation) 'MAA' }

# Close a running MAA. Windows can keep the program file locked for a moment after that
$program = Join-Path $folder 'MAA.exe'
for ($i = 0; Test-Path -LiteralPath $program; $i++) {
  $running = Get-Process MAA, MAA.Updater -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
  if ($running) {
    Write-Warning 'Closing MAA.'
    $running | Stop-Process -Force -ErrorAction SilentlyContinue
    $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
  }
  try { Remove-Item -LiteralPath $program -Force } catch { if ($i -ge 15) { throw } else { Start-Sleep -Seconds 1 } }
}

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\MAA.lnk" -Force -ErrorAction SilentlyContinue
if (Test-Path -LiteralPath (Join-Path $folder 'MaaCore.dll')) { Remove-Item -LiteralPath $folder -Recurse -Force }
