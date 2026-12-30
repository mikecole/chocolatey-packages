$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
            "(-ge \[version\] )('[\d.]+')"      = "`$1'$($Latest.AppVersion)'"
        }
    }
}

function global:au_GetLatest {
    # The app's own updater reads this file
    $feed = 'https://kimi-img.moonshot.cn/app/upgrade'
    $response = Invoke-WebRequest "$feed/latest.yml" -UseBasicParsing
    $yaml = if ($response.Content -is [byte[]]) { [Text.Encoding]::UTF8.GetString($response.Content) } else { $response.Content }
    if ($yaml -notmatch '(?m)^version: (\d+\.\d+\.\d+)\s*$') { throw 'No version in latest.yml' }
    $version = $Matches[1]
    if ($yaml -notmatch "(?m)^\s*- url: Kimi-Setup-$([regex]::Escape($version))\.exe\s+sha512: (\S+)") { throw "No installer for $version in latest.yml" }
    $checksum = -join ([Convert]::FromBase64String($Matches[1]) | ForEach-Object { $_.ToString('x2') })

    @{ URL64 = "$feed/Kimi-Setup-$version.exe"; Checksum64 = $checksum; Version = $version; AppVersion = $version }
}

update -ChecksumFor none
