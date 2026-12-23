$ErrorActionPreference = 'Stop'

. "$(Split-Path -Parent $MyInvocation.MyCommand.Definition)\helpers.ps1"

[array] $keys = Get-ZocKey
if ($keys.Count -eq 0) {
  Write-Warning 'ZOC is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}
Assert-ZocClosed

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?\s*(.*)$') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$exe = $Matches[1]
$arguments = "$($Matches[2]) -silent"

Write-Host 'Uninstalling ZOC'
$null = Start-Process $exe $arguments -PassThru

# The uninstaller continues from a copy of itself, so wait for the result
for ($i = 0; $i -lt 90 -and ((Get-ZocKey) -or (Test-Path -LiteralPath $exe)); $i++) { Start-Sleep -Seconds 1 }
if ((Get-ZocKey) -or (Test-Path -LiteralPath $exe)) { throw 'ZOC did not uninstall within 90 seconds' }

# The uninstaller leaves the settings file that the setup wrote, and its backup
$folder = Split-Path $exe
Remove-Item -LiteralPath "$folder\admin.ini", "$folder\admin.ini.bak" -Force -ErrorAction SilentlyContinue
if (Test-Path -LiteralPath $folder) {
  $left = @(Get-ChildItem -LiteralPath $folder -Recurse -Force -File)
  if ($left) { Write-Host "Kept in ${folder}: $($left.Name -join ', ')" } else { Remove-Item -LiteralPath $folder -Recurse -Force }
}
