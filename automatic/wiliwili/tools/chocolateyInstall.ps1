$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'wiliwili is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'wiliwili'
  url64bit       = 'https://github.com/xfangfang/wiliwili/releases/download/v1.6.0/wiliwili-Windows-x86_64.zip'
  checksum64     = 'e98bdbbbc0ab0ac5860c50e35c6414bcd093d0b695e5cce31ccc52b85155d760'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

# No command, just a Start menu shortcut
$program = Join-Path $tools 'wiliwili\wiliwili.exe'
New-Item "$program.ignore" -ItemType File -Force | Out-Null
Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\wiliwili.lnk" -TargetPath $program
