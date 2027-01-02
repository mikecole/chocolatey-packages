$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'VCMI*'
if ($keys.Count -eq 0) {
  Write-Warning 'VCMI is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$uninstaller = $Matches[1]
$key = $keys[0].PSPath

# The uninstaller can't remove files that are in use
$folder = Split-Path $uninstaller
$running = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Closing VCMI.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

# The uninstaller shows a window with a button also in silent mode, so AutoHotkey presses it
$autoHotkey = Join-Path $env:ChocolateyInstall 'lib\autohotkey.portable\tools\AutoHotkey.exe'
if (-not (Test-Path -LiteralPath $autoHotkey)) { throw "AutoHotkey is not at $autoHotkey" }
$script = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'uninstall.ahk'
Write-Host 'Pressing the button of the VCMI uninstaller with AutoHotkey'
$process = Start-Process $autoHotkey "/ErrorStdOut `"$script`" `"$uninstaller`"" -PassThru
$null = $process.Handle
if (-not $process.WaitForExit(120000)) {
  $process | Stop-Process -Force
  throw 'The VCMI uninstaller did not show its window within 2 minutes'
}
if ($process.ExitCode -ne 0) { throw "The button of the VCMI uninstaller could not be pressed (AutoHotkey exit code $($process.ExitCode))" }
# It can carry on in the background, so wait until it has removed itself and its registry key
for ($i = 0; $i -lt 180 -and ((Test-Path -LiteralPath $uninstaller) -or (Test-Path -LiteralPath $key)); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw "The VCMI uninstaller did not finish: $uninstaller is still there" }

# The uninstaller leaves empty entries for its file types behind
foreach ($classes in 'HKCU:\Software\Classes', 'HKLM:\Software\Classes') {
  foreach ($extension in '.vcmp', '.vmap') {
    foreach ($path in "$classes\$extension\OpenWithProgids", "$classes\$extension") {
      $item = Get-Item -LiteralPath $path -ErrorAction SilentlyContinue
      if ($item -and $item.ValueCount -eq 0 -and $item.SubKeyCount -eq 0) { Remove-Item -LiteralPath $path -Force }
    }
  }
}
