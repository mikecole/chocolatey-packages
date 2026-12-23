$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

# Release 2026.07.0 has signed_Rocq-Platform-release-2026.07.0-version.9.1-Windows-x86_64.exe, and an unsigned copy
$latestRelease = 'https://api.github.com/repos/rocq-prover/platform/releases/latest'
$assetPattern = '^signed_Rocq-Platform-release-(\d{4}\.\d{2}\.\d+)-version.+-Windows-x86_64\.exe$'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
            "'Rocq-Platform-\d[\d.]*'"          = "'Rocq-Platform-$($Latest.Release)'"
        }
        'rocq-platform.nuspec' = @{
            '(C:\\Rocq-Platform-)\d[\d.]*\d' = "`${1}$($Latest.Release)"
        }
    }
}

function global:au_GetLatest {
    $release = Invoke-RestMethod $latestRelease
    $asset = @($release.assets) | Where-Object { $_.name -match $assetPattern } | Select-Object -First 1
    if (-not $asset) { throw "No signed Windows installer in Rocq Platform release $($release.tag_name)" }

    # Chocolatey drops leading zeros: release 2026.07.0 is package version 2026.7.0
    $number = $asset.name -replace $assetPattern, '$1'
    @{ URL64 = $asset.browser_download_url; Version = ([version] $number).ToString(); Release = $number }
}

update -NoCheckUrl -ChecksumFor 64
