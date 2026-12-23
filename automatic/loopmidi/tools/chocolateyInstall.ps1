$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

$zipArgs = @{
  packageName   = 'loopmidi'
  unzipLocation = $toolsDir
  url           = 'https://www.tobias-erichsen.de/wp-content/uploads/2020/01/loopMIDISetup_1_0_16_27.zip'
  checksum      = '975399eb76e2c5a1d553ecd8975ab361261ccab8fd9412b8060b19877cb4e0d5'
  checksumType  = 'sha256'
}

Install-ChocolateyZipPackage @zipArgs

$setup = Join-Path $toolsDir 'loopMIDISetup.exe'
$packageArgs = @{
  packageName    = 'loopmidi'
  fileType       = 'exe'
  file           = $setup
  silentArgs     = "/quiet /norestart /log `"$env:TEMP\loopmidi.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 3010, 1641)
  softwareName   = 'loopMIDI*'
}

Install-ChocolateyInstallPackage @packageArgs

Remove-Item $setup -Force -ErrorAction SilentlyContinue
if (Test-Path $setup) { New-Item "$setup.ignore" -Type File -Force | Out-Null }
