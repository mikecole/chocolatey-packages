$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'agent-browser is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

# The instructions for agents are not part of the program. They are in the npm package of the same version, a .tar in a .gz.
$skillsArgs = @{
  packageName  = 'agent-browser'
  fileFullPath = Join-Path $tools 'skills.tgz'
  url          = 'https://registry.npmjs.org/agent-browser/-/agent-browser-0.45.1.tgz'
  checksum     = '52a86896cf9ffe50f37940887dbaa5005b838368b40683d12ebb8537e8685c956c18435455f07bec282cd0c2395a0b6a230dc9a7e75616ab20b08f8cc9a33fe9'
  checksumType = 'sha512'
}
Get-ChocolateyWebFile @skillsArgs
Get-ChocolateyUnzip -FileFullPath $skillsArgs.fileFullPath -Destination $tools -PackageName $skillsArgs.packageName
Remove-Item -LiteralPath $skillsArgs.fileFullPath -Force
$tar = @(Get-ChildItem -LiteralPath $tools -Filter '*.tar')
if ($tar.Count -ne 1) { throw 'The download has unexpected contents' }

# Remove the instructions of the previous version
$folder = Join-Path $tools 'package'
if (Test-Path -LiteralPath $folder) { Remove-Item -LiteralPath $folder -Recurse -Force }
Get-ChocolateyUnzip -FileFullPath $tar[0].FullName -Destination $tools -PackageName $skillsArgs.packageName
Remove-Item -LiteralPath $tar[0].FullName -Force

# The program looks for the instructions in the folders above it
$packageArgs = @{
  packageName    = 'agent-browser'
  fileFullPath   = Join-Path $folder 'bin\agent-browser.exe'
  url64bit       = 'https://github.com/vercel-labs/agent-browser/releases/download/v0.45.1/agent-browser-win32-x64.exe'
  checksum64     = 'a90d64f8b010b0fcba570b4835ccbf8e5b6ca3b0ac9bc325ecb03fa96b19fa29'
  checksumType64 = 'sha256'
}
Get-ChocolateyWebFile @packageArgs
