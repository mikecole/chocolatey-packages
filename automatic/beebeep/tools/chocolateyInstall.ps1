$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'BeeBEEP is only available for 64-bit Windows.' }

$pp = Get-PackageParameters
$options = ''
if ($pp.DesktopIcon) { $options += ' DESKTOPICON=1' }
if ($pp.Firewall) {
  if ($pp.Firewall -notin 'all', 'private', 'none') { throw 'The Firewall parameter must be all, private or none.' }
  $options += " FIREWALL=$("$($pp.Firewall)".ToLower())"
}

$packageArgs = @{
  packageName    = 'beebeep'
  fileType       = 'msi'
  url64bit       = 'https://github.com/mastroddi/beebeep/releases/download/v6.0.2/beebeep-6.0.2-windows-x64.msi'
  checksum64     = '7bcd2cc3d636ab19ef323e1c2df6e5ecb4a827e4a6b0f9e6e9a1f952c106db7c'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\beebeep.$env:ChocolateyPackageVersion.MsiInstall.log`"$options"
  validExitCodes = @(0, 3010, 1641)
  softwareName   = 'BeeBEEP'
}

# The package for BeeBEEP 5 made these itself, and they point to files that are gone now
$shell = New-Object -ComObject WScript.Shell
foreach ($folder in 'CommonDesktopDirectory', 'CommonPrograms') {
  $shortcut = Join-Path ([Environment]::GetFolderPath($folder)) 'beeBEEP.lnk'
  if ((Test-Path $shortcut) -and $shell.CreateShortcut($shortcut).TargetPath -like "$env:ChocolateyInstall\lib\beebeep\*") { Remove-Item $shortcut }
}

Install-ChocolateyPackage @packageArgs
