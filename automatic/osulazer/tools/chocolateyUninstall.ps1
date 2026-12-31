$ErrorActionPreference = 'Stop'

$key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\osulazer'
if (-not (Test-Path -LiteralPath $key)) {
  Write-Warning 'osu!(lazer) is already uninstalled'
  return
}
$command = (Get-ItemProperty -LiteralPath $key).UninstallString
if ($command -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $command" }
$uninstaller = $Matches[1]

# A running game keeps its files in use
$folder = Split-Path $uninstaller
$running = Get-Process | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Closing osu!(lazer).'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Uninstall-ChocolateyPackage -PackageName 'osulazer' -FileType 'exe' -SilentArgs '--uninstall --silent' -ValidExitCodes @(0) -File $uninstaller
for ($i = 0; $i -lt 60 -and ((Test-Path -LiteralPath $uninstaller) -or (Test-Path -LiteralPath $key)); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $key) { throw 'The osu!(lazer) uninstaller did not finish' }

# The uninstaller can leave an empty folder, or one with only a marker file
if ((Test-Path -LiteralPath $folder) -and -not (Get-ChildItem -LiteralPath $folder -Recurse -Force -Include *.exe, *.dll)) { Remove-Item -LiteralPath $folder -Recurse -Force -ErrorAction SilentlyContinue }

# The game adds a link type for Discord when it starts, and the uninstaller leaves it behind
$link = 'HKCU:\Software\Classes\discord-1216669957799018608'
$command = "$((Get-ItemProperty -LiteralPath "$link\shell\open\command" -ErrorAction SilentlyContinue).'(default)')"
if ($command -match '^"?(.+?\.exe)"?' -and -not (Test-Path -LiteralPath $Matches[1])) { Remove-Item -LiteralPath $link -Recurse -Force }
