$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$latestRelease = 'https://api.github.com/repos/ibmruntimes/semeru8-binaries/releases/latest'
$pattern64 = '^ibm-semeru-open-jdk_x64_windows_(8(\.\d+)+)\.msi$'
$pattern32 = '^ibm-semeru-open-jdk_x86-32_windows_(8(\.\d+)+)\.msi$'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"        = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')"   = "`$1'$($Latest.Checksum32)'"
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    $release = Invoke-RestMethod $latestRelease
    $asset64 = @($release.assets) | Where-Object { $_.name -match $pattern64 } | Select-Object -First 1
    $asset32 = @($release.assets) | Where-Object { $_.name -match $pattern32 } | Select-Object -First 1
    if (-not $asset64 -or -not $asset32) { throw "No 64-bit and 32-bit JDK .msi in Semeru 8 release $($release.tag_name)" }

    @{
        URL64   = $asset64.browser_download_url
        URL32   = $asset32.browser_download_url
        Version = $asset64.name -replace $pattern64, '$1'
    }
}

update -NoCheckUrl -ChecksumFor all
