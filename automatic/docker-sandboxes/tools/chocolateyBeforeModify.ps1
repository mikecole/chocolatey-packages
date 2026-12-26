# The background service keeps files in use, and the installer for all users doesn't stop it
$sbx = "$env:ProgramFiles\DockerSandboxes\bin\sbx.exe"
$running = Get-Process sbx -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $sbx }
if ($running) {
  Write-Host 'Stopping Docker Sandboxes'
  & $sbx daemon stop
}
