$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'DuckDuckGo is only available for 64-bit Windows.' }
if ([Environment]::OSVersion.Version -lt [version] '10.0.19041') { throw 'DuckDuckGo needs Windows 10 version 2004 or later.' }

$installed = Get-AppxPackage -Name 'DuckDuckGo.DesktopBrowser' | ForEach-Object { [version] $_.Version } | Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '0.185.2.0' -and -not $env:ChocolateyForce) {
  Write-Host "DuckDuckGo $installed is already installed."
  return
}

$folder = Join-Path $env:TEMP "duckduckgo\$env:ChocolateyPackageVersion"
New-Item $folder -ItemType Directory -Force | Out-Null
$packageArgs = @{
  packageName    = 'duckduckgo'
  fileFullPath   = Join-Path $folder 'DuckDuckGo.msixbundle'
  url64bit       = 'https://windows-cdn.duck.com/d5c04536-5379-4709-8d19-d13fdd456ff6/0.185.2.0/DuckDuckGo_0.185.2.0.msixbundle'
  checksum64     = 'd57047cd3e746c5c1040e7ff1dc4bc813367ecac001effdc52eabd17916af83c'
  checksumType64 = 'sha256'
}
Get-ChocolateyWebFile @packageArgs

# This also closes the browser if it is running. Windows can't replace the app while it is open
Add-AppxPackage -Path $packageArgs.fileFullPath -ForceApplicationShutdown -ForceUpdateFromAnyVersion
Remove-Item -LiteralPath $folder -Recurse -Force -ErrorAction SilentlyContinue
if (-not (Get-AppxPackage -Name 'DuckDuckGo.DesktopBrowser')) { throw 'Windows did not install DuckDuckGo' }
