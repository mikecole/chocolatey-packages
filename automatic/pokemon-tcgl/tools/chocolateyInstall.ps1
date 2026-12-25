$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'pokemon-tcgl'
  fileType       = 'msi'
  url64bit       = 'https://installer.studio-prod.pokemon.com/installer/PokemonTCGLiveInstaller.msi'
  checksum64     = '1a45d06c464877a656084c294d122ce41b12884ca9e45a59c7d05d6413ed80e7'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$(Join-Path $env:TEMP 'pokemon-tcgl.MsiInstall.log')`""
  validExitCodes = @(0, 3010, 1641)
  softwareName   = 'Pok*mon Trading Card Game Live'
}

if (Get-OSArchitectureWidth -Compare 32) { throw 'Pokemon TCG Live needs 64-bit Windows' }

Install-ChocolateyPackage @packageArgs
