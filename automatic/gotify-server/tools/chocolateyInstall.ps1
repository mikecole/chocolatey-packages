$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'gotify-server'
  url            = 'https://github.com/gotify/server/releases/download/v3.2.0/gotify-windows-386.exe.zip'
  checksum       = '0a59b52de0cc99a8ad70f9e0bf7cb74203ee66ed1d24fb4889805dbd9fcb0aa1'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/gotify/server/releases/download/v3.2.0/gotify-windows-amd64.exe.zip'
  checksum64     = 'c1da8d76b435777aa6bc3643c31bcec9e6f1152a7fbd397228d0898c9255516d'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

# "gotify" is the name of the project's program for sending messages, so call the server gotify-server
$program = @(Get-ChildItem -LiteralPath $tools -Filter 'gotify-windows-*.exe')
if ($program.Count -ne 1) { throw 'The download has unexpected contents' }
Move-Item -LiteralPath $program[0].FullName -Destination (Join-Path $tools 'gotify-server.exe') -Force
