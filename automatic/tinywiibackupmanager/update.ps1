$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"        = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')"   = "`$1'$($Latest.Checksum32)'"
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
        'tinywiibackupmanager.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    $release = Invoke-RestMethod 'https://api.github.com/repos/mq1/TinyWiiBackupManager/releases/latest'
    if ($release.tag_name -notmatch '^v(\d+\.\d+\.\d+)$') { throw "Unexpected tag: $($release.tag_name)" }
    $version = $Matches[1]
    $asset32 = @($release.assets | Where-Object { $_.name -eq "TinyWiiBackupManager-v$version-windows-x86.exe" })
    if ($asset32.Count -ne 1 -or $asset32[0].digest -notmatch '^sha256:([0-9a-f]{64})$') { throw "No 32-bit Windows download with a checksum in $($release.tag_name)" }
    $checksum32 = $Matches[1]
    $asset64 = @($release.assets | Where-Object { $_.name -eq "TinyWiiBackupManager-v$version-windows-x64.exe" })
    if ($asset64.Count -ne 1 -or $asset64[0].digest -notmatch '^sha256:([0-9a-f]{64})$') { throw "No 64-bit Windows download with a checksum in $($release.tag_name)" }
    $checksum64 = $Matches[1]

    @{ URL32 = $asset32[0].browser_download_url; Checksum32 = $checksum32; URL64 = $asset64[0].browser_download_url; Checksum64 = $checksum64; Version = $version; ReleaseNotes = $release.html_url }
}

update -ChecksumFor none
