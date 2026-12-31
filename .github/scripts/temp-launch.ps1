$ErrorActionPreference = 'Stop'
# The test machine has no graphics card, so use Mesa's software OpenGL and Vulkan
$mesa = "$env:TEMP\mesa"
curl.exe -sSL -o "$env:TEMP\mesa.7z" https://github.com/pal1000/mesa-dist-win/releases/download/26.3.3/mesa3d-26.3.3-release-msvc.7z
7z x "$env:TEMP\mesa.7z" "-o$mesa" -y | Out-Null
$app = "$env:ChocolateyInstall\lib\shatteredpixeldungeon\tools"
Copy-Item "$mesa\x64\*.dll" $app
Start-Process "$app\Shattered Pixel Dungeon.exe" -WorkingDirectory $app
