$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'NVIDIA FrameView*' | Where-Object { $_.UninstallString -match 'UninstallPackage FrameView\s*$' }
if ($keys.Count -eq 0) {
  Write-Warning 'FrameView is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

# "C:\Windows\SysWOW64\RunDll32.EXE" "<NVIDIA installer>\NVI2.DLL",UninstallPackage FrameView
if ($keys[0].UninstallString -notmatch '^"?(.+?rundll32\.exe)"?\s+(.+)$') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
Uninstall-ChocolateyPackage -PackageName 'frameview' -FileType 'exe' -SilentArgs "$($Matches[2]) -silent" -ValidExitCodes @(0, 1, 3010) -File $Matches[1]
