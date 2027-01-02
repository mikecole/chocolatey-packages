$ErrorActionPreference = 'Stop'
. "$(Split-Path -Parent $MyInvocation.MyCommand.Definition)\helpers.ps1"

# Up to 1.5.2, the package unpacked the app into its own folder and made this shortcut itself
$oldShortcut = Join-Path $env:ProgramData 'Microsoft\Windows\Start Menu\Lyrics Finder.lnk'
if (Test-Path $oldShortcut) { Remove-Item $oldShortcut -Force }

# The app updates itself, so it can already be at this version or a newer one
$version = [version] '1.8.2'
$installed = Get-UninstallRegistryKey -SoftwareName 'MediaHuman Lyrics Finder*' | Select-Object -First 1
if ($installed -and $installed.DisplayVersion -match '^\d+(\.\d+)+' -and [version] $Matches[0] -ge $version -and -not $env:ChocolateyForce) {
  Write-Host "MediaHuman Lyrics Finder $($installed.DisplayVersion) is already installed"
  return
}

$packageArgs = @{
  packageName    = 'lyricsfinder'
  fileType       = 'exe'
  url            = 'https://www.mediahuman.com/files/LyricsFinder.exe'
  checksum       = '8cd3ff3e2b9a3945900b1471f0aa543c0d2294cdab4554bf121f9f4926b60ac3'
  checksumType   = 'sha256'
  url64bit       = 'https://www.mediahuman.com/files/LyricsFinder-x64.exe'
  checksum64     = '6a9f97359e82801de8707e9284f6107a5e00886c29547691efac45b82e872fb2'
  checksumType64 = 'sha256'
  silentArgs     = "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /LOG=`"$env:TEMP\lyricsfinder.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 3010)
  softwareName   = 'MediaHuman Lyrics Finder*'
}

Stop-LyricsFinder
Install-ChocolateyPackage @packageArgs

# The setup opens the app, also when it's silent
for ($i = 0; $i -lt 10 -and -not (Get-Process 'LyricsFinder' -ErrorAction SilentlyContinue); $i++) { Start-Sleep -Seconds 1 }
Stop-LyricsFinder
