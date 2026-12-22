$ErrorActionPreference = 'Stop'

# The package's MSI installs GoToMeeting into the current user's profile, with its own uninstaller.
# Chocolatey's automatic uninstaller removes the MSI, but skips the GoToMeeting uninstaller because
# it doesn't recognise it as silent, so run that here.
[array] $keys = Get-UninstallRegistryKey -SoftwareName 'GoToMeeting*' |
  Where-Object { $_.UninstallString -match 'G2MUninstall\.exe' }

foreach ($key in $keys) {
  if ($key.UninstallString -notmatch '^"?(.+?\\G2MUninstall\.exe)') { continue }
  $uninstaller = $Matches[1]
  if (-not (Test-Path $uninstaller)) {
    Write-Warning "The uninstaller for $($key.DisplayName) is missing: $uninstaller"
    continue
  }

  # GoToMeeting keeps running in the background after an install
  $installDir = Split-Path -Parent $uninstaller
  Get-Process -Name 'g2m*' -ErrorAction SilentlyContinue |
    Where-Object { $_.Path -and $_.Path.StartsWith("$installDir\", [StringComparison]::OrdinalIgnoreCase) } |
    Stop-Process -Force -ErrorAction SilentlyContinue

  # Not Uninstall-ChocolateyPackage: in testing that never returned, although GoToMeeting was gone,
  # while a browser window was open. Wait for the uninstall entry to go instead.
  Write-Host "Uninstalling $($key.DisplayName)..."
  Start-Process -FilePath $uninstaller -ArgumentList '/uninstall', '/silent'
  for ($i = 0; $i -lt 120 -and (Test-Path $key.PSPath); $i++) { Start-Sleep -Seconds 1 }
  if (Test-Path $key.PSPath) { throw "$($key.DisplayName) is still installed after running its uninstaller" }
}
