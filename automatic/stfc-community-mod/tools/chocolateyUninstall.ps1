$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition
. "$tools\helpers.ps1"

$folder = Get-RememberedFolder
$file = if ($folder) { Join-Path $folder 'version.dll' }

if (-not $file -or -not (Test-Path -LiteralPath $file)) {
  Write-Warning 'STFC Community Mod is already removed from the game folder'
} elseif (-not (Test-ModFile $file)) {
  Write-Warning "$file is not from STFC Community Mod, so it was left alone"
} else {
  Assert-GameClosed $folder
  Remove-Item -LiteralPath $file -Force
  Write-Host "Removed $file. Your settings are still in that folder, in community_patch_settings.toml."
}

if (Test-Path $registryKey) { Remove-Item $registryKey -Recurse -Force }
