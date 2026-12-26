$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
. (Join-Path $toolsDir 'helpers.ps1')

$tempDir = Join-Path $env:TEMP "chocolatey\$env:ChocolateyPackageName\$env:ChocolateyPackageVersion"
New-Item $tempDir -ItemType Directory -Force | Out-Null
$installer = Join-Path $tempDir 'izpack-installer.jar'

$packageArgs = @{
  packageName  = 'izpack'
  fileFullPath = $installer
  url          = 'https://repo1.maven.org/maven2/org/codehaus/izpack/izpack-dist/5.2.7/izpack-dist-5.2.7-installer.jar'
  checksum     = '0349c5adfedad5bc0d974edd70db4dd7180aab8379d79f17ec07f27aef517434'
  checksumType = 'sha256'
}

Get-ChocolateyWebFile @packageArgs

# Otherwise the installer adds a second entry to the list of installed programs
Uninstall-IzPack

$folder = Join-Path $env:ProgramFiles 'IzPack'
$answers = Join-Path $tempDir 'auto-install.xml'
(Get-Content (Join-Path $toolsDir 'auto-install.xml') -Raw).Replace('@INSTALLPATH@', $folder) | Set-Content $answers -Encoding UTF8

# Without a window, the installer doesn't set the name for the list of installed programs itself
Start-ChocolateyProcessAsAdmin -ExeToRun (Get-Java) -Statements "-DUNINSTALL_NAME=IzPack -jar `"$installer`" `"$answers`"" | Out-Null
if (-not (Test-Path (Join-Path $folder 'bin\compile.bat'))) { throw 'The installer of IzPack did not install it' }

Remove-Item $installer, $answers -Force -ErrorAction SilentlyContinue
