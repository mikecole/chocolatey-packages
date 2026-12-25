$ErrorActionPreference = 'Stop'
. "$(Split-Path -Parent $MyInvocation.MyCommand.Definition)\helpers.ps1"

Remove-Item -LiteralPath $ruxgetShortcut -Force -ErrorAction SilentlyContinue

$receipt = Join-Path $ruxgetFolder 'installation.json'
if (-not (Test-Path $ruxgetKey) -or -not (Test-Path -LiteralPath $receipt)) {
  Write-Warning 'Ruxget is already uninstalled for this user'
  return
}
Stop-Ruxget

# Ruxget's uninstaller asks for confirmation, then runs a copy of itself with these arguments to do the work.
# Do the same without the question. The last number is a process to wait for, and this one never exists.
$id = (Get-Content -LiteralPath $receipt -Raw -Encoding UTF8 | ConvertFrom-Json).Id
if ($id -notmatch '^[a-f0-9]{32}$') { throw "Unexpected installation record: $receipt" }
$cleaner = Join-Path $env:TEMP "Shiying-Uninstall-$([guid]::NewGuid().ToString('N')).exe"
Copy-Item -LiteralPath (Join-Path $ruxgetFolder 'ShiyingSetup.exe') $cleaner
$process = Start-Process $cleaner "--cleanup $id 2147483647" -PassThru

# It ends with a message that waits for a click, whether it worked or not
for ($i = 0; $i -lt 120 -and -not $process.HasExited; $i++) {
  Start-Sleep -Milliseconds 500
  $process.Refresh()
  if (-not $process.HasExited -and $process.MainWindowHandle -ne 0) {
    Start-Sleep -Seconds 1
    $process | Stop-Process -Force
    break
  }
}
if (-not $process.HasExited) { $process | Stop-Process -Force -ErrorAction SilentlyContinue }
$process | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
Remove-Item -LiteralPath $cleaner -Force -ErrorAction SilentlyContinue

if (Test-Path -LiteralPath (Join-Path $ruxgetFolder 'Ruxget.exe')) { throw "The uninstaller did not remove Ruxget from $ruxgetFolder" }

# Installing again keeps a copy of the old program files, and the uninstaller leaves it
Get-ChildItem -Path (Join-Path $ruxgetFolder 'data\install-*') -Directory -ErrorAction SilentlyContinue |
  Where-Object { $_.Name -match '^install-(backup-\d+|stage-[0-9a-f]{32})$' } | Remove-Item -Recurse -Force
