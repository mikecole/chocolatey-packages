$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Rnote is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'rnote'
  fileType       = 'exe'
  url64bit       = 'https://github.com/flxzt/rnote/releases/download/v0.14.2/rnote-win-installer-0.14.2-x86_64.exe'
  checksum64     = 'fc91a686a7cd1f85040b0d7b06343386bbda0101bcf6bec15a22bc8c31fd26cd'
  checksumType64 = 'sha256'
  # !addtopath: the installer would only change the PATH of the current user
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /ALLUSERS /MERGETASKS="!addtopath"'
  validExitCodes = @(0)
  softwareName   = 'Rnote*'
}

Install-ChocolateyPackage @packageArgs

$folder = Get-UninstallRegistryKey -SoftwareName 'Rnote*' | Where-Object { $_.PSPath -match 'HKEY_LOCAL_MACHINE' } | Select-Object -First 1 -ExpandProperty InstallLocation
$cli = if ($folder) { Join-Path $folder 'bin\rnote-cli.exe' }
if ($cli -and (Test-Path -LiteralPath $cli)) { Install-BinFile -Name 'rnote-cli' -Path $cli }
