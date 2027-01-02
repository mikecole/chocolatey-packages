$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(-ge \[version\] )('[\d.]+')" = "`$1'$($Latest.Version)'"
            "(?i)(^\s*url64bit\s*=\s*)('.*')" = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
        'raindrop-io.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

# GitHub has no checksum for files as old as this one
function global:au_BeforeUpdate {
    if (-not $Latest.Checksum64) { $Latest.Checksum64 = Get-RemoteChecksum $Latest.URL64 }
}

function global:au_GetLatest {
    $release = Invoke-RestMethod 'https://api.github.com/repos/raindropio/desktop/releases/latest'
    $tag = $release.tag_name
    if ($tag -notmatch '^v(\d+\.\d+\.\d+)$') { throw "Unexpected tag: $tag" }
    $version = $Matches[1]
    $name = "Raindrop.io-Setup-$version.exe"
    $asset = $release.assets | Where-Object { $_.name -eq $name }
    if (-not $asset) { throw "No $name in $tag, only: $($release.assets.name -join ', ')" }
    $checksum = if ($asset.digest -match '^sha256:([0-9a-f]{64})$') { $Matches[1] }
    @{
        Version      = $version
        URL64        = $asset.browser_download_url
        Checksum64   = $checksum
        ReleaseNotes = $release.html_url
    }
}

update -ChecksumFor none
