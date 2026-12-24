# Uninstalls GKrellM without prompts, given its entry in the registry
function Uninstall-GKrellM($key) {
  if ($key.UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($key.UninstallString)" }
  $uninstaller = $Matches[1]
  $keyPath = $key.PSPath
  $folder = Split-Path -Parent $uninstaller

  # Windows can't remove the files of a running program
  [array] $running = Get-Process 'gkrellm', 'gkrellmd' -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
  if ($running) {
    Write-Host 'Closing GKrellM'
    $running | Stop-Process -Force
    $running | Wait-Process -Timeout 10 -ErrorAction SilentlyContinue
  }

  Uninstall-ChocolateyPackage -PackageName 'gkrellm' -FileType 'exe' -SilentArgs '/S' -ValidExitCodes @(0) -File $uninstaller

  # The uninstaller copies itself to the temp folder, returns at once and carries on in the background,
  # so wait until it has removed itself
  for ($i = 0; $i -lt 180 -and ((Test-Path -LiteralPath $uninstaller) -or (Test-Path -LiteralPath $keyPath)); $i++) { Start-Sleep -Seconds 1 }
  if (Test-Path -LiteralPath $uninstaller) { throw "The GKrellM uninstaller did not finish: $uninstaller is still there" }

  # It leaves its own folder behind, so remove that if it holds no files
  if ((Test-Path -LiteralPath $folder) -and -not (Get-ChildItem -LiteralPath $folder -Recurse -File -Force)) {
    Remove-Item -LiteralPath $folder -Recurse -Force
  }
}
