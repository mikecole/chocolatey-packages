$ErrorActionPreference = 'Stop'

# The setup of version 20 has another product code, so version 25 would install next to it
$oldCode = '{45CFD130-100D-4868-BE0C-EA772261E950}'
if (Get-UninstallRegistryKey -SoftwareName 'XCP-ng Center*' | Where-Object { $_.PSChildName -eq $oldCode }) {
  Write-Host 'Uninstalling XCP-ng Center 20'
  Uninstall-ChocolateyPackage -PackageName 'xcp-ng-center' -FileType 'msi' -SilentArgs "$oldCode /qn /norestart" -File '' -ValidExitCodes @(0, 1605, 1614, 1641, 3010)
}

$packageArgs = @{
  packageName    = 'xcp-ng-center'
  fileType       = 'msi'
  url            = 'https://github.com/xcp-ng/xenadmin/releases/download/v25.04/XCP-ng.Center.msi'
  checksum       = '58b7ff485c821c13ff3ea0d3c75f207680b1dce51de00c08afe805d3e421325d'
  checksumType   = 'sha256'
  silentArgs     = '/qn /norestart'
  validExitCodes = @(0, 1641, 3010)
  softwareName   = 'XCP-ng Center*'
}

Install-ChocolateyPackage @packageArgs
