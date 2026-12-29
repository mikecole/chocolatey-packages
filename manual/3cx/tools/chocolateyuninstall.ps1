$ErrorActionPreference = 'Stop'

$appName = '3CXDMCC.3CX'

Get-Process -Name '3CXSoftphone' -ErrorAction SilentlyContinue | Stop-Process -Force

$provisioned = Get-AppxProvisionedPackage -Online | Where-Object { $_.DisplayName -eq $appName }
$installed = Get-AppxPackage -Name $appName -AllUsers
if (-not $provisioned -and -not $installed) {
    Write-Warning '3CX has already been uninstalled by other means.'
    return
}

$provisioned | Remove-AppxProvisionedPackage -Online | Out-Null
Get-AppxPackage -Name $appName -AllUsers | Remove-AppxPackage -AllUsers
