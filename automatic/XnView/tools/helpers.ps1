# The installer and uninstaller can't replace the program while it is open
function Close-XnView {
  $running = @(Get-Process xnview -ErrorAction SilentlyContinue)
  if (-not $running) { return }
  Write-Warning 'Closing XnView.'
  $running | ForEach-Object { $_.CloseMainWindow() } | Out-Null
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
  # Don't end it by force, because it could have a picture with unsaved changes
  if (Get-Process xnview -ErrorAction SilentlyContinue) {
    throw 'XnView is still open. Save your changes, close it and try again.'
  }
}
