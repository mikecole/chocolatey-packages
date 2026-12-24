$ErrorActionPreference = 'Stop'

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'ePSXe.lnk'
if (Test-Path $shortcut) { Remove-Item $shortcut -Force }

# Remove only the files that the package installed, and folders that are empty then
Get-ChildItem (Get-ChocolateyPath -PathType 'PackagePath') -Filter '*.zip.txt' | ForEach-Object {
  Uninstall-ChocolateyZipPackage -PackageName 'epsxe' -ZipFileName ($_.Name -replace '\.txt$')
}
$folder = Join-Path (Get-ToolsLocation) 'ePSXe'
if (Test-Path $folder) {
  $left = @(Get-ChildItem $folder -Recurse -Force -File)
  if ($left) { Write-Host "Kept your own files in $folder" } else { Remove-Item $folder -Recurse -Force }
}
