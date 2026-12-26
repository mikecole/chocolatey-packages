$ErrorActionPreference = 'Stop'

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$key = Get-UninstallRegistryKey -SoftwareName 'CyberGhost 8' | Select-Object -First 1
if (-not $key) {
  Write-Warning 'CyberGhost is already uninstalled'
  return
}

if ($key.UninstallString -notmatch '^"?(.+?\.exe)"?(\s|$)') { throw "Unexpected uninstall command: $($key.UninstallString)" }
$uninstaller = $Matches[1]

$autoHotkey = Join-Path $env:ChocolateyInstall 'lib\autohotkey.portable\tools\AutoHotkey.exe'
if (-not (Test-Path -LiteralPath $autoHotkey)) { throw "AutoHotkey is not at $autoHotkey" }

# The uninstaller has no silent mode. It copies itself to the temp folder and closes, so wait for the result instead.
Write-Host 'Answering the question of the CyberGhost uninstaller with AutoHotkey'
$process = Start-Process $autoHotkey ('/ErrorStdOut "{0}" "{1}"' -f "$toolsDir\uninstall.ahk", $uninstaller) -PassThru
$null = $process.Handle
if (-not $process.WaitForExit(120000)) {
  $process | Stop-Process -Force
  throw 'The CyberGhost uninstaller did not ask its question within 2 minutes'
}
if ($process.ExitCode -ne 0) { throw "The CyberGhost uninstaller did not ask its question (AutoHotkey exit code $($process.ExitCode))" }

$folder = Split-Path -Parent $uninstaller
$deadline = (Get-Date).AddMinutes(3)
while ((Get-UninstallRegistryKey -SoftwareName 'CyberGhost 8' -WarningAction SilentlyContinue) -or (Test-Path -LiteralPath $uninstaller)) {
  if ((Get-Date) -gt $deadline) { throw "CyberGhost is still in $folder after 3 minutes" }
  Start-Sleep -Seconds 2
}
Write-Host 'CyberGhost has been uninstalled'
