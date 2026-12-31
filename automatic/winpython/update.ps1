$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

# Each release has builds for two Python series, and the newest one isn't always the one WinPython
# recommends. Change this (and the package notes) when the release notes recommend the next series.
$series = '3.14'

$releases = 'https://api.github.com/repos/winpython/winpython/releases?per_page=30'
# WinPython reissues a release as "_post1" with updated add-on packages. The Python version stays the
# same, so it counts as the same version here and isn't published again.
$assetPattern = "^WinPython64-($([regex]::Escape($series))(\.\d+)+)dot(_post\d+)?\.zip$"

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"    = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')"  = "`$1'$($Latest.Checksum64)'"
            "(?i)(^\s*[$]folder\s*=\s*)('.*')"   = "`$1'$($Latest.Folder)'"
        }
        'winpython.nuspec' = @{
            '(?i)(C:\\tools\\)WPy64-\d+' = "`${1}$($Latest.Folder)"
        }
    }
}

function global:au_GetLatest {
    # The project also releases its package manager (wppm) by itself, so take the newest release that has WinPython in it
    $release = Invoke-RestMethod $releases | ForEach-Object { $_ } |
        Where-Object { -not $_.draft -and -not $_.prerelease -and ($_.assets.name -match '^WinPython64-.+\.zip$') } | Select-Object -First 1
    if (-not $release) { throw "No release with WinPython in $releases" }
    $asset = @($release.assets) | Where-Object { $_.name -match $assetPattern } | Select-Object -First 1
    if (-not $asset) { throw "No WinPython64-$series.<x>dot.zip asset in WinPython release $($release.tag_name); has it moved to a newer Python series?" }

    # 3.14.11.0 is Python 3.14.11, WinPython build 0. Its folder in the zip is WPy64-314110.
    $build = $asset.name -replace $assetPattern, '$1'
    @{
        URL64   = $asset.browser_download_url
        Version = $build -replace '^(\d+\.\d+\.\d+)\.0$', '$1'
        Folder  = 'WPy64-' + $build.Replace('.', '')
    }
}

update -NoCheckUrl -ChecksumFor 64
