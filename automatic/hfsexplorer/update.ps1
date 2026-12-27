$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"        = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')"   = "`$1'$($Latest.Checksum32)'"
        }
        'hfsexplorer.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    $release = Invoke-RestMethod 'https://api.github.com/repos/unsound/hfsexplorer/releases/latest'
    if ($release.tag_name -notmatch '^hfsexplorer-(\d+\.\d+\.\d+)$') { throw "Unexpected tag: $($release.tag_name)" }
    $version = $Matches[1]
    $asset = $release.assets | Where-Object { $_.name -eq "hfsexplorer-$version-setup.exe" }
    if ($asset.digest -notmatch '^sha256:([0-9a-f]{64})$') { throw "No installer with a checksum in $($release.tag_name)" }

    @{ URL32 = $asset.browser_download_url; Checksum32 = $Matches[1]; Version = $version; ReleaseNotes = $release.html_url }
}

update -ChecksumFor none
