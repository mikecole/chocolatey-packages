$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Regshot Advanced is only available for 64-bit Windows.' }

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$zip = Join-Path $toolsDir 'Regshot.3.0.0.Debug.Unicode.zip'

# The zip is in the package: see VERIFICATION.txt
Get-ChocolateyUnzip -PackageName 'regshot-advanced' -FileFullPath $zip -Destination $toolsDir
Remove-Item -LiteralPath $zip -Force -ErrorAction SilentlyContinue

# The settings in the zip are the author's own: in German, and with folders of their computer
$ini = Join-Path $toolsDir 'regshot.ini'
$ansi = [Text.Encoding]::GetEncoding(1252)
$text = [IO.File]::ReadAllText($ini, $ansi)
$settings = [ordered] @{
  Title    = 'Default'
  Language = 'English'
  BaseDir  = '%USERPROFILE%\Documents\Regshot'
  Editor   = 'notepad.exe'
  TXTFile  = '1'
  AU3File  = '0'
}
foreach ($name in $settings.Keys) {
  $value = "$name=$($settings[$name])".Replace('$', '$$')
  $text = ([regex] "(?m)^$name=[^\r\n]*").Replace($text, $value, 1)
}
[IO.File]::WriteAllText($ini, $text, $ansi)

# It reads its settings and templates from the folder it starts in, so no shim, just a Start menu shortcut
$exe = Join-Path $toolsDir 'Regshot-x64-Unicode-dbg.exe'
New-Item "$exe.ignore" -Type File -Force | Out-Null

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Regshot Advanced.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe -WorkingDirectory $toolsDir
