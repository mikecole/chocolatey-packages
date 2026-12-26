$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Discord PTB is only available for 64-bit Windows.' }

# Discord PTB updates itself each time it starts, and installing over it can leave it in a state where
# it doesn't start, so only do that when asked to
$installed = Get-UninstallRegistryKey -SoftwareName 'Discord PTB*' | Where-Object { $_.PSChildName -eq 'DiscordPTB' } | Select-Object -First 1
if ($installed -and -not $env:ChocolateyForce) {
  Write-Host "Discord PTB $($installed.DisplayVersion) is already installed, and updates itself when it starts"
  return
}

$folder = Join-Path $env:LOCALAPPDATA 'DiscordPTB'
$state = Join-Path $folder 'installer.db'

# This doesn't close the normal version of Discord, whose process is called Discord
Get-Process DiscordPTB -ErrorAction SilentlyContinue | Stop-Process -Force
if (Test-Path $state) { Remove-Item $state -Force }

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

# The installer writes a list of what it installed to the app's folder, shortly after it exits. Only an
# install that isn't silent moves it to where Discord looks for it. Without it, Discord tries to install
# itself while it runs, and stops with "InconsistentInstallerState".
$source = $null
for ($i = 0; $i -lt 60 -and -not $source; $i++) {
  if ($i) { Start-Sleep -Seconds 1 }
  $source = Get-ChildItem (Join-Path $folder 'app-*\installer.db') -ErrorAction SilentlyContinue |
    Where-Object { (Get-Content $_.FullName -Raw) -match '"host_version":' } |
    Sort-Object LastWriteTime -Descending | Select-Object -First 1
}
if (Test-Path $state) { return }
if (-not $source) { throw 'The installer did not finish: there is no complete installer.db' }
Copy-Item $source.FullName $state
