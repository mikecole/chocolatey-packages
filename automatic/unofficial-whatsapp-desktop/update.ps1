$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$latestRelease = 'https://api.github.com/repos/oOthkOo/whatsapp-desktop/releases/latest'
$assetPattern = '^WhatsApp-win32-x64\.zip$'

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
    if (-not $asset) { throw "No 64-bit Windows zip in release $($release.tag_name)" }

    @{ URL64 = $asset.browser_download_url; Version = $release.tag_name.TrimStart('v') }
}

update -NoCheckUrl -ChecksumFor 64
