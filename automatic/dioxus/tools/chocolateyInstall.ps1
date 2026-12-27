$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Dioxus is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'dioxus'
  url64bit       = 'https://github.com/DioxusLabs/dioxus/releases/download/v0.7.12/dx-x86_64-pc-windows-msvc.zip'
  checksum64     = '62a57606ada63ede602ff42261f0912e55c02a6c48139e77f9bdac1921b33716'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
