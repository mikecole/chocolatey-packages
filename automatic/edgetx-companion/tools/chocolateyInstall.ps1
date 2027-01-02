$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'EdgeTX Companion is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition
. (Join-Path $tools 'helpers.ps1')

$packageArgs = @{
  packageName    = 'edgetx-companion'
  url64bit       = 'https://github.com/EdgeTX/edgetx/releases/download/v2.12.6/edgetx-cpn-win64-v2.12.6.zip'
  checksum64     = 'b01a22273fb091083904f25724f937c88a26a1066e683ff80f4b7755381e0366'
  checksumType64 = 'sha256'
  unzipLocation  = Join-Path $tools 'unpacked'
}
Install-ChocolateyZipPackage @packageArgs

$installer = @(Get-ChildItem -LiteralPath $packageArgs.unzipLocation -Filter 'companion-windows-*.exe')
if ($installer.Count -ne 1 -or $installer[0].Name -notmatch '^companion-windows-(\d+\.\d+)\.\d+\.exe$') { throw 'The installer was not found in the zip' }
$name = "EdgeTX Companion $($Matches[1])"

# The installer can't replace files that are in use
Stop-Companion "$env:ProgramFiles\EdgeTX"

Install-ChocolateyInstallPackage -PackageName 'edgetx-companion' -FileType 'exe' -SilentArgs '/S' -ValidExitCodes @(0) -File $installer[0].FullName
Remove-Item -LiteralPath $packageArgs.unzipLocation -Recurse -Force
Set-Content -LiteralPath (Join-Path $tools 'installed.txt') -Value $name -Encoding Ascii

# Every release series installs next to the earlier ones, so remove the one from the previous version of this package
if ($env:ChocolateyPreviousPackageVersion -match '^(\d+\.\d+)\.' -and "EdgeTX Companion $($Matches[1])" -ne $name) { Uninstall-Companion "EdgeTX Companion $($Matches[1])" }
