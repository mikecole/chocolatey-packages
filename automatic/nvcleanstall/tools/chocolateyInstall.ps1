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
  # TechPowerUp keeps this direct link for package managers. It serves winget, but answers Chocolatey's own
  # user agent with a 404.
  options        = @{ Headers = @{ 'User-Agent' = 'winget-cli WindowsPackageManager/1.12.350 DesktopAppInstaller/Microsoft.DesktopAppInstaller v1.27.350.0' } }
}

Install-ChocolateyPackage @packageArgs
