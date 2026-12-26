$ErrorActionPreference = 'Stop'

$keys = @(Get-UninstallRegistryKey -SoftwareName 'Orange *' | Where-Object { $_.PSChildName -eq 'OrangeCanvas' })
if (-not $keys) {
  Write-Warning 'Orange is already uninstalled, or another user installed it'
  return
}

foreach ($key in $keys) {
  if ($key.UninstallString -notmatch '^"(.+\\([^\\"]+\.exe))" (/\w+)$') { throw "Unexpected uninstall command: $($key.UninstallString)" }
  $uninstaller = $Matches[1]
  $scope = $Matches[3]
  $folder = Split-Path -Parent $uninstaller

  # With _?= the uninstaller doesn't move itself to another folder, so that Chocolatey can wait for it.
  # It must be the last argument, without quotes.
  Uninstall-ChocolateyPackage -PackageName 'orange3' -FileType 'exe' -SilentArgs "$scope /S _?=$folder" -File $uninstaller -ValidExitCodes @(0)

  # It can't delete itself while it runs
  Remove-Item -LiteralPath $uninstaller -Force -ErrorAction SilentlyContinue
  if ((Test-Path -LiteralPath $folder) -and -not (Get-ChildItem -LiteralPath $folder -Force)) { Remove-Item -LiteralPath $folder -Force }
}
