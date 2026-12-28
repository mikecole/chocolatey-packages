param([string] $Id, [string] $Version32 = '')
# Test only: checks the links of a package, runs its documented commands, reinstalls it while it runs, and tries the 32-bit version
$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$root = Resolve-Path "$PSScriptRoot\..\.."
$bad = [Collections.Generic.List[string]]::new()
function Run($label, $block) { Write-Host "--- $label"; $global:LASTEXITCODE = 0; & $block 2>&1 | ForEach-Object { "$_" } | Out-String -Width 170 | Write-Host; Write-Host "exit code $LASTEXITCODE" }
function Check($label, $block) { $ok = [bool](& $block); Write-Host "CHECK $(if ($ok) { 'OK  ' } else { 'FAIL' }) $label"; if (-not $ok) { $bad.Add($label) } }
function Background($exe, $arguments) { $a = @{ FilePath = $exe; PassThru = $true; WindowStyle = 'Hidden' }; if ($arguments) { $a.ArgumentList = $arguments }; Start-Process @a }
$spec = "$root\automatic\$Id\$Id.nuspec"
[xml] $xml = Get-Content $spec -Raw -Encoding UTF8
$m = $xml.package.metadata
foreach ($k in 'licenseUrl','projectUrl','iconUrl','releaseNotes','projectSourceUrl','docsUrl','bugTrackerUrl') {
  if ($m.$k) { $code = curl.exe -s -L -o NUL -m 40 -A 'Mozilla/5.0' -w '%{http_code}' $m.$k; Check "link $k $code $($m.$k)" { $code -eq '200' } }
}
$pack = "$env:TEMP\probe-pack"; New-Item $pack -ItemType Directory -Force | Out-Null
choco pack $spec --outputdirectory $pack --no-progress | Write-Host
$src = "$pack;https://community.chocolatey.org/api/v2/"
choco install $Id --version $m.version --source $src --yes --no-progress | Select-Object -Last 14 | Write-Host
Check 'install' { $LASTEXITCODE -in 0, 3010 }
Import-Module "$env:ChocolateyInstall\helpers\chocolateyProfile.psm1"; Update-SessionEnvironment
$work = "$env:TEMP\probe-work"; New-Item $work -ItemType Directory -Force | Out-Null; Set-Location $work
Get-ChildItem "$env:ChocolateyInstall\bin" -Filter *.exe | Where-Object LastWriteTime -gt (Get-Date).AddMinutes(-4) | Select-Object -ExpandProperty Name | Write-Host
. "$PSScriptRoot\$Id.ps1"
Set-Location $work
Write-Host '=== reinstall while running'
$lib = "$env:ChocolateyInstall\lib\$Id"
$running = @(Get-Process | Where-Object { $_.Path -like "$lib\*" -or $_.Path -like 'C:\tools\Kavita\*' })
Write-Host "running: $($running.ProcessName -join ', ')"
choco install $Id --version $m.version --source $src --yes --no-progress --force | Select-Object -Last 14 | Write-Host
Check 'reinstall while running' { $LASTEXITCODE -in 0, 3010 }
if ($script:After) { & $script:After }
$has32 = (Get-Content "$root\automatic\$Id\tools\chocolateyInstall.ps1" -Raw) -match '(?m)^\s*url\s*='
Write-Host '=== 32-bit'
choco install $Id --version $m.version --source $src --yes --no-progress --force --x86 | Select-Object -Last 8 | Write-Host
if ($has32) {
  Check '32-bit install' { $LASTEXITCODE -in 0, 3010 }
  $dir = if ($Id -eq 'kavita') { 'C:\tools\Kavita' } else { $lib }
  foreach ($exe in Get-ChildItem $dir -Recurse -Filter *.exe) {
    $b = [IO.File]::ReadAllBytes($exe.FullName); $pe = [BitConverter]::ToInt32($b, 60); $machine = [BitConverter]::ToUInt16($b, $pe + 4)
    Check "$($exe.Name) is 32-bit" { $machine -eq 0x14c }
    if ($Id -notin 'kavita') { foreach ($v in '--version', 'version') { $o = cmd /c "`"$($exe.FullName)`" $v 2>&1 <nul"; if ($LASTEXITCODE -eq 0) { break } }; Write-Host ($o | Select-Object -First 3 | Out-String); Check "$($exe.Name) 32-bit starts" { $LASTEXITCODE -eq 0 } }
  }
} else {
  Check '32-bit install is refused' { $LASTEXITCODE -notin 0, 3010 }
  choco install $Id --version $m.version --source $src --yes --no-progress --force | Select-Object -Last 3 | Write-Host
}
Set-Location $root
choco uninstall $Id --yes --no-progress | Select-Object -Last 8 | Write-Host
Check 'uninstall' { $LASTEXITCODE -in 0, 3010 }
Check 'package folder gone' { -not (Test-Path $lib) }
if ($script:Final) { & $script:Final }
if ($bad.Count) { $bad | ForEach-Object { Write-Host "::error::$_" }; exit 1 }
Write-Host 'PROBE PASSED'
exit 0
