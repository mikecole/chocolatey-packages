$ErrorActionPreference = 'Stop'

$key = Get-UninstallRegistryKey -SoftwareName 'SnapGene' | Select-Object -First 1
if (-not $key) {
  Write-Warning 'SnapGene is already uninstalled'
  return
}

# The command in the registry is "<folder>\Uninstall.exe" /S
$uninstaller = $key.UninstallString -replace '^"([^"]+)".*$', '$1'
Uninstall-ChocolateyPackage -PackageName 'snapgene-viewer' -FileType 'exe' -SilentArgs '/S' -File $uninstaller -ValidExitCodes @(0)

# The uninstaller starts a copy of itself and returns at once
for ($i = 0; $i -lt 60 -and (Test-Path -LiteralPath $uninstaller); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw 'The uninstaller of SnapGene did not finish. Close SnapGene and try again.' }

# The uninstaller of 9.0.1 leaves folders with Qt plugins behind
$folder = Split-Path -Parent $uninstaller
if ((Split-Path -Leaf $folder) -eq 'SnapGene' -and (Test-Path -LiteralPath $folder)) {
  Remove-Item -LiteralPath $folder -Recurse -Force
}
