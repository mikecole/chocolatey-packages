$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"         = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')"       = "`$1'$($Latest.Checksum64)'"
            "(-ge \[version\] )('[\d.]+')"            = "`$1'$($Latest.AppVersion)'"
        }
        'comfyui-desktop.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    # The app itself uses this list for its updates
    $base = 'https://download.todesktop.com/241130tqe9q3y'
    $list = (New-Object Net.WebClient).DownloadString("$base/latest.yml")
    if ($list -notmatch '(?m)^version: (\d+\.\d+\.\d+)\s*$') { throw 'No version in latest.yml' }
    $version = $Matches[1]

    if ($list -notmatch 'url: (.+-x64\.exe)\s+sha512: ([A-Za-z0-9+/=]{88})\s') { throw 'No x64 installer with a checksum in latest.yml' }

    @{
        URL64 = "$base/" + [uri]::EscapeDataString($Matches[1])
        Checksum64 = [BitConverter]::ToString([Convert]::FromBase64String($Matches[2])).Replace('-', '').ToLower()
        Version = $version; AppVersion = $version
        ReleaseNotes = "https://github.com/Comfy-Org/Comfy-Desktop/releases/tag/v$version"
    }
}

update -ChecksumFor none
