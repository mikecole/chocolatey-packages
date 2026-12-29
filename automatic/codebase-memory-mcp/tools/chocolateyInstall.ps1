$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'codebase-memory-mcp is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'codebase-memory-mcp'
  url64bit       = 'https://github.com/DeusData/codebase-memory-mcp/releases/download/v0.13.0/codebase-memory-mcp-windows-amd64.zip'
  checksum64     = '8b73424bf60e94f74ab8a87476d69f999c6285400ef9e3e42cf391e7ad5f5f1e'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

# This script would download a second copy into the user's profile
Remove-Item -LiteralPath (Join-Path $tools 'install.ps1') -Force -ErrorAction SilentlyContinue
