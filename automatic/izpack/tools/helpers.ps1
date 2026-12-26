function Get-Java {
  # The PATH of this session can be older than the Java from the dependency
  $keys = 'HKLM:\SOFTWARE\Eclipse Adoptium\JRE\*\hotspot\MSI', 'HKLM:\SOFTWARE\Eclipse Adoptium\JDK\*\hotspot\MSI'
  $java = Get-ItemProperty $keys -ErrorAction SilentlyContinue |
    Where-Object { $_.Path } | ForEach-Object { Join-Path $_.Path 'bin\java.exe' } |
    Where-Object { Test-Path $_ } | Select-Object -First 1
  if (-not $java) { $java = (Get-Command 'java.exe' -ErrorAction SilentlyContinue | Select-Object -First 1).Source }
  if (-not $java) { throw 'IzPack needs Java, and no java.exe was found' }
  $java
}

function Get-IzPackKey {
  # A silent install of 5.1.0 named its key $UNINSTALL_NAME, so go by the uninstall command
  Get-ChildItem 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall' |
    Where-Object { $_.GetValue('UninstallString') -match '-jar "[^"]*\\IzPack\\uninstaller\\uninstaller\.jar"' }
}

function Uninstall-IzPack {
  $folder = Join-Path $env:ProgramFiles 'IzPack'
  $uninstaller = Join-Path $folder 'Uninstaller\uninstaller.jar'

  if (Test-Path $uninstaller) {
    # -c is without windows, -f also removes files that the installer didn't create
    Start-ChocolateyProcessAsAdmin -ExeToRun (Get-Java) -Statements "-jar `"$uninstaller`" -c -f" | Out-Null

    # The uninstaller goes on in a second process
    for ($i = 0; $i -lt 60 -and (Test-Path $folder); $i++) { Start-Sleep -Seconds 1 }
    if (Test-Path $folder) { throw "The uninstaller of IzPack did not remove $folder. Close the programs that use it and try again." }
  }

  # The uninstaller can leave its registry keys and Start menu folder behind
  Get-IzPackKey | ForEach-Object { Remove-Item -LiteralPath $_.PSPath -Recurse -Force }
  Remove-Item 'HKLM:\SOFTWARE\IzForge\IzPack' -Recurse -Force -ErrorAction SilentlyContinue
  $menu = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'IzPack'
  if (Test-Path $menu) { Remove-Item $menu -Recurse -Force }
}
