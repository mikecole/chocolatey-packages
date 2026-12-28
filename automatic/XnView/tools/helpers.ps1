# The installer and uninstaller can't replace the program while it is open
function Close-XnView {
  if (-not (Get-Process xnview -ErrorAction SilentlyContinue)) { return }
  Write-Warning 'Closing XnView.'
  # Closing the wizard of the first start opens the main window, so try more than once
  foreach ($attempt in 1..3) {
    $running = @(Get-Process xnview -ErrorAction SilentlyContinue)
    if (-not $running) { return }
    $running | ForEach-Object { $_.CloseMainWindow() } | Out-Null
    $running | Wait-Process -Timeout 5 -ErrorAction SilentlyContinue
  }
  # Don't end it by force, because it could have a picture with unsaved changes
  if (Get-Process xnview -ErrorAction SilentlyContinue) {
    throw 'XnView is still open. Save your changes, close it and try again.'
  }
}
