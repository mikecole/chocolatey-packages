$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'nvcleanstall'
  fileType       = 'exe'
  url            = 'https://closest-dl.techpowerup.com/files/NVCleanstall_1.19.0.exe'
  checksum       = '9dd36ef956af927cf41fa441f91b329a7973e13965e4e7d70e6fa9c1df1cade6'
  checksumType   = 'sha256'
  # Without /install, the program runs as a portable app instead of installing itself
  silentArgs     = "/install /VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /LOG=`"$env:TEMP\nvcleanstall.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0)
  softwareName   = 'NVCleanstall*'
}

Install-ChocolateyPackage @packageArgs
