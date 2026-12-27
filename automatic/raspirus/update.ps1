$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
        'raspirus.nuspec' = @{
            '(<releaseNotes>)[^<]*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`${2}"
        }
    }
}

function global:au_GetLatest {
    $release = Invoke-RestMethod 'https://api.github.com/repos/Raspirus/raspirus/releases/latest'
    $msi = $release.assets | Where-Object { $_.name -match '_x64.*\.msi$' } | Select-Object -First 1
    if (-not $msi) { throw "No 64-bit MSI in release $($release.tag_name)" }

    @{
        URL64        = $msi.browser_download_url
        Version      = $release.tag_name -replace '^v'
        ReleaseNotes = $release.html_url
    }
}

update -ChecksumFor 64
