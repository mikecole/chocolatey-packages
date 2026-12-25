$ErrorActionPreference = 'Stop'

$workDir = Join-Path $env:TEMP 'newtral3-wireless-righthanded'
$packageArgs = @{
  packageName  = 'newtral3-wireless-righthanded'
  fileFullPath = Join-Path $workDir 'setup.zip'
  url          = 'http://www.newtralmouse.com/Images3/NEWTRAL%20R_Mouse%20Wireless%201.0.0.2%20Setup.zip'
  checksum     = '4375c475529edecf08ffd6f142890f4d29dbde4ab783cd419b119b4add98be07'
  checksumType = 'sha256'
}
New-Item $workDir -ItemType Directory -Force | Out-Null
$archive = Get-ChocolateyWebFile @packageArgs

# The archive has a password, which Chocolatey's own unzip command can't enter. The download page gives it to everyone.
$sevenZip = Join-Path $env:ChocolateyInstall 'lib\7zip.portable\tools\7z.exe'
if (-not (Test-Path -LiteralPath $sevenZip)) { throw "7-Zip is not at $sevenZip" }
& $sevenZip x $archive "-o$workDir" '-p1234' -y | Out-Null
if ($LASTEXITCODE -ne 0) { throw "7-Zip could not unpack the setup (exit code $LASTEXITCODE)" }
[array] $setup = Get-ChildItem $workDir -Filter '*.exe'
if ($setup.Count -ne 1) { throw "Expected one setup file in the archive, but found $($setup.Count)" }

Install-ChocolateyInstallPackage -PackageName 'newtral3-wireless-righthanded' -FileType 'exe' -File $setup[0].FullName `
  -SilentArgs '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART' -ValidExitCodes @(0)

Remove-Item -LiteralPath $workDir -Recurse -Force -ErrorAction SilentlyContinue
