$ErrorActionPreference = 'Stop'

$app = Get-AppxPackage -Name 'Microsoft.MSIXPackagingTool'
if ($app) {
  $app | Remove-AppxPackage
} else {
  Write-Warning 'MSIX Packaging Tool is already uninstalled'
}
