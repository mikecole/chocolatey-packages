$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'ffdec'
  fileType       = 'msi'
  url            = 'https://github.com/jindrapetrik/jpexs-decompiler/releases/download/version26.6.0/ffdec_26.6.0.msi'
  checksum       = 'b5089f45c0ccc4676d85bab1dfda938803f8a4a9dc0c7618e78a5bca1deb2e5c'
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
