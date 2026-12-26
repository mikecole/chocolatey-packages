$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
        'pano-scrobbler.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    $release = Invoke-RestMethod 'https://api.github.com/repos/kawaiiDango/pano-scrobbler/releases/latest'
    # Tag 448 is version 4.48
    if ($release.tag_name -notmatch '^(\d)(\d\d)$') { throw "Unexpected tag: $($release.tag_name)" }
    $version = '{0}.{1}' -f $Matches[1], [int] $Matches[2]
    $asset = $release.assets | Where-Object { $_.name -eq 'pano-scrobbler-windows-x64.exe' }
    # GitHub gives the checksum, so there is no need to download the file
    if ($asset.digest -notmatch '^sha256:([0-9a-f]{64})$') { throw 'No installer with a checksum in the release' }

    @{ URL64 = $asset.browser_download_url; Checksum64 = $Matches[1]; Version = $version; ReleaseNotes = $release.html_url }
}

update -ChecksumFor none
