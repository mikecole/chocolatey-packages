$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'strategr'
  fileType       = 'exe'
  url64bit       = 'https://github.com/khrykin/StrategrDesktop/releases/download/v0.1.0/Strategr.windows-x64.v0.1.0.exe'
  checksum64     = 'dea99457a92943af6b75cff3ea33612f910c514a2bc86f58e4e95b61d3e3681b'
  checksumType64 = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0)
  softwareName   = 'Strategr*'
}

[array] $runningBefore = Get-Process 'Strategr' -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Id

Install-ChocolateyPackage @packageArgs

# The installer starts Strategr when it finishes, even when silent, and has no option to turn that off.
# Close that instance, but not one the user already had open.
for ($i = 0; $i -lt 20; $i++) {
  [array] $opened = Get-Process 'Strategr' -ErrorAction SilentlyContinue | Where-Object { $_.Id -notin $runningBefore }
  if ($opened) { $opened | Stop-Process -Force; break }
  Start-Sleep -Milliseconds 500
}
