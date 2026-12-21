$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

# releases/latest skips drafts and pre-releases
$latestRelease = 'https://api.github.com/repos/Victor-IX/Blender-Launcher-V2/releases/latest'
$assetPattern = '^Blender_Launcher_v(\d+(\.\d+)+)_Windows_x64\.zip$'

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
    if (-not $asset) { throw "No Blender_Launcher_v<version>_Windows_x64.zip asset in the latest Blender Launcher release" }

    $version = $asset.name -replace $assetPattern, '$1'

    @{ URL64 = $asset.browser_download_url; Version = $version }
}

update -NoCheckUrl -ChecksumFor 64
