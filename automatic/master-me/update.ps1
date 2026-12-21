$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

# releases/latest skips drafts and pre-releases
$latestRelease = 'https://api.github.com/repos/trummerschlunk/master_me/releases/latest'
$assetPattern = '^master_me-(\d+(\.\d+)+)-win64\.zip$'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    $asset = @((Invoke-RestMethod $latestRelease).assets) |
        Where-Object { $_.name -match $assetPattern } |
        Select-Object -First 1
    if (-not $asset) { throw "No master_me-<version>-win64.zip asset in the latest master_me release" }

    $version = $asset.name -replace $assetPattern, '$1'

    @{ URL64 = $asset.browser_download_url; Version = $version }
}

update -NoCheckUrl -ChecksumFor 64
