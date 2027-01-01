$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$setup = Join-Path $toolsDir 'speex_win32_1.0.4_setup.exe'

# The setup is in the package: see VERIFICATION.txt
$packageArgs = @{
  packageName    = 'speex'
  fileType       = 'exe'
  file           = $setup
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0)
}
Install-ChocolateyInstallPackage @packageArgs
Remove-Item $setup -Force -ErrorAction SilentlyContinue

$key = Get-UninstallRegistryKey -SoftwareName 'Speex*' | Select-Object -First 1
if (-not $key) { throw 'Speex was not installed.' }
$folder = Split-Path -Parent $key.UninstallString.Trim('"')
'speexenc', 'speexdec' | ForEach-Object { Install-BinFile -Name $_ -Path (Join-Path $folder "$_.exe") }
