$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$latestRelease = 'https://api.github.com/repos/lalbornoz/PuTTie/releases/latest'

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
    # There are also builds that keep their settings in files, and debug builds
    $asset = @($release.assets) | Where-Object { $_.name -match '^PuTTie-registry-Release-[0-9a-f]+\.zip$' } | Select-Object -First 1
    if (-not $asset) { throw "No registry release build in $($release.tag_name)" }

    # The builds are named after a commit, so the version is the release's date
    @{ URL64 = $asset.browser_download_url; Version = ([datetime] $release.published_at).ToUniversalTime().ToString('yyyy.M.d') }
}

update -NoCheckUrl -ChecksumFor 64
