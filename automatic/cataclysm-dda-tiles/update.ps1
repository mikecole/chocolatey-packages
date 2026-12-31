$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
        'cataclysm-dda-tiles.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    $release = Invoke-RestMethod 'https://api.github.com/repos/CleverRaven/Cataclysm-DDA/releases/latest'
    # Stable versions have letters: 0.I is 0.9, and 0.I-1 is 0.9.1
    if ($release.tag_name -cnotmatch '^0\.([A-Z])(?:-(\d+))?$') { throw "Unexpected tag: $($release.tag_name)" }
    $version = "0.$([int] [char] $Matches[1] - 64).$([int] $Matches[2])"
    $asset = @($release.assets | Where-Object { $_.name -like 'cdda-windows-with-graphics-and-sounds-x64-*.zip' })
    if ($asset.Count -ne 1 -or $asset[0].digest -notmatch '^sha256:([0-9a-f]{64})$') { throw "No Windows download with a checksum in $($release.tag_name)" }

    @{ URL64 = $asset[0].browser_download_url; Checksum64 = $Matches[1]; Version = $version; ReleaseNotes = $release.html_url }
}

update -ChecksumFor none
