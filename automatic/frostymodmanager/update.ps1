$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

# releases/latest skips drafts and pre-releases. The zip's name has no version, so take it from the tag (v1.0.6.3).
$latestRelease = 'https://api.github.com/repos/CadeEvs/FrostyToolsuite/releases/latest'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    $release = Invoke-RestMethod $latestRelease
    if ($release.tag_name -notmatch '^v(\d+(\.\d+)+)$') { throw "Unexpected Frosty release tag '$($release.tag_name)'" }
    $version = $Matches[1]
    $asset = @($release.assets) | Where-Object { $_.name -eq 'FrostyModManager.zip' } | Select-Object -First 1
    if (-not $asset) { throw "No FrostyModManager.zip asset in Frosty release $($release.tag_name)" }

    @{ URL64 = $asset.browser_download_url; Version = $version }
}

update -NoCheckUrl -ChecksumFor 64
