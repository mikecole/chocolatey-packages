$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
        'datacleaner.nuspec' = @{
            '(<releaseNotes>)[^<]*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`${2}"
        }
    }
}

function global:au_GetLatest {
    $release = Invoke-RestMethod 'https://api.github.com/repos/datacleaner/DataCleaner/releases/latest'
    $zip = $release.assets | Where-Object { $_.name -match '^DataCleaner-[\d.]+\.zip$' } | Select-Object -First 1
    if (-not $zip) { throw "No zip in release $($release.tag_name)" }

    @{
        URL32        = $zip.browser_download_url
        Version      = $release.tag_name -replace '^DataCleaner-'
        ReleaseNotes = $release.html_url
    }
}

update -ChecksumFor 32
