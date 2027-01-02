$ErrorActionPreference = 'Stop'
# The test machine has no graphics card, so use Mesa's software OpenGL
$mesa = "$env:TEMP\mesa"
curl.exe -sSL -o "$env:TEMP\mesa.7z" https://github.com/pal1000/mesa-dist-win/releases/download/26.3.3/mesa3d-26.3.3-release-msvc.7z
7z x "$env:TEMP\mesa.7z" "-o$mesa" -y | Out-Null
$exe = Get-ChildItem "$env:ChocolateyInstall\lib\lorien\tools" -Filter Lorien.exe -Recurse | Select-Object -First 1
Copy-Item "$mesa\x64\*.dll" $exe.DirectoryName
Start-Process $exe.FullName -WorkingDirectory $exe.DirectoryName
