$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(-ge \[version\] )('[\d.]+')" = "`$1'$($Latest.Version)'"
            "(?i)(^\s*url64bit\s*=\s*)('.*')" = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
        'parallels-client.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_BeforeUpdate { $Latest.Checksum64 = Get-RemoteChecksum $Latest.URL64 }

function global:au_GetLatest {
    # The lists that Parallels' download page is made from
    $root = 'https://download.parallels.com/website_links'
    $index = Invoke-RestMethod "$root/ras/index.json"
    $major = $index.PSObject.Properties.Name | Where-Object { $_ -match '^\d+$' } | Sort-Object { [int] $_ } -Descending | Select-Object -First 1
    if (-not $major) { throw 'No versions in the list' }

    $builds = Invoke-RestMethod "$root/$($index.$major.builds.en_US)"
    $item = $builds | ForEach-Object { $_.contents } | Where-Object { $_.files.'Parallels Client (Windows) 64-bit Setup' }
    $url = $item.files.'Parallels Client (Windows) 64-bit Setup'
    if ($url -notmatch '^https://download\.parallels\.com/ras/v\d+/[\d.]+/RASClient-x64-(\d+(\.\d+)+)\.msi$') { throw "Unexpected download: $url" }
    $version = $Matches[1]
    if ($item.changelog -notmatch '^https://kb\.parallels\.com/[\w/-]+$') { throw "Unexpected release notes: $($item.changelog)" }

    @{ URL64 = $url; Version = $version; ReleaseNotes = $item.changelog }
}

update -ChecksumFor none
