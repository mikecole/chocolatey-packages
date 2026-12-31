$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
        'scarab.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    $release = Invoke-RestMethod 'https://api.github.com/repos/fifty-six/Scarab/releases/latest'
    if ($release.tag_name -notmatch '^v(\d+\.\d+\.\d+)(\.\d+)?$') { throw "Unexpected tag: $($release.tag_name)" }
    # The tags have a fourth number, which has always been 0 so far
    $version = $Matches[1]
    if ($Matches[2] -and $Matches[2] -ne '.0') { $version += $Matches[2] }
    $asset = $release.assets | Where-Object { $_.name -eq 'windows.zip' }
    if ($asset.digest -notmatch '^sha256:([0-9a-f]{64})$') { throw "No Windows download with a checksum in $($release.tag_name)" }

    @{ URL64 = $asset.browser_download_url; Checksum64 = $Matches[1]; Version = $version; ReleaseNotes = $release.html_url }
}

update -ChecksumFor none
