$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'DBX' | Where-Object { $_.PSChildName -match '^\{[0-9A-F-]{36}\}$' }
if ($keys.Count -eq 0) {
  Write-Warning 'DBX is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

Uninstall-ChocolateyPackage -PackageName 'dbx' -FileType 'msi' -SilentArgs "$($keys[0].PSChildName) /qn /norestart" -ValidExitCodes @(0, 1605, 1614, 1641, 3010) -File ''

# DBX adds its own dbx: links for the current user when it runs, and the uninstaller leaves them behind
$link = 'HKCU:\Software\Classes\dbx'
$command = Get-Item -LiteralPath "$link\shell\open\command" -ErrorAction SilentlyContinue
if ($command -and $command.GetValue('') -match '^"?(.+?\\dbx\.exe)' -and -not (Test-Path -LiteralPath $Matches[1])) {
  Remove-Item -LiteralPath $link -Recurse -Force
}
