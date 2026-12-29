$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'ProxyPin is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'proxypin'
  url64bit       = 'https://github.com/wanghongenpin/proxypin/releases/download/v1.4.2/proxypin-windows-1.4.2.zip'
  checksum64     = '59b2e9cbc7ac6722f4825c8c22f756b011fb04a3401194e095a05623c8d50153'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

# This one has a window, so don't keep the terminal waiting for it
$program = Join-Path $tools 'ProxyPin\ProxyPin.exe'
New-Item -ItemType File -Path "$program.gui" -Force | Out-Null
Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\ProxyPin.lnk" -TargetPath $program -WorkingDirectory '%USERPROFILE%'
