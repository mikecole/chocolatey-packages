$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition
$folder = "$(Get-Content -LiteralPath (Join-Path $tools 'folder.txt') -Encoding UTF8 -ErrorAction SilentlyContinue)".Trim()
if (-not $folder) { $folder = Join-Path (Get-ToolsLocation) 'Umi-OCR' }

# Close a running Umi-OCR. Windows can keep the program file locked for a moment after that
$program = Join-Path $folder 'Umi-OCR.exe'
for ($i = 0; Test-Path -LiteralPath $program; $i++) {
  $running = Get-Process Umi-OCR, RapidOCR-json -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
  if ($running) {
    Write-Warning 'Closing Umi-OCR.'
    $running | Stop-Process -Force -ErrorAction SilentlyContinue
    $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
  }
  try { Remove-Item -LiteralPath $program -Force } catch { if ($i -ge 15) { throw } else { Start-Sleep -Seconds 1 } }
}

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\Umi-OCR.lnk" -Force -ErrorAction SilentlyContinue
if (Test-Path -LiteralPath (Join-Path $folder 'UmiOCR-data\main.py')) { Remove-Item -LiteralPath $folder -Recurse -Force }
