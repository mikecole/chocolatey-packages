# The installer and uninstaller can't continue silently while LeanFPS is open, in a window or in the tray.
# It undoes its changes to Windows by itself the next time it starts, or when it's uninstalled.
$leanfps = Get-Process 'leanfps' -ErrorAction SilentlyContinue
if ($leanfps) {
  $leanfps | Stop-Process -Force -ErrorAction SilentlyContinue
  $leanfps | Wait-Process -Timeout 30 -ErrorAction SilentlyContinue
}
