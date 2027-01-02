$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(-ge \[version\] )('[\d.]+')" = "`$1'$($Latest.Version)'"
            "(?i)(^\s*url64bit\s*=\s*)('.*')" = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
        'dangerzone.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    $release = Invoke-RestMethod 'https://api.github.com/repos/freedomofpress/dangerzone/releases/latest'
    $tag = $release.tag_name
    if ($tag -notmatch '^v(\d+\.\d+\.\d+)$') { throw "Unexpected tag: $tag" }
    $version = $Matches[1]
    $name = "Dangerzone-$version.msi"
    $asset = $release.assets | Where-Object { $_.name -eq $name }
    if ($asset.digest -notmatch '^sha256:([0-9a-f]{64})$') { throw "No $name with a checksum in $tag, only: $($release.assets.name -join ', ')" }
    @{
        Version      = $version
        URL64        = $asset.browser_download_url
        Checksum64   = $Matches[1]
        ReleaseNotes = $release.html_url
    }
}

update -ChecksumFor none
