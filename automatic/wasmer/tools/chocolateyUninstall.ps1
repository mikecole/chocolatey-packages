$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Wasmer*'
if ($keys.Count -eq 0) {
  Write-Warning 'Wasmer is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$uninstaller = $Matches[1]
# The uninstaller can't remove files that are in use
$folder = Split-Path $uninstaller
$running = Get-Process wasmer, wasmer-headless -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Stopping Wasmer.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Uninstall-ChocolateyPackage -PackageName 'wasmer' -FileType 'exe' -SilentArgs '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART' -ValidExitCodes @(0) -File $uninstaller

# The installer sets these for the current user, and the uninstaller leaves them behind
if ([Environment]::GetEnvironmentVariable('WASMER_DIR', 'User') -eq $folder) {
  Uninstall-ChocolateyEnvironmentVariable -VariableName 'WASMER_DIR' -VariableType User
  if ([Environment]::GetEnvironmentVariable('WASMER_CACHE_DIR', 'User') -eq "$env:USERPROFILE\.wasmer\cache") {
    Uninstall-ChocolateyEnvironmentVariable -VariableName 'WASMER_CACHE_DIR' -VariableType User
  }
}

# The uninstaller removes its folders from the PATH, but leaves empty entries behind. Keep variables such as %SystemRoot% as they are
$key = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey('SYSTEM\CurrentControlSet\Control\Session Manager\Environment', $true)
$path = $key.GetValue('Path', '', 'DoNotExpandEnvironmentNames')
if ($path -match ';;') { $key.SetValue('Path', ($path -replace ';{2,}', ';').TrimEnd(';'), $key.GetValueKind('Path')) }
$key.Close()
