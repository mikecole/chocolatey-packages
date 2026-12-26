$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Discord PTB is only available for 64-bit Windows.' }

# The app updates itself, so it can already be at this version or a newer one
$version = [version] '1.0.1241'
$installed = Get-UninstallRegistryKey -SoftwareName 'Discord PTB*' | Where-Object { $_.PSChildName -eq 'DiscordPTB' } | Select-Object -First 1
if ($installed -and [version] $installed.DisplayVersion -ge $version -and -not $env:ChocolateyForce) {
  Write-Host "Discord PTB $($installed.DisplayVersion) is already installed"
  return
}

$packageArgs = @{
  packageName    = 'discord-ptb'
  fileType       = 'exe'
  url64bit       = 'https://ptb.dl2.discordapp.net/distro/app/ptb/win/x64/1.0.1241/DiscordPTBSetup.exe'
  checksum64     = '2aedf927b37f35b7f8c2f176b8dbacc16d134226aaa59e99bc831914167dadd7'
  checksumType64 = 'sha256'
  silentArgs     = '-s'
  validExitCodes = @(0)
  softwareName   = 'Discord PTB*'
}

Install-ChocolateyPackage @packageArgs
