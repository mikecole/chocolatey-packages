$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Everything.NET is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'everything.net'
  unzipLocation  = Join-Path $toolsDir 'Everything.NET'
  url64bit       = 'https://github.com/stax76/Everything.NET/releases/download/1.2/Everything.NET-1.2-x64.zip'
  checksum64     = 'ac5daf7d21beff21d45641a2f53fdbbcd0d368ecfead7d923bbfa7e9ab478ab9'
  checksumType64 = 'sha256'
}
Install-ChocolateyZipPackage @packageArgs

$exe = Join-Path $packageArgs.unzipLocation 'EverythingNET.exe'
if (-not (Test-Path $exe)) { throw "$exe not found in the archive" }

# It was made for .NET 5, which has no more security updates. This lets it use a newer .NET.
$config = Join-Path $packageArgs.unzipLocation 'EverythingNET.runtimeconfig.json'
$text = [IO.File]::ReadAllText($config)
if ($text -notmatch 'rollForward') {
  [IO.File]::WriteAllText($config, ($text -replace '("tfm":\s*"[^"]*",)', '$1 "rollForward": "Major",'))
}

# A shim for a program with a window
New-Item "$exe.gui" -ItemType File -Force | Out-Null
$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Everything.NET.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe -WorkingDirectory $packageArgs.unzipLocation
