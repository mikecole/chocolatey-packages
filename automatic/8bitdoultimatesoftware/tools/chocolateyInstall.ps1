$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName   = '8bitdoultimatesoftware'
  unzipLocation = $toolsDir
  url           = 'https://download.8bitdo.com/Ultimate-Software/8BitDo-Ultimate-Software-for-Windows.zip'
  checksum      = '01dab0c15e7a830caf5d43ce932a6a6ebca66b0d627698dab661ca23eef3d149'
  checksumType  = 'sha256'
}

Install-ChocolateyZipPackage @packageArgs

# The archive has one folder with a partly Chinese name, which Windows shows as other characters
[array] $exe = Get-ChildItem $toolsDir -Recurse -Filter '8BitDo Ultimate Software.exe'
if ($exe.Count -ne 1) { throw "Expected one 8BitDo Ultimate Software program in the archive, but found $($exe.Count)" }

# The program saves files in its own folder, which users can't change in the package's folder
$folder = Join-Path (Get-ToolsLocation) '8BitDoUltimateSoftware'
New-Item $folder -ItemType Directory -Force | Out-Null
Get-ChildItem -LiteralPath $exe[0].DirectoryName | Copy-Item -Destination $folder -Recurse -Force
Remove-Item -LiteralPath $exe[0].DirectoryName -Recurse -Force

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) '8BitDo Ultimate Software.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath (Join-Path $folder $exe[0].Name) -WorkingDirectory $folder
