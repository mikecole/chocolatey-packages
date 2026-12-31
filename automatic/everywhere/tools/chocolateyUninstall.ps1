$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Everywhere'
if ($keys.Count -eq 0) {
  Write-Warning 'Everywhere is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$uninstaller = $Matches[1]
$key = $keys[0].PSPath

# A running app keeps its files in use
$folder = Split-Path $uninstaller
$running = Get-Process | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Closing Everywhere.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

# The uninstaller can carry on in the background, so wait until it has removed itself and its registry key
Uninstall-ChocolateyPackage -PackageName 'everywhere' -FileType 'exe' -SilentArgs '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART' -ValidExitCodes @(0) -File $uninstaller
for ($i = 0; $i -lt 120 -and ((Test-Path -LiteralPath $uninstaller) -or (Test-Path -LiteralPath $key)); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw "The Everywhere uninstaller did not finish: $uninstaller is still there" }

# The app adds a link type for the current user when it starts, and the uninstaller leaves it behind
$link = 'HKCU:\Software\Classes\sylinko-everywhere'
$command = "$((Get-ItemProperty -LiteralPath "$link\shell\open\command" -ErrorAction SilentlyContinue).'(default)')"
if ($command -match '^"?(.+?\.exe)"?' -and -not (Test-Path -LiteralPath $Matches[1])) { Remove-Item -LiteralPath $link -Recurse -Force }
