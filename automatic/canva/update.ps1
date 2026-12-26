$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
            "(-ge \[version\] )('[\d.]+')"   = "`$1'$($Latest.AppVersion)'"
        }
    }
}

function global:au_GetLatest {
    # The app itself uses this list for its updates
    $base = 'https://desktop-release.canva.com'
    $list = (New-Object Net.WebClient).DownloadString("$base/latest.yml")
    if ($list -notmatch '(?m)^version: (\d+\.\d+\.\d+)\s*$') { throw 'No version in latest.yml' }
    $version = $Matches[1]
    if ($list -notmatch 'url: (Canva Setup .+\.exe)\s+sha512: ([A-Za-z0-9+/=]{88})\s') { throw 'No installer with a checksum in latest.yml' }

    @{
        URL32 = "$base/" + [uri]::EscapeDataString($Matches[1])
        Checksum32 = [BitConverter]::ToString([Convert]::FromBase64String($Matches[2])).Replace('-', '').ToLower()
        Version = $version; AppVersion = $version
    }
}

update -ChecksumFor none
