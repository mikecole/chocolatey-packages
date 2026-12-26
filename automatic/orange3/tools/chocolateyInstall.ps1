$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Orange is only available for 64-bit Windows.' }

# Update an installation where it is, so that there is no second one next to it
$scope = '/AllUsers'
$installed = @(Get-UninstallRegistryKey -SoftwareName 'Orange *' | Where-Object { $_.PSChildName -eq 'OrangeCanvas' })
if ($installed -and -not ($installed | Where-Object { $_.PSPath -match 'HKEY_LOCAL_MACHINE' })) { $scope = '/CurrentUser' }

$packageArgs = @{
  packageName    = 'orange3'
  fileType       = 'exe'
  url64bit       = 'https://download.biolab.si/download/files/Orange3-3.41.0-x86_64.exe'
  checksum64     = '9c2f65a00875332e0e99cd1c1c0c73c12d3d93daa3afc7661c66be62eb3c7ee1'
  checksumType64 = 'sha256'
  silentArgs     = "$scope /S"
  validExitCodes = @(0)
  softwareName   = 'Orange *'
}

Install-ChocolateyPackage @packageArgs
