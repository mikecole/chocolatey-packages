$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Joystick Gremlin is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'joystick-gremlin'
  url64bit       = 'https://github.com/WhiteMagic/JoystickGremlin/releases/download/Release_16.2/Joystick.Gremlin.R16.2.zip'
  checksum64     = 'a8005ba0a296c40348b607d7a744bffba03e69758c2ace95602d3761f14814d3'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

# Remove the previous version, because its folder has another name
Get-ChildItem -LiteralPath $tools -Directory -Filter 'Joystick.Gremlin.R*' | Remove-Item -Recurse -Force

Install-ChocolateyZipPackage @packageArgs

$program = Get-ChildItem -LiteralPath $tools -Recurse -Filter 'joystick_gremlin.exe' | Select-Object -First 1
if (-not $program) { throw 'The download has no joystick_gremlin.exe' }

# An app with a window: no commands, just a Start menu shortcut
Get-ChildItem -LiteralPath $tools -Recurse -Filter '*.exe' | ForEach-Object { New-Item "$($_.FullName).ignore" -ItemType File -Force | Out-Null }
Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\Joystick Gremlin.lnk" -TargetPath $program.FullName -WorkingDirectory $program.DirectoryName
