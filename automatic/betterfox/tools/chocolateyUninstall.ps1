$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
. "$toolsDir\helpers.ps1"

$found = $false
foreach ($target in @($browsers.Keys | ForEach-Object { Get-BrowserProfile $_ })) {
  $userJs = Join-Path $target.Path 'user.js'
  $state = Get-UserJsState $userJs
  if ($state -notin 'Installed', 'Changed') { continue }

  if ($state -eq 'Installed') { Remove-Item -LiteralPath $userJs }
  else { Write-Warning "user.js was edited, so the edited file was kept as $(Move-UserJs $userJs 'edited')" }
  $found = $true
  Write-Host "Removed Betterfox from the $($target.Browser) profile '$($target.Name)'"

  if (Test-Path -LiteralPath "$userJs.before-betterfox") {
    Move-Item -LiteralPath "$userJs.before-betterfox" -Destination $userJs
    Write-Host "Put your own user.js back: $userJs"
  }
}
if ($found) { Write-Warning 'The browser keeps the settings it has already read from Betterfox. To undo one, reset it in about:config.' }
