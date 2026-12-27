$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'JupyterLab Desktop is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'jupyterlab-desktop'
  fileType       = 'exe'
  url64bit       = 'https://github.com/jupyterlab/jupyterlab-desktop/releases/download/v4.6.3-1/JupyterLab-Setup-Windows-x64.exe'
  checksum64     = '2229631ee9355d8be01aa10f3da4d50dcea5c14fcac105d92361bad926f42be5'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'JupyterLab*'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+' } | ForEach-Object { [version] ($_.DisplayVersion -replace '-', '.') } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '4.6.3.1' -and -not $env:ChocolateyForce) {
  Write-Host "JupyterLab Desktop $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
