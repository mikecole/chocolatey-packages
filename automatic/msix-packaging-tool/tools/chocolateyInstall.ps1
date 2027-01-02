$ErrorActionPreference = 'Stop'

if ([Environment]::OSVersion.Version -lt [version] '10.0.17763') { throw 'MSIX Packaging Tool needs Windows 10 version 1809 or later.' }

# The Microsoft Store can have a newer version than this package
$installed = Get-AppxPackage -Name 'Microsoft.MSIXPackagingTool' | ForEach-Object { [version] $_.Version } | Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '1.2024.405.0' -and -not $env:ChocolateyForce) {
  Write-Host "MSIX Packaging Tool $installed is already installed."
  return
}

$folder = Join-Path $env:TEMP "msix-packaging-tool\$env:ChocolateyPackageVersion"
New-Item $folder -ItemType Directory -Force | Out-Null
$packageArgs = @{
  packageName  = 'msix-packaging-tool'
  fileFullPath = Join-Path $folder 'MSIXPackagingTool.msixbundle'
  url          = 'https://download.microsoft.com/download/e/2/e/e2e923b2-7a3a-4730-969d-ab37001fbb5e/MSIXPackagingtoolv1.2024.405.0.msixbundle'
  checksum     = '659ae7d062ce617329842ae25ef19b93551b75a0efe2a9d0702b6f8285888a90'
  checksumType = 'sha256'
}
Get-ChocolateyWebFile @packageArgs

# This also closes the tool if it is running. Windows can't replace the app while it is open
Add-AppxPackage -Path $packageArgs.fileFullPath -ForceApplicationShutdown
Remove-Item -LiteralPath $folder -Recurse -Force -ErrorAction SilentlyContinue
if (-not (Get-AppxPackage -Name 'Microsoft.MSIXPackagingTool')) { throw 'Windows did not install MSIX Packaging Tool' }
