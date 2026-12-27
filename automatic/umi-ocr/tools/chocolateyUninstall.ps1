$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition
$folder = "$(Get-Content -LiteralPath (Join-Path $tools 'folder.txt') -Encoding UTF8 -ErrorAction SilentlyContinue)".Trim()
if (-not $folder) { $folder = Join-Path (Get-ToolsLocation) 'Umi-OCR' }

$running = Get-Process Umi-OCR, RapidOCR-json -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Closing Umi-OCR. Start it again afterwards.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\Umi-OCR.lnk" -Force -ErrorAction SilentlyContinue
if (Test-Path -LiteralPath (Join-Path $folder 'Umi-OCR.exe')) { Remove-Item -LiteralPath $folder -Recurse -Force }
