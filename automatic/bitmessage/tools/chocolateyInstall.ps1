$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$exe = Join-Path $toolsDir 'Bitmessage.exe'

$packageArgs = @{
  packageName  = 'bitmessage'
  fileFullPath = $exe
  url          = 'https://github.com/Bitmessage/PyBitmessage/releases/download/0.6.3.2/Bitmessage_x86_0.6.3.2.exe'
  checksum     = 'e714337ac069b06aa5ba66cc37c55ebf6da0546838e96850818474544742fe58'
  checksumType = 'sha256'
}

Get-ChocolateyWebFile @packageArgs

# Don't let the command wait until the window is closed
Set-Content -Path "$exe.gui" -Value ''

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Bitmessage.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe -WorkingDirectory $toolsDir
