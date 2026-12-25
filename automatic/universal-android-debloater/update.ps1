$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

# releases/latest skips drafts and pre-releases. The asset name has no version, so take it from the tag.
$latestRelease = 'https://api.github.com/repos/Universal-Debloater-Alliance/universal-android-debloater-next-generation/releases/latest'

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    $release = Invoke-RestMethod $latestRelease
    if ($release.tag_name -notmatch '^v?(\d+(\.\d+)+)$') { throw "Unexpected UAD-ng release tag '$($release.tag_name)'" }
    $version = $Matches[1]

    $asset = @($release.assets) | Where-Object { $_.name -eq 'uad-ng-windows.exe' } | Select-Object -First 1
    if (-not $asset) { throw "No uad-ng-windows.exe asset in UAD-ng release $($release.tag_name)" }

    @{ URL64 = $asset.browser_download_url; Version = $version }
}

function global:au_BeforeUpdate {
    # -ChecksumFor 64 would leave the download in the tools folder, and so in the package
    $Latest.Checksum64 = Get-RemoteChecksum $Latest.URL64
}

update -NoCheckUrl -ChecksumFor none
