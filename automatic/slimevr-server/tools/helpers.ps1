# The SteamVR folder: Steam lists its library folders in libraryfolders.vdf
function Get-SteamVRFolder {
  $steam = 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam', 'HKLM:\SOFTWARE\Valve\Steam' | ForEach-Object {
    (Get-ItemProperty $_ -Name InstallPath -ErrorAction SilentlyContinue).InstallPath
  } | Select-Object -First 1
  if (-not $steam) { return }

  $libraries = @($steam)
  $list = Join-Path $steam 'steamapps\libraryfolders.vdf'
  if (Test-Path $list) {
    $libraries += Select-String -Path $list -Pattern '"path"\s+"(.+?)"' | ForEach-Object { $_.Matches[0].Groups[1].Value -replace '\\\\', '\' }
  }
  # Not Join-Path, which fails for a drive that isn't connected
  $libraries | ForEach-Object { "$_\steamapps\common\SteamVR" } | Where-Object { Test-Path "$_\bin" } | Select-Object -First 1
}
