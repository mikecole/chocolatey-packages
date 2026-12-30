$ErrorActionPreference = 'Stop'

# Not "Dell SupportAssist OS Recovery Plugin for Dell Update" and other programs with similar names
[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Dell SupportAssist' | Where-Object { $_.PSChildName -like '{*}' }
if ($keys.Count -eq 0) {
  Write-Warning 'Dell SupportAssist is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayVersion -join ', ')"
  return
}

# For an MSI, the registry key's name is its product code
Uninstall-ChocolateyPackage -PackageName 'supportassist' -FileType 'msi' `
  -SilentArgs "$($keys[0].PSChildName) /qn /norestart REBOOT=ReallySuppress" -ValidExitCodes @(0, 3010, 1605, 1614, 1641)

# Other Dell programs use this folder too, so only remove it when it is empty
$folder = "${env:ProgramFiles(x86)}\Dell"
if ((Test-Path $folder) -and -not (Get-ChildItem $folder -Recurse -Force | Where-Object { -not $_.PSIsContainer })) {
  Remove-Item $folder -Recurse -Force -ErrorAction SilentlyContinue
}
