$ErrorActionPreference = 'Stop'

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'llama.cpp is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'llama-cpp'
  unzipLocation  = $toolsDir
  url64bit       = 'https://github.com/ggml-org/llama.cpp/releases/download/b13865/llama-b13865-bin-win-vulkan-x64.zip'
  checksum64     = 'de6308c8e95f087e4cd9189b1e26eb731738677f6e312f9fbd008eed10121305'
  checksumType64 = 'sha256'
}

$urlArm64      = 'https://github.com/ggml-org/llama.cpp/releases/download/b13865/llama-b13865-bin-win-vulkan-arm64.zip'
$checksumArm64 = '68309c2e2f554da1bc5f2d2e72498c0f6dbd1bcd5f631ff13a8976e59c9eb5b3'

# 12 is ARM64
if (@(Get-CimInstance Win32_Processor)[0].Architecture -eq 12) {
  $packageArgs.url64bit   = $urlArm64
  $packageArgs.checksum64 = $checksumArm64
}

Install-ChocolateyZipPackage @packageArgs
