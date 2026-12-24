$ErrorActionPreference = 'Stop'

# ePSXe saves memory cards and settings in its own folder, which users can't change in the package's folder
$folder = Join-Path (Get-ToolsLocation) 'ePSXe'

$packageArgs = @{
  packageName   = 'epsxe'
  unzipLocation = $folder
  url           = 'https://www.epsxe.com/files/ePSXe2018.zip'
  checksum      = 'ec0d0e235f839261818acc5118cd810a7193b0fbcbd339517f884dffc31792bb'
  checksumType  = 'sha256'
}

Install-ChocolateyZipPackage @packageArgs

$exe = Join-Path $folder 'ePSXe.exe'
if (-not (Test-Path $exe)) { throw "$exe not found in the archive" }
$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'ePSXe.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe -WorkingDirectory $folder
