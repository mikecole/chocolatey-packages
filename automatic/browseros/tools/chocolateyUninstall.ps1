$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'BrowserOS'
if ($keys.Count -eq 0) {
  Write-Warning 'BrowserOS is already uninstalled'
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
$running = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Closing BrowserOS.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

# Browsers based on Chromium return 19 after an uninstall that worked
Uninstall-ChocolateyPackage -PackageName 'browseros' -FileType 'exe' -SilentArgs $arguments -ValidExitCodes @(0, 19) -File $uninstaller
for ($i = 0; $i -lt 60 -and (Test-Path -LiteralPath $key); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $key) { throw 'The BrowserOS uninstaller did not finish' }

# The uninstaller leaves the file type for PDF files behind
foreach ($classes in 'HKLM:\Software\Classes', 'HKCU:\Software\Classes') {
  Get-ChildItem -Path "$classes\BOSPDF*", "$classes\BOSHTML*" -ErrorAction SilentlyContinue | ForEach-Object {
    $command = Get-Item -LiteralPath "$($_.PSPath)\shell\open\command" -ErrorAction SilentlyContinue
    if (-not $command -or "$($command.GetValue(''))" -like "*$folder\*") { Remove-Item -LiteralPath $_.PSPath -Recurse -Force }
  }
}
