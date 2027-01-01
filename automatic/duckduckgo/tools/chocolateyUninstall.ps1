$ErrorActionPreference = 'Stop'

$app = Get-AppxPackage -Name 'DuckDuckGo.DesktopBrowser'
if ($app) {
  $app | Remove-AppxPackage
} else {
  Write-Warning 'DuckDuckGo is already uninstalled'
}

# The browser adds a desktop shortcut when it starts, and Windows leaves it behind
$shortcut = Join-Path ([Environment]::GetFolderPath('Desktop')) 'DuckDuckGo.lnk'
if ((Test-Path -LiteralPath $shortcut) -and -not (Get-AppxPackage -Name 'DuckDuckGo.DesktopBrowser')) {
  $target = (New-Object -ComObject WScript.Shell).CreateShortcut($shortcut).TargetPath
  if (-not $target -or $target -like '*DuckDuckGo*') { Remove-Item -LiteralPath $shortcut -Force }
}
