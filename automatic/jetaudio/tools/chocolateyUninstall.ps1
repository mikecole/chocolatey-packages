$ErrorActionPreference = 'Stop'

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$key = Get-UninstallRegistryKey -SoftwareName 'jetAudio*' | Where-Object { $_.UninstallString -match 'InstallShield Installation Information' } | Select-Object -First 1
if (-not $key) {
  Write-Warning 'jetAudio is already uninstalled'
  return
}

if ($key.UninstallString -notmatch '^"?(.+?\.exe)"?(\s|$)') { throw "Unexpected uninstall command: $($key.UninstallString)" }
$setup = $Matches[1]

# The answer file says yes to removing jetAudio, and no to also deleting the album data and downloaded skins
$arguments = '-runfromtemp -l0x0409 -removeonly -s -f1"{0}" -f2"{1}"' -f (Join-Path $toolsDir 'uninstall.iss'), (Join-Path $env:TEMP 'jetaudio-uninstall.log')
Uninstall-ChocolateyPackage -PackageName 'jetaudio' -FileType 'exe' -SilentArgs $arguments -File $setup -ValidExitCodes @(0)

# The setup continues in a copy of itself after this one has closed, and has no useful exit code
$deadline = (Get-Date).AddMinutes(2)
while (Get-UninstallRegistryKey -SoftwareName 'jetAudio*' -WarningAction SilentlyContinue) {
  if ((Get-Date) -gt $deadline) { throw 'jetAudio is still installed after 2 minutes' }
  Start-Sleep -Seconds 2
}
Write-Host 'jetAudio has been uninstalled'
