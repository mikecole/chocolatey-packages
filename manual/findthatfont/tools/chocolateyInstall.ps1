$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'findthatfont'
  fileType       = 'exe'
  url            = 'https://github.com/mlagerberg/FindThatFont-/releases/download/1.0.0/findthatfont.exe'
  checksum       = '5b85ad74b7a837afd7a077df6f0b2fff0240db8de4469e87e0c0e7faa156bc6b'
  checksumType   = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'FindThatFont!*'
}
Install-ChocolateyPackage @packageArgs

$key = Get-UninstallRegistryKey -SoftwareName 'FindThatFont!*' | Select-Object -First 1
if (-not $key) { throw 'FindThatFont! was not installed.' }
$folder = Split-Path -Parent $key.UninstallString.Trim('"')

# The program's own launcher, findthatfont.exe, only shows a help box on current Windows. Let the shortcuts that
# the setup created start its engine directly, which works. The uninstaller still removes them.
$shortcuts = @(
  Join-Path ([Environment]::GetFolderPath('Programs')) 'FindThatFont!\FindThatFont!.lnk'
  Join-Path ([Environment]::GetFolderPath('DesktopDirectory')) 'FindThatFont!.lnk'
)
foreach ($shortcut in $shortcuts | Where-Object { Test-Path -LiteralPath $_ }) {
  $shortcutArgs = @{
    ShortcutFilePath = $shortcut
    TargetPath       = Join-Path $folder 'xulrunner\xulrunner.exe'
    Arguments        = '"{0}"' -f (Join-Path $folder 'application.ini')
    WorkingDirectory = $folder
    IconLocation     = Join-Path $folder 'chrome\icons\default\xul-main.ico'
  }
  Install-ChocolateyShortcut @shortcutArgs
}
