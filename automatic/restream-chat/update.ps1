$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$downloads = 'https://s3.eu-central-1.amazonaws.com/restream-chat-client'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(\`$version = \[version\] )'.*'"   = "`$1'$($Latest.AppVersion)'"
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    # The list that the app itself checks for updates
    $list = (New-Object Net.WebClient).DownloadString("$downloads/latest.yml")
    if ($list -notmatch '(?m)^version: (\d+\.\d+\.\d+)\s*$') { throw 'No version in latest.yml' }
    $version = $Matches[1]
    if ($list -notmatch '(?m)^path: (.+?\.exe)\s*$') { throw 'No installer in latest.yml' }

    @{ URL64 = "$downloads/$([uri]::EscapeDataString($Matches[1]))"; Version = $version; AppVersion = $version }
}

update -ChecksumFor 64
