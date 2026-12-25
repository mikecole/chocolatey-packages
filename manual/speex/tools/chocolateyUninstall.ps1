$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

$key = Get-UninstallRegistryKey -SoftwareName 'Speex*' | Select-Object -First 1
if (-not $key) {
  Write-Warning 'Speex is already uninstalled'
  return
}

$folder = Split-Path -Parent $key.UninstallString.Trim('"')
'speexenc', 'speexdec' | ForEach-Object { Uninstall-BinFile -Name $_ -Path (Join-Path $folder "$_.exe") }

$autoHotkey = Join-Path $env:ChocolateyInstall 'lib\autohotkey.portable\tools\AutoHotkey.exe'
if (-not (Test-Path -LiteralPath $autoHotkey)) { throw "AutoHotkey is not at $autoHotkey" }
$arguments = '/ErrorStdOut "{0}" "{1}"' -f (Join-Path $toolsDir 'uninstall.ahk'), $key.UninstallString.Trim('"')
$process = Start-Process $autoHotkey $arguments -PassThru
$process.Handle | Out-Null
if (-not $process.WaitForExit(90000)) { $process | Stop-Process -Force; throw 'The uninstaller of Speex did not finish in time.' }
if ($process.ExitCode -ne 0) { throw "The uninstaller of Speex did not finish (AutoHotkey exit code $($process.ExitCode))" }
if (Get-UninstallRegistryKey -SoftwareName 'Speex*' -WarningAction SilentlyContinue) { throw 'The uninstaller of Speex did not finish.' }
