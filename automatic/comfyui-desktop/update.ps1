$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"         = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')"       = "`$1'$($Latest.Checksum64)'"
            "(?i)(^\s*\`$urlArm64\s*=\s*)('.*')"      = "`$1'$($Latest.UrlArm64)'"
            "(?i)(^\s*\`$checksumArm64\s*=\s*)('.*')" = "`$1'$($Latest.ChecksumArm64)'"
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

    $files = foreach ($arch in 'x64', 'arm64') {
        if ($list -notmatch "url: (.+-$arch\.exe)\s+sha512: ([A-Za-z0-9+/=]{88})\s") { throw "No $arch installer with a checksum in latest.yml" }
        @{
            Url      = "$base/" + [uri]::EscapeDataString($Matches[1])
            Checksum = [BitConverter]::ToString([Convert]::FromBase64String($Matches[2])).Replace('-', '').ToLower()
        }
    }

    @{
        URL64 = $files[0].Url; Checksum64 = $files[0].Checksum
        UrlArm64 = $files[1].Url; ChecksumArm64 = $files[1].Checksum
        Version = $version; AppVersion = $version
        ReleaseNotes = "https://github.com/Comfy-Org/Comfy-Desktop/releases/tag/v$version"
    }
}

update -ChecksumFor none
