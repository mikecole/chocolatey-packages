# Runs before an upgrade or uninstall. SlimeVR and the Java that it starts lock their files.
$folder = (Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'SlimeVR') + '\'

function Get-Running {
  Get-Process 'SlimeVR', 'java', 'SlimeVR-Bindings-Provider' -ErrorAction SilentlyContinue |
    Where-Object { $_.Path -and $_.Path.StartsWith($folder, [StringComparison]::OrdinalIgnoreCase) }
}

[array] $running = Get-Running
if ($running) {
  Write-Host 'Closing SlimeVR Server'
  $running | ForEach-Object { $_.CloseMainWindow() | Out-Null }
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
  Get-Running | Stop-Process -Force -ErrorAction SilentlyContinue
  Start-Sleep -Seconds 2
}
