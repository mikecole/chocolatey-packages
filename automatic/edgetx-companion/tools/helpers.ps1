function Stop-Companion([string] $Folder) {
  $running = Get-Process | Where-Object { $_.Path -like "$Folder\*" }
  if ($running) {
    Write-Warning 'Closing EdgeTX Companion.'
    $running | Stop-Process -Force -ErrorAction SilentlyContinue
    $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
  }
}

function Uninstall-Companion([string] $Name) {
  [array] $keys = Get-UninstallRegistryKey -SoftwareName $Name
  if ($keys.Count -eq 0) {
    Write-Warning "$Name is already uninstalled"
    return
  }
  if ($keys.Count -gt 1) {
    Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
    return
  }

  if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
  $uninstaller = $Matches[1]
  $key = $keys[0].PSPath
  Stop-Companion (Split-Path $uninstaller)

  # The uninstaller carries on in the background, so wait until it has removed itself and its registry key
  Uninstall-ChocolateyPackage -PackageName 'edgetx-companion' -FileType 'exe' -SilentArgs '/S' -ValidExitCodes @(0) -File $uninstaller
  for ($i = 0; $i -lt 120 -and ((Test-Path -LiteralPath $uninstaller) -or (Test-Path -LiteralPath $key)); $i++) { Start-Sleep -Seconds 1 }
  if (Test-Path -LiteralPath $uninstaller) { throw "The EdgeTX Companion uninstaller did not finish: $uninstaller is still there" }

  # The uninstaller leaves an empty folder, and a file type that opens a program that is gone
  $parent = "$env:ProgramFiles\EdgeTX"
  if ((Test-Path -LiteralPath $parent) -and -not (Get-ChildItem -LiteralPath $parent -Recurse -Force -File)) { Remove-Item -LiteralPath $parent -Recurse -Force -ErrorAction SilentlyContinue }
  $type = 'HKLM:\Software\Classes\EdgeTX Settings File'
  $command = "$((Get-ItemProperty -LiteralPath "$type\shell\open\command" -ErrorAction SilentlyContinue).'(default)')"
  if ((Test-Path -LiteralPath $type) -and -not ($command -match '^"?(.+?\.exe)"?' -and (Test-Path -LiteralPath $Matches[1]))) { Remove-Item -LiteralPath $type -Recurse -Force }
}
