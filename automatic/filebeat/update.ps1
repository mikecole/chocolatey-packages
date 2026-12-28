$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"    = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')"  = "`$1'$($Latest.Checksum64)'"
        }
        'filebeat.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    # Elastic also releases updates for older major versions, so the newest release isn't always the highest version
    $release = Invoke-RestMethod 'https://api.github.com/repos/elastic/beats/releases?per_page=100' | ForEach-Object { $_ } |
        Where-Object { -not $_.prerelease -and -not $_.draft -and $_.tag_name -match '^v\d+\.\d+\.\d+$' } |
        Sort-Object { [version] $_.tag_name.Substring(1) } -Descending | Select-Object -First 1
    $version = $release.tag_name.Substring(1)
    if (([version] $version).Major -ne 9) { throw "Filebeat $version is a new major version. Check its upgrade rules before you package it." }

    $url = "https://artifacts.elastic.co/downloads/beats/filebeat/filebeat-$version-windows-x86_64.zip"
    $checksum = (Invoke-WebRequest "$url.sha512" -UseBasicParsing).Content
    if ($checksum -is [byte[]]) { $checksum = [Text.Encoding]::ASCII.GetString($checksum) }
    if ($checksum -notmatch '^([0-9a-f]{128})\s') { throw "No checksum for $url" }

    @{ URL64 = $url; Checksum64 = $Matches[1]; Version = $version; ReleaseNotes = $release.html_url }
}

update -ChecksumFor none
