$ErrorActionPreference = 'Stop'
# The test machine has no graphics card, so register Mesa's software Vulkan driver
$mesa = "$env:TEMP\mesa"
curl.exe -sSL -o "$env:TEMP\mesa.7z" https://github.com/pal1000/mesa-dist-win/releases/download/26.3.3/mesa3d-26.3.3-release-msvc.7z
7z x "$env:TEMP\mesa.7z" "-o$mesa" -y | Out-Null
$key = 'HKLM:\SOFTWARE\Khronos\Vulkan\Drivers'
New-Item $key -Force | Out-Null
New-ItemProperty $key -Name (Get-Item "$mesa\x64\lvp_icd.x86_64.json").FullName -Value 0 -PropertyType DWord -Force | Out-Null
Start-Process cmd.exe '/k title vulkaninfo & vulkaninfo --summary'
