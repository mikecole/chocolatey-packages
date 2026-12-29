$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'OfficeCLI is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'officecli'
  fileFullPath   = Join-Path $tools 'officecli.exe'
  url64bit       = 'https://github.com/iOfficeAI/OfficeCLI/releases/download/v1.0.169/officecli-win-x64.exe'
  checksum64     = 'a6c0bf845b0e3328b3d60290624d30084cd76f1edaad2a19db722acddf820936'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs

# It would replace its own program file, and copy itself into the user's profile when it is started without a command
foreach ($name in 'OFFICECLI_SKIP_UPDATE', 'OFFICECLI_NO_AUTO_INSTALL') {
  Install-ChocolateyEnvironmentVariable -VariableName $name -VariableValue '1' -VariableType Machine
}
