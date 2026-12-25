$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'droidcamobs'
  fileType       = 'exe'
  url64bit       = 'https://github.com/dev47apps/droidcam-obs-plugin/releases/download/2.5.1/DroidCamOBS.Setup.2.5.1.obs33_1.exe'
  checksum64     = '9fffe57ba1a0d72caabe649cd44e2061e88e806816370f8e4507580250c501ca'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'DroidCam OBS Plugin*'
}

if (Get-OSArchitectureWidth -Compare 32) { throw 'DroidCam OBS needs 64-bit Windows' }

# OBS Studio locks the plugin's files. Closing it could end a stream or a recording, so leave that to the user.
if (Get-Process 'obs64' -ErrorAction SilentlyContinue) { throw 'OBS Studio is running. Close it and try again.' }

Install-ChocolateyPackage @packageArgs

if (-not (Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName)) {
  throw 'The installer finished but did not install the plugin. Is OBS Studio installed?'
}
