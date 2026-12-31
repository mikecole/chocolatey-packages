$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'ffdec'
  fileType       = 'msi'
  url            = 'https://github.com/jindrapetrik/jpexs-decompiler/releases/download/version26.7.0/ffdec_26.7.0.msi'
  checksum       = '9cd8936cb4cfa89cbe7eefa6cb075df10f4ad8e3fa529429a5bdaa1e58ae65b8'
  checksumType   = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\ffdec.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 1641, 3010)
  softwareName   = 'JPEXS Free Flash Decompiler*'
}

Install-ChocolateyPackage @packageArgs

# So that ffdec-cli works on the command line
$folder = (Get-ItemProperty 'HKCU:\Software\JPEXS\FFDec' -ErrorAction SilentlyContinue).installDir
if (-not $folder) { $folder = "${env:ProgramFiles(x86)}\FFDec" }
$cli = Join-Path $folder 'ffdec-cli.exe'
if (Test-Path -LiteralPath $cli) { Install-BinFile -Name 'ffdec-cli' -Path $cli } else { Write-Warning "Did not find $cli" }
