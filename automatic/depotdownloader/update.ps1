$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
        'depotdownloader.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_BeforeUpdate { $Latest.Checksum64 = Get-RemoteChecksum $Latest.URL64 }

function global:au_GetLatest {
    $release = Invoke-RestMethod 'https://api.github.com/repos/SteamRE/DepotDownloader/releases/latest'
    if ($release.tag_name -notmatch '^DepotDownloader_(\d+\.\d+\.\d+)$') { throw "Unexpected tag: $($release.tag_name)" }
    $version = $Matches[1]
    $latest = @{ Version = $version; ReleaseNotes = $release.html_url }
    foreach ($file in @{ 64 = 'DepotDownloader-windows-x64.zip' }.GetEnumerator()) {
        $asset = $release.assets | Where-Object { $_.name -eq $file.Value }
        if (-not $asset) { throw "No $($file.Value) in $($release.tag_name)" }
        $latest["URL$($file.Key)"] = $asset.browser_download_url
    }
    $latest
}

update -ChecksumFor none
