$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

# The MSI's file name has no version in it, so take the version from the release tag.
$latestRelease = 'https://api.github.com/repos/zecruel/CadZinho/releases/latest'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    $release = Invoke-RestMethod $latestRelease
    if ($release.tag_name -notmatch '^v?(\d+(\.\d+)+)$') { throw "Unexpected CadZinho release tag '$($release.tag_name)'" }
    $version = $Matches[1]

    $asset = @($release.assets) | Where-Object { $_.name -eq 'cadzinho.msi' } | Select-Object -First 1
    if (-not $asset) { throw "No cadzinho.msi asset in CadZinho release $($release.tag_name)" }

    @{ URL32 = $asset.browser_download_url; Version = $version }
}

update -NoCheckUrl -ChecksumFor 32
