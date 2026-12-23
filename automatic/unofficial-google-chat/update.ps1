$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$latestRelease = 'https://api.github.com/repos/squalou/google-chat-linux/releases/latest'
$assetPattern = '^google-chat-linux_Setup_(\d+(\.\d+)+)(-(\d+))?\.exe$'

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
    if (-not $asset) { throw "No google-chat-linux_Setup_<version>.exe asset in release $($release.tag_name)" }

    # 5.39.29-2 becomes 5.39.29.2, because Chocolatey reads a part after a hyphen as a prerelease
    $version = ($asset.name -replace $assetPattern, '$1.$4').TrimEnd('.')
    @{ URL64 = $asset.browser_download_url; Version = $version }
}

update -NoCheckUrl -ChecksumFor 64
