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
        'rclonebrowser.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_BeforeUpdate {
    $Latest.Checksum32 = Get-RemoteChecksum $Latest.URL32
    $Latest.Checksum64 = Get-RemoteChecksum $Latest.URL64
}

function global:au_GetLatest {
    $release = Invoke-RestMethod 'https://api.github.com/repos/kapitainsky/RcloneBrowser/releases/latest'
    if ($release.tag_name -notmatch '^v?(\d+\.\d+\.\d+)$') { throw "Unexpected tag: $($release.tag_name)" }
    $latest = @{ Version = $Matches[1]; ReleaseNotes = $release.html_url }
    foreach ($bits in 32, 64) {
        $asset = @($release.assets | Where-Object { $_.name -match "^rclone-browser-.+-windows-$bits-bit\.exe$" })
        if ($asset.Count -ne 1) { throw "Expected one $bits-bit installer in $($release.tag_name), found $($asset.Count)" }
        $latest["URL$bits"] = $asset[0].browser_download_url
    }
    $latest
}

update -ChecksumFor none
