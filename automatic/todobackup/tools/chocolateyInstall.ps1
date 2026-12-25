$ErrorActionPreference = 'Stop'

# The installer stops without a message on Windows Server
if ((Get-CimInstance Win32_OperatingSystem).ProductType -ne 1) { throw 'EaseUS Todo Backup Free does not support Windows Server.' }

$packageArgs = @{
  packageName    = 'todobackup'
  fileType       = 'exe'
  url            = 'https://d1.easeus.com/tb/free/TodoBackup18.1.0_free.exe'
  checksum       = 'b412ccea03a2abcf2b84472301f69cccde353441f47ae4085113b1154258140f'
  checksumType   = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0, 3010)
  softwareName   = 'EaseUS Todo Backup*'
}

Install-ChocolateyPackage @packageArgs
