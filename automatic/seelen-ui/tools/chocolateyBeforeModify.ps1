# Seelen UI hides the Windows taskbar. It only shows it again when it closes by itself, but the installer and the uninstaller just stop it
$running = @(Get-Process 'seelen-ui' -ErrorAction SilentlyContinue | Where-Object { $_.Path })
if ($running) {
  Write-Warning 'Closing Seelen UI. Start it again after an upgrade.'
  $slu = Join-Path (Split-Path $running[0].Path) 'slu.exe'
  if (Test-Path -LiteralPath $slu) {
    try { & $slu quit 2>&1 | Out-Null } catch { Write-Verbose "$_" }
    for ($i = 0; $i -lt 20 -and (Get-Process 'seelen-ui', 'slu-service' -ErrorAction SilentlyContinue); $i++) { Start-Sleep -Seconds 1 }
  }
}
