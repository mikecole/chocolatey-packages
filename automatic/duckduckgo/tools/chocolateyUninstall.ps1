$ErrorActionPreference = 'Stop'

$app = Get-AppxPackage -Name 'DuckDuckGo.DesktopBrowser'
if ($app) {
  $app | Remove-AppxPackage
} else {
  Write-Warning 'DuckDuckGo is already uninstalled'
}
