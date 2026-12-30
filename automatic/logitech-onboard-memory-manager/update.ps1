$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

# Logitech's support page loads its downloads with a script, so look up the newest version in winget's public manifests
$manifests = 'https://api.github.com/repos/microsoft/winget-pkgs/contents/manifests/l/Logitech/OnboardMemoryManager'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    $version = Invoke-RestMethod $manifests | ForEach-Object { $_ } | Where-Object { $_.type -eq 'dir' -and $_.name -match '^\d+(\.\d+)+$' } |
        ForEach-Object { [version] $_.name } | Sort-Object -Descending | Select-Object -First 1
    if (-not $version) { throw "No version in $manifests" }

    @{ URL64 = "https://download01.logi.com/web/ftp/pub/techsupport/gaming/OnboardMemoryManager_$version.exe"; Version = "$version" }
}

function global:au_BeforeUpdate {
    # -ChecksumFor 64 would leave the download in the tools folder, and so in the package
    $Latest.Checksum64 = Get-RemoteChecksum $Latest.URL64
}

update -ChecksumFor none
