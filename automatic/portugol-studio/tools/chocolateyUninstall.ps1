$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Portugol Studio*'
if ($keys.Count -eq 0) {
  Write-Warning 'Portugol Studio is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$uninstaller = $Matches[1]

Uninstall-ChocolateyPackage -PackageName 'portugol-studio' -FileType 'exe' -SilentArgs '--mode unattended' `
  -ValidExitCodes @(0) -File $uninstaller
# It may finish in the background
for ($i = 0; $i -lt 60 -and (Test-Path -LiteralPath $uninstaller); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw "Portugol Studio's uninstaller did not finish: $uninstaller is still there" }
