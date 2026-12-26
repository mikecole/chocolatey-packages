$ErrorActionPreference = 'Stop'

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'llama.cpp is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'llama-cpp'
  unzipLocation  = $toolsDir
  url64bit       = 'https://github.com/ggml-org/llama.cpp/releases/download/b13368/llama-b13368-bin-win-vulkan-x64.zip'
  checksum64     = '77549767d85ad0fa04d8c5823394baad7b24ee032e2f444b065c65d51e125a07'
  checksumType64 = 'sha256'
}

$urlArm64      = 'https://github.com/ggml-org/llama.cpp/releases/download/b13368/llama-b13368-bin-win-vulkan-arm64.zip'
$checksumArm64 = '2ec662c8493b390b331fd7ac5162a7841f8c41555422f30767326817c0947400'

# 12 is ARM64
if (@(Get-CimInstance Win32_Processor)[0].Architecture -eq 12) {
  $packageArgs.url64bit   = $urlArm64
  $packageArgs.checksum64 = $checksumArm64
}

Install-ChocolateyZipPackage @packageArgs
