$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
        'win11debloat.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

# Tags are dates, such as 2026.12.28, or 2026.12.28-r2 for a later release on the same day
function global:au_GetLatest {
    $release = Invoke-RestMethod 'https://api.github.com/repos/Raphire/Win11Debloat/releases/latest'
    if ($release.tag_name -notmatch '^(\d{4}\.\d{2}\.\d{2})(?:-r(\d+))?$') { throw "Unexpected tag: $($release.tag_name)" }
    $version = if ($Matches[2]) { "$($Matches[1]).$($Matches[2])" } else { $Matches[1] }
    $asset = $release.assets | Where-Object { $_.name -eq 'Win11Debloat.zip' }
    if (-not $asset) { throw "No Win11Debloat.zip in $($release.tag_name)" }

    @{ URL32 = $asset.browser_download_url; Version = $version; ReleaseNotes = $release.html_url }
}

function global:au_BeforeUpdate {
    $Latest.Checksum32 = Get-RemoteChecksum $Latest.URL32
}

update -ChecksumFor none
