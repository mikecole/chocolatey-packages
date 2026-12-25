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

# TEMPORARY: opens OBS Studio with a DroidCam source, for the launch test
Get-UninstallRegistryKey -SoftwareName 'DroidCam*' | ForEach-Object { Write-Host "PROBE key: $($_.PSChildName) | $($_.DisplayName) | $($_.DisplayVersion) | $($_.UninstallString) | $($_.QuietUninstallString)" }
$bin = 'C:\Program Files\obs-studio\bin\64bit'
Write-Host "PROBE obs: $((Get-Item "$bin\obs64.exe").VersionInfo.ProductVersion)"
Get-ChildItem 'C:\Program Files\obs-studio' -Recurse -File -Filter '*droidcam*' | ForEach-Object { Write-Host "PROBE file: $($_.FullName) $($_.Length)" }
$cfg = "$env:APPDATA\obs-studio"
New-Item "$cfg\basic\scenes", "$cfg\basic\profiles\Untitled" -ItemType Directory -Force | Out-Null
$ini = "[General]`r`nFirstRun=true`r`n[Basic]`r`nProfile=Untitled`r`nProfileDir=Untitled`r`nSceneCollection=Untitled`r`nSceneCollectionFile=Untitled`r`n"
[IO.File]::WriteAllText("$cfg\global.ini", $ini); [IO.File]::WriteAllText("$cfg\user.ini", $ini)
[IO.File]::WriteAllText("$cfg\basic\profiles\Untitled\basic.ini", "[General]`r`nName=Untitled`r`n")
[IO.File]::WriteAllText("$cfg\basic\scenes\Untitled.json", '{"name":"Untitled","current_scene":"Scene","current_program_scene":"Scene","scene_order":[{"name":"Scene"}],"sources":[{"id":"droidcam_obs","name":"DroidCam OBS","settings":{"wifi_ip":"192.168.0.10"}},{"id":"scene","name":"Scene","settings":{"id_counter":1,"items":[{"name":"DroidCam OBS","id":1,"visible":true}]}}]}')
Set-Content C:\run-obs.cmd "@echo off`r`ncd /d `"$bin`"`r`nobs64.exe --disable-updater --disable-missing-files-check"
$p = Start-Process "$bin\obs64.exe" -ArgumentList '--disable-updater','--disable-missing-files-check' -WorkingDirectory $bin -PassThru
Start-Sleep 25
$log = Get-ChildItem "$cfg\logs" -ErrorAction SilentlyContinue | Sort-Object LastWriteTime | Select-Object -Last 1
Write-Host "PROBE running: $(-not $p.HasExited) log: $($log.FullName)"
if ($log) { Get-Content $log.FullName | Where-Object { $_ -match 'droidcam|not loaded|Failed|OBS \d|source:|adapter' } | Select-Object -First 30 | ForEach-Object { Write-Host "PROBE log: $_" } }
if (-not $p.HasExited) { $p | Stop-Process -Force; Start-Sleep 3 }
Get-Process adb -ErrorAction SilentlyContinue | ForEach-Object { Write-Host "PROBE adb running: $($_.Path)" }
