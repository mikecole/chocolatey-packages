$ErrorActionPreference = 'Stop'
. "$(Split-Path -Parent $MyInvocation.MyCommand.Definition)\helpers.ps1"

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'PhotoFiltre Studio X*'
if ($keys.Count -eq 0) {
  Write-Warning 'PhotoFiltre Studio X is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$uninstaller = $Matches[1]
Stop-PhotoFiltre

# The uninstaller returns at once and carries on in the background, so wait until it has removed itself
Uninstall-ChocolateyPackage -PackageName 'photofiltre-studio-x' -FileType 'exe' -SilentArgs '/S' -ValidExitCodes @(0) -File $uninstaller
for ($i = 0; $i -lt 60 -and (Test-Path -LiteralPath $uninstaller); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw "The PhotoFiltre Studio X uninstaller did not finish: $uninstaller is still there" }
