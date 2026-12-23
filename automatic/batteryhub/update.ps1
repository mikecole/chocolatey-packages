$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$latestRelease = 'https://api.github.com/repos/BigTiger12688/BatteryHub/releases/latest'
$assetPattern = '^BatteryHub-(\d+(\.\d+)+)-windows-x64\.zip$'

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
    $asset = @($release.assets) | Where-Object { $_.name -match $assetPattern } | Select-Object -First 1
    if (-not $asset) { throw "No BatteryHub-<version>-windows-x64.zip asset in BatteryHub release $($release.tag_name)" }

    @{ URL64 = $asset.browser_download_url; Version = $asset.name -replace $assetPattern, '$1' }
}

update -NoCheckUrl -ChecksumFor 64
