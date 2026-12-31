$ErrorActionPreference = 'Stop'

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$name = 'Star Trek Fleet Command*'
$key = Get-UninstallRegistryKey -SoftwareName $name | Where-Object { $_.Publisher -eq 'Xsolla' } | Select-Object -First 1
if (-not $key) {
  Write-Warning 'Star Trek Fleet Command is already uninstalled'
  return
}

$uninstaller = $key.UninstallString.Trim('"')
if ($uninstaller -notmatch '\\uninst\.exe$' -or -not (Test-Path -LiteralPath $uninstaller)) { throw "Unexpected uninstall command: $($key.UninstallString)" }
$folder = Split-Path -Parent $uninstaller

$autoHotkey = Join-Path $env:ChocolateyInstall 'lib\autohotkey.portable\tools\AutoHotkey.exe'
if (-not (Test-Path -LiteralPath $autoHotkey)) { throw "AutoHotkey is not at $autoHotkey" }

$running = @(Get-Process | Where-Object { $_.Path -and $_.Path.StartsWith("$folder\", [StringComparison]::OrdinalIgnoreCase) })
if ($running) {
  Write-Warning 'Closing Star Trek Fleet Command.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

# The uninstaller copies itself to the temp folder and closes, so wait for the result instead
Write-Host 'Answering the question of the uninstaller with AutoHotkey'
$process = Start-Process $autoHotkey ('/ErrorStdOut "{0}" "{1}"' -f "$toolsDir\uninstall.ahk", $uninstaller) -PassThru
$null = $process.Handle
if (-not $process.WaitForExit(90000)) {
  $process | Stop-Process -Force
  throw 'The uninstaller did not ask its question within 90 seconds'
}
if ($process.ExitCode -ne 0) { throw "The uninstaller did not ask its question (AutoHotkey exit code $($process.ExitCode))" }

$deadline = (Get-Date).AddMinutes(3)
while ((Test-Path -LiteralPath $key.PSPath) -or (Test-Path -LiteralPath $uninstaller)) {
  if ((Get-Date) -gt $deadline) { throw "Star Trek Fleet Command is still in $folder after 3 minutes" }
  Start-Sleep -Seconds 2
}

# The launcher adds a link type for the current user, which the uninstaller leaves behind
$link = 'HKCU:\Software\Classes\xacf3f176-e008-4779-98ca-22e058098a43'
if (Test-Path $link) { Remove-Item $link -Recurse -Force }

Write-Host 'Star Trek Fleet Command has been uninstalled'
