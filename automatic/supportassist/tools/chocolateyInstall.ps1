$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Dell SupportAssist is only available for 64-bit Windows.' }
# 12 is ARM64, which has its own installer
if (@(Get-CimInstance Win32_Processor)[0].Architecture -eq 12) { throw 'This package only has Dell SupportAssist for Intel and AMD processors.' }

$version = '5.3.0.3997'

# SupportAssist updates itself, and its installer refuses to install an older version
$installed = @(Get-UninstallRegistryKey -SoftwareName 'Dell SupportAssist' | Where-Object { [version] $_.DisplayVersion -gt [version] $version })
if ($installed) {
  Write-Warning "Dell SupportAssist $($installed[0].DisplayVersion) is already installed, which is newer than $version. Keeping it."
  return
}

# Dell's own installer downloads these files too. The MSI reads the CAB files from its own folder.
$baseUrl = 'https://downloads.dell.com/serviceability/Catalog/x64/5.3.0.3997'
$files = [ordered] @{
  'SupportAssist_x64.msi' = 'db90bfb6d1fc81640701f966d97a6c7985ae79b67f417bd35bb1a9308d41d261'
  'BASE.cab'              = '84a14ee53c731ee8a346caa397ae5b02a5aeea88e14bcfcc346f6f2f37867659'
  'CORE.cab'              = 'a0aab43b50c9f4b39abec50ec26e97c923c15bb39513e891e5f0b69c31f2095d'
  'DTM.cab'               = '6d7ed9366f8dd433f54f7a46d09c8fe86d192cc17e888108a1b426bd3e6d0a3e'
  'FULL.cab'              = '7d337441a66eaa2d4a21d59109a7859829952b81f847675642f2bff4c54c97c3'
  'HWDIAGS.cab'           = 'acfbc9ab4cbcb2fb6615ad57e80a25b6c09dd08ce580c4626688b34c24e2f74c'
  'SACH.cab'              = '0d0904e48c01638efe33320b4d2d44e001676ab7897d73c9612aab3c28c1f54b'
  'SOFTWARE.cab'          = 'acac0ef6f97b993cfdd7650b2e25fb1c45655603fffe800a77b1f89a802674b5'
}

$folder = Get-PackageCacheLocation
foreach ($file in $files.Keys) {
  Get-ChocolateyWebFile -PackageName 'supportassist' -FileFullPath (Join-Path $folder $file) `
    -Url64bit "$baseUrl/$file" -Checksum64 $files[$file] -ChecksumType64 'sha256' | Out-Null
}

# Each CAB file is a feature with the same name. Dell also leaves out RAAS (remediation) by default.
$features = ($files.Keys -like '*.cab' -replace '\.cab$') -join ','
$packageArgs = @{
  packageName    = 'supportassist'
  fileType       = 'msi'
  file64         = Join-Path $folder 'SupportAssist_x64.msi'
  silentArgs     = "/qn /norestart REBOOT=ReallySuppress ADDLOCAL=`"$features`" SOURCE=Dell /l*v `"$env:TEMP\supportassist.$version.MsiInstall.log`""
  validExitCodes = @(0, 3010, 1641)
}
Install-ChocolateyInstallPackage @packageArgs

# About 330 MB that Windows doesn't need any more
$files.Keys | ForEach-Object { Remove-Item (Join-Path $folder $_) -Force -ErrorAction SilentlyContinue }
