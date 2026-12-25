$ErrorActionPreference = 'Stop'

$workDir = Join-Path $env:TEMP 'placetel-softphone'
$packageArgs = @{
  packageName  = 'placetel-softphone'
  fileFullPath = Join-Path $workDir 'placetel_standard_pro_cti.exe'
  url          = 'https://cisco.softversion.de/softphones/placetel_standard_pro_cti.exe'
  checksum     = 'a0b561938bf25e35ecf3aa93ebabc61b0e6a9a20f7c9fce0fb12984f9cf07d70'
  checksumType = 'sha256'
}
New-Item $workDir -ItemType Directory -Force | Out-Null
$installer = Get-ChocolateyWebFile @packageArgs

# The installer always unpacks this setup and starts it with a window, without passing any options on.
# Close that window, and run the setup again without one. These are the options that the installer uses.
$setup = Join-Path $env:TMP 'globaliptel\ftel.exe'
if (Test-Path -LiteralPath $setup) { Remove-Item -LiteralPath $setup -Force }
$process = Start-Process $installer -PassThru
for ($i = 0; $i -lt 60 -and -not (Get-Process 'ftel.tmp' -ErrorAction SilentlyContinue); $i++) { Start-Sleep -Seconds 1 }
[array] $running = Get-Process 'ftel', 'ftel.tmp' -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$(Split-Path -Parent (Split-Path -Parent $setup))\*" -or $_.Path -like '*\is-*.tmp\ftel.tmp' }
$running += $process | Where-Object { -not $_.HasExited }
$running | Stop-Process -Force -ErrorAction SilentlyContinue
$running | Wait-Process -Timeout 10 -ErrorAction SilentlyContinue
if (-not (Test-Path -LiteralPath $setup)) { throw "The installer did not unpack $setup" }

Install-ChocolateyInstallPackage -PackageName 'placetel-softphone' -FileType 'exe' -File $setup -ValidExitCodes @(0) `
  -SilentArgs '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /CTIChecked="0" /OTL="1" /StartSoft="0" /TAPI="1"'

Remove-Item -LiteralPath $workDir, (Split-Path -Parent $setup) -Recurse -Force -ErrorAction SilentlyContinue
