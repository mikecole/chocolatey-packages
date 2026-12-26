function Get-OrangeKey {
  @(Get-UninstallRegistryKey -SoftwareName 'Orange *' | Where-Object { $_.PSChildName -eq 'OrangeCanvas' })
}

function Uninstall-Orange($Key) {
  if ($Key.UninstallString -notmatch '^"(.+\\[^\\"]+\.exe)" (/\w+)$') { throw "Unexpected uninstall command: $($Key.UninstallString)" }
  $uninstaller = $Matches[1]
  $scope = $Matches[2]
  $folder = Split-Path -Parent $uninstaller

  # Files in use can't be removed, and would break Orange
  $running = @(Get-Process | Where-Object { $_.Path -and $_.Path.StartsWith("$folder\", [StringComparison]::OrdinalIgnoreCase) })
  if ($running) { throw "Orange is running ($($running[0].ProcessName)). Close it and try again." }

  # With _?= the uninstaller doesn't move itself to another folder, so that Chocolatey can wait for it.
  # It must be the last argument, without quotes.
  Uninstall-ChocolateyPackage -PackageName 'orange3' -FileType 'exe' -SilentArgs "$scope /S _?=$folder" -File $uninstaller -ValidExitCodes @(0)

  # It can't delete itself while it runs
  Remove-Item -LiteralPath $uninstaller -Force -ErrorAction SilentlyContinue
  if ((Test-Path -LiteralPath $folder) -and -not (Get-ChildItem -LiteralPath $folder -Force)) { Remove-Item -LiteralPath $folder -Force }
}
