$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
. "$toolsDir\helpers.ps1"

$workDir = Join-Path $env:TEMP "wikijs\$env:ChocolateyPackageVersion"
$tgz     = Join-Path $workDir 'wiki-js.tar.gz'
$newDir  = "$appDir.new"

$packageArgs = @{
  packageName  = 'wikijs'
  fileFullPath = $tgz
  url          = 'https://github.com/requarks/wiki/releases/download/3.14.0/wiki-js.tar.gz'
  checksum     = 'e53517491f533ab480e478b2a42d5820ff4704005e4d0eb76de28d20b21a12be'
  checksumType = 'sha256'
}

# Node.js can have been installed a moment ago, as a dependency
Update-SessionEnvironment
$npm = Get-Command npm.cmd -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty Source
if (-not $npm) { throw 'npm was not found. It comes with Node.js: check that Node.js is installed and in the PATH.' }

try {
  if (Test-Path $workDir) { Remove-Item $workDir -Recurse -Force }
  New-Item $workDir -ItemType Directory -Force | Out-Null

  # The new version is built next to the old one, which stays as it is if anything goes wrong.
  # The download is a .tar in a .gz, so unpack it twice.
  if (Test-Path $newDir) { Remove-Item $newDir -Recurse -Force }
  Get-ChocolateyWebFile @packageArgs | Out-Null
  Get-ChocolateyUnzip -FileFullPath $tgz -Destination $workDir | Out-Null
  Get-ChocolateyUnzip -FileFullPath (Get-Item "$workDir\*.tar").FullName -Destination $newDir | Out-Null
  if (-not (Test-Path "$newDir\backend\index.ts")) { throw 'backend\index.ts not found in the download' }

  # Installs exactly the versions in package-lock.json, and checks their checksums. None of the libraries
  # needs its install script: the only ones are optional parts that would have to be compiled.
  Write-Host 'Downloading the Node.js libraries of Wiki.js. This can take several minutes.'
  Push-Location "$newDir\backend"
  try {
    # npm writes warnings to the error stream, and with Stop the first one would end the script
    $ErrorActionPreference = 'Continue'
    $npmOutput = & $npm ci --omit=dev --ignore-scripts --no-progress --cache "$workDir\npm-cache" 2>&1 | ForEach-Object { "$_" }
    $exitCode = $LASTEXITCODE
  } finally {
    $ErrorActionPreference = 'Stop'
    Pop-Location
  }
  if ($exitCode -ne 0) {
    $npmOutput | Select-Object -Last 30 | Write-Host
    throw "npm could not install the libraries of Wiki.js (exit code $exitCode)"
  }

  Stop-WikiJs
  if (Test-Path $appDir) { Remove-Item $appDir -Recurse -Force }
  Move-Item $newDir $appDir
  $env:ChocolateyPackageInstallLocation = $appDir
} finally {
  Remove-Item $workDir, $newDir -Recurse -Force -ErrorAction SilentlyContinue
}

# The configuration holds the database password, so only administrators and whoever installs this can read it
if (-not (Test-Path $dataDir)) {
  New-Item $dataDir -ItemType Directory | Out-Null
  $acl = New-Object Security.AccessControl.DirectorySecurity
  $acl.SetAccessRuleProtection($true, $false)
  $user = [Security.Principal.WindowsIdentity]::GetCurrent().User
  foreach ($sid in @('S-1-5-18', 'S-1-5-32-544', $user.Value) | Select-Object -Unique) {
    $id = New-Object Security.Principal.SecurityIdentifier $sid
    $acl.AddAccessRule((New-Object Security.AccessControl.FileSystemAccessRule $id, 'FullControl', 'ContainerInherit, ObjectInherit', 'None', 'Allow'))
  }
  Set-Acl -LiteralPath $dataDir -AclObject $acl
}

# The sample, but reachable from this computer only, because a new wiki starts with a well-known password
$sample = [IO.File]::ReadAllText("$appDir\config.sample.yml")
$default = $sample -replace '(?m)^bindIP: 0\.0\.0\.0', 'bindIP: 127.0.0.1' -replace '(?m)^dataPath: \./data', "dataPath: '$dataDir\data'"
if ($default -notmatch '(?m)^bindIP: 127\.0\.0\.1' -or $default -notmatch "(?m)^dataPath: '") { throw 'config.sample.yml has changed, so no safe configuration could be made from it' }
[IO.File]::WriteAllText("$appDir\config.default.yml", $default)
if (Test-Path $config) {
  Write-Host "Kept your configuration: $config"
} else {
  Copy-Item "$appDir\config.default.yml" $config
}

Install-BinFile -Name 'wikijs' -Path (Join-Path $toolsDir 'wikijs.cmd')

Write-Host "Wiki.js needs a PostgreSQL database, which this package doesn't install."
Write-Host "Enter the database details in $config, then start Wiki.js with: wikijs"
