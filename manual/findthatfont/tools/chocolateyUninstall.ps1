$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

$key = Get-UninstallRegistryKey -SoftwareName 'FindThatFont!*' | Select-Object -First 1
if (-not $key) {
  Write-Warning 'FindThatFont! is already uninstalled'
  return
}

$autoHotkey = Join-Path $env:ChocolateyInstall 'lib\autohotkey.portable\tools\AutoHotkey.exe'
if (-not (Test-Path -LiteralPath $autoHotkey)) { throw "AutoHotkey is not at $autoHotkey" }
$arguments = '/ErrorStdOut "{0}" "{1}"' -f (Join-Path $toolsDir 'uninstall.ahk'), $key.UninstallString.Trim('"')
$process = Start-Process $autoHotkey $arguments -PassThru
$process.Handle | Out-Null
if (-not $process.WaitForExit(90000)) { $process | Stop-Process -Force; throw 'The uninstaller of FindThatFont! did not finish in time.' }
if ($process.ExitCode -ne 0) { throw "The uninstaller of FindThatFont! did not finish (AutoHotkey exit code $($process.ExitCode))" }
if (Get-UninstallRegistryKey -SoftwareName 'FindThatFont!*' -WarningAction SilentlyContinue) { throw 'The uninstaller of FindThatFont! did not finish.' }
