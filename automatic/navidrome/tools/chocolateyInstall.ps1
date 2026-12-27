$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'navidrome'
  fileType       = 'msi'
  url            = 'https://github.com/navidrome/navidrome/releases/download/v0.66.0/navidrome_0.66.0_windows_386_installer.msi'
  checksum       = '15e814e9d908c1e9863c8f1635cbefa51ab23d8c26956541df65bfa92c272e4a'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/navidrome/navidrome/releases/download/v0.66.0/navidrome_0.66.0_windows_amd64_installer.msi'
  checksum64     = '93f32fc7d3ff2de447a10d81ae64f1062e5233bbbaf23532f3a6f2cfa9ceb269'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\navidrome.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 1641, 3010)
  softwareName   = 'Navidrome*'
}

Install-ChocolateyPackage @packageArgs
