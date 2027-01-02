$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has the Vulkan Runtime for 64-bit Windows only.' }

$packageArgs = @{
  packageName    = 'vulkan-runtime'
  fileType       = 'exe'
  url64bit       = 'https://sdk.lunarg.com/sdk/download/1.4.370.0/windows/VulkanRT-X64-1.4.370.0-Installer.exe'
  checksum64     = '4f4951fbe5079805157d17a9138f1dcbc82eb4dac6c362e646e98282a7e02856'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
}

Install-ChocolateyPackage @packageArgs

# The installer shows no error if it is silent
$loader = Join-Path ([Environment]::GetFolderPath('Windows')) 'System32\vulkan-1.dll'
if (-not (Test-Path -LiteralPath $loader)) { throw "The installer finished, but $loader is missing" }
Write-Host "vulkan-1.dll is version $((Get-Item -LiteralPath $loader).VersionInfo.FileVersion)."
