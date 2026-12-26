$ErrorActionPreference = 'Stop'

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$appDir = Join-Path $toolsDir 'DataCleaner'

# The libraries have their version in the file name, so don't mix them with older ones
if (Test-Path -LiteralPath $appDir) { Remove-Item -LiteralPath $appDir -Recurse -Force }

$packageArgs = @{
  packageName   = 'datacleaner'
  unzipLocation = $toolsDir
  url           = 'https://github.com/datacleaner/DataCleaner/releases/download/DataCleaner-5.10.2/DataCleaner-5.10.2.zip'
  checksum      = '3c71805a1e2271e8eb243bb8281ea56f8d8adbc4d243e0a68862ce92824f43aa'
  checksumType  = 'sha256'
}

Install-ChocolateyZipPackage @packageArgs

$jar = Join-Path $appDir 'DataCleaner.jar'
if (-not (Test-Path -LiteralPath $jar)) { throw 'DataCleaner.jar is not in the archive' }

# The app's own datacleaner.cmd saves the settings of the user in the app's folder, where the next upgrade would delete them.
# This one leaves them where the app puts them by default, in the profile of the user.
Install-BinFile -Name 'datacleaner' -Path (Join-Path $toolsDir 'datacleaner.cmd')

# The folder of Java changes with each Java update, so let Windows find javaw.exe in the PATH when the shortcut is opened.
# The memory limit is the one that the app's own script uses. Window style 7 is minimized.
$shortcutArgs = @{
  shortcutFilePath = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'DataCleaner.lnk'
  targetPath       = Join-Path $env:SystemRoot 'System32\cmd.exe'
  arguments        = "/c start `"`" javaw.exe -Xmx1024m -jar `"$jar`""
  workingDirectory = $appDir
  iconLocation     = Join-Path $toolsDir 'datacleaner.ico'
  windowStyle      = 7
}
Install-ChocolateyShortcut @shortcutArgs
