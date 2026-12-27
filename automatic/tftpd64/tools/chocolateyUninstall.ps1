$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition
$folder = "$(Get-Content -LiteralPath (Join-Path $tools 'folder.txt') -Encoding UTF8 -ErrorAction SilentlyContinue)".Trim()
if (-not $folder) { $folder = Join-Path (Get-ToolsLocation) 'Tftpd64' }

# Close a running Tftpd64. Windows can keep the program file locked for a moment after that
$program = Join-Path $folder 'tftpd64.exe'
for ($i = 0; Test-Path -LiteralPath $program; $i++) {
  $running = Get-Process tftpd64 -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $program }
  if ($running) {
    Write-Warning 'Closing Tftpd64.'
    $running | Stop-Process -Force -ErrorAction SilentlyContinue
    $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
  }
  try { Remove-Item -LiteralPath $program -Force } catch { if ($i -ge 15) { throw } else { Start-Sleep -Seconds 1 } }
}

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\Tftpd64.lnk" -Force -ErrorAction SilentlyContinue
foreach ($file in 'tftpd64.exe', 'tftpd32.chm', 'tftpd32.ini', 'EUPL-EN.pdf') { Remove-Item -LiteralPath (Join-Path $folder $file) -Force -ErrorAction SilentlyContinue }
if ((Test-Path -LiteralPath $folder) -and -not (Get-ChildItem -LiteralPath $folder -Force)) { Remove-Item -LiteralPath $folder -Force }
