$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
            "(-ge \[version\] )('[\d.]+')"      = "`$1'$($Latest.AppVersion)'"
        }
        'openwhispr.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    # The repository has releases of other programs too
    $releases = Invoke-RestMethod 'https://api.github.com/repos/OpenWhispr/openwhispr/releases?per_page=50'
    $release = $releases | Where-Object { -not $_.draft -and -not $_.prerelease -and $_.tag_name -match '^v(\d+\.\d+\.\d+)$' } | Select-Object -First 1
    if (-not $release) { throw 'No release with a Windows download' }
    $null = $release.tag_name -match '^v(\d+\.\d+\.\d+)$'
    $version = $Matches[1]
    $asset = $release.assets | Where-Object { $_.name -eq "OpenWhispr-Setup-$version.exe" }
    if ($asset.digest -notmatch '^sha256:([0-9a-f]{64})$') { throw "No Windows download with a checksum in $($release.tag_name)" }

    @{ URL64 = $asset.browser_download_url; Checksum64 = $Matches[1]; Version = $version; AppVersion = $version; ReleaseNotes = $release.html_url }
}

update -ChecksumFor none
