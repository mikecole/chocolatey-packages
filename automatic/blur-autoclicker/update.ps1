$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
            "(-g[et] \[version\] )('[\d.]+')"   = "`$1'$($Latest.Version)'"
        }
        'blur-autoclicker.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    $release = Invoke-RestMethod 'https://api.github.com/repos/Blur009/Blur-AutoClicker/releases/latest'
    if ($release.tag_name -notmatch '^v(\d+\.\d+\.\d+)$') { throw "Unexpected tag: $($release.tag_name)" }
    $version = $Matches[1]
    $asset64 = @($release.assets | Where-Object { $_.name -eq "BlurAutoClicker_${version}_x64-setup.exe" })
    if ($asset64.Count -ne 1 -or $asset64[0].digest -notmatch '^sha256:([0-9a-f]{64})$') { throw "No 64-bit Windows download with a checksum in $($release.tag_name)" }
    $checksum64 = $Matches[1]

    @{ URL64 = $asset64[0].browser_download_url; Checksum64 = $checksum64; Version = $version; ReleaseNotes = $release.html_url }
}

update -ChecksumFor none
