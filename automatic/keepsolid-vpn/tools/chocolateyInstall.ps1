$ErrorActionPreference = 'Stop'
. "$(Split-Path -Parent $MyInvocation.MyCommand.Definition)\helpers.ps1"

$packageArgs = @{
  packageName    = 'keepsolid-vpn'
  fileType       = 'exe'
  url64bit       = 'https://geo.keepsolidcdn.com/soft/vpn/Win/VPN_Unlimited_9_7_4.exe'
  checksum64     = '5e8e2ff8b9962771945d6ea8b7e04826ece5e140aa33c7af5ab82dfcacc34bf3'
  checksumType64 = 'sha256'
  silentArgs     = "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /LOG=`"$env:TEMP\keepsolid-vpn.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 3010)
  softwareName   = 'VPN Unlimited*'
}

Stop-VpnUnlimited
Install-ChocolateyPackage @packageArgs

# The setup opens the app, also when it's silent
for ($i = 0; $i -lt 10 -and -not (Get-Process 'vpn-unlimited' -ErrorAction SilentlyContinue); $i++) { Start-Sleep -Seconds 1 }
Stop-VpnUnlimited
