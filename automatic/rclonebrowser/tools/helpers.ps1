# The installer and uninstaller can't replace the program while it is open
function Close-RcloneBrowser {
  $running = @(Get-Process RcloneBrowser -ErrorAction SilentlyContinue)
  if (-not $running) { return }
  Write-Warning 'Closing Rclone Browser.'
  $running | ForEach-Object { $_.CloseMainWindow() } | Out-Null
  $running | Wait-Process -Timeout 10 -ErrorAction SilentlyContinue
  # Don't end it by force, because that would break off its transfers
  if (Get-Process RcloneBrowser -ErrorAction SilentlyContinue) {
    throw 'Rclone Browser is still open. Let its transfers finish, close it and try again.'
  }
}
