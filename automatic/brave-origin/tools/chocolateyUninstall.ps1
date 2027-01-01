$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Brave Origin'
if ($keys.Count -eq 0) {
  Write-Warning 'Brave Origin is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?\s+(--uninstall.*)$') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$uninstaller = $Matches[1]
$arguments = "$($Matches[2]) --force-uninstall"
$key = $keys[0].PSPath

# A running browser keeps its files in use. The uninstaller is in Application\<version>\Installer
$folder = Split-Path (Split-Path (Split-Path $uninstaller))
$running = Get-Process | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Closing Brave Origin.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

# Browsers based on Chromium return 19 after an uninstall that worked
Uninstall-ChocolateyPackage -PackageName 'brave-origin' -FileType 'exe' -SilentArgs $arguments -ValidExitCodes @(0, 19) -File $uninstaller
for ($i = 0; $i -lt 60 -and (Test-Path -LiteralPath $key); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $key) { throw 'The Brave Origin uninstaller did not finish' }

# Remove Brave's updater too, unless another Brave program still uses it
$update = 'HKCU:\Software\BraveSoftware\Update'
$others = @(Get-ChildItem -LiteralPath "$update\Clients" -ErrorAction SilentlyContinue | ForEach-Object { "$($_.GetValue('name'))" } | Where-Object { $_ -and $_ -notmatch ' Update$|^Brave Origin$' })
$command = "$((Get-ItemProperty -LiteralPath $update -ErrorAction SilentlyContinue).UninstallCmdLine)"
if ($others.Count -eq 0 -and $command -match '^"?(.+?\.exe)"?\s+(/.+)$' -and (Test-Path -LiteralPath $Matches[1])) {
  $process = Start-Process -FilePath $Matches[1] -ArgumentList $Matches[2] -PassThru
  $process | Wait-Process -Timeout 60 -ErrorAction SilentlyContinue
  $run = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
  for ($i = 0; $i -lt 30 -and (Get-ItemProperty -LiteralPath $run -Name 'BraveSoftware Update' -ErrorAction SilentlyContinue); $i++) { Start-Sleep -Seconds 1 }
  Write-Host "Brave's updater returned $($process.ExitCode)"
} else {
  Write-Host "Left Brave's updater in place. Programs that use it: $($others -join ', ')"
}

# The uninstaller leaves file types that open a program that is gone
$classes = 'HKCU:\Software\Classes'
Get-ChildItem -Path "$classes\BraveO*" -ErrorAction SilentlyContinue | ForEach-Object {
  $command = "$((Get-ItemProperty -LiteralPath "$($_.PSPath)\shell\open\command" -ErrorAction SilentlyContinue).'(default)')"
  if (-not ($command -match '^"?(.+?\.exe)"?' -and (Test-Path -LiteralPath $Matches[1]))) { Remove-Item -LiteralPath $_.PSPath -Recurse -Force }
}
foreach ($extension in '.htm', '.html', '.mhtml', '.pdf', '.shtml', '.svg', '.webp', '.xht', '.xhtml') {
  $programs = Get-Item -LiteralPath "$classes\$extension\OpenWithProgids" -ErrorAction SilentlyContinue
  if (-not $programs) { continue }
  $programs.GetValueNames() | Where-Object { $_ -like 'BraveO*' -and -not (Test-Path -LiteralPath "$classes\$_") } | ForEach-Object { Remove-ItemProperty -LiteralPath $programs.PSPath -Name $_ }
  foreach ($path in "$classes\$extension\OpenWithProgids", "$classes\$extension") {
    $item = Get-Item -LiteralPath $path
    if ($item.ValueCount -eq 0 -and $item.SubKeyCount -eq 0) { Remove-Item -LiteralPath $path -Force }
  }
}
