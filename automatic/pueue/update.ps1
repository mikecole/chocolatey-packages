$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)'.*/pueue-[^/]*'"         = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)'.*'(\s*# command)" = "`$1'$($Latest.Checksum64)'`$2"
            "(?i)(^\s*url64bit\s*=\s*)'.*/pueued-[^/]*'"        = "`$1'$($Latest.URLDaemon)'"
            "(?i)(^\s*checksum64\s*=\s*)'.*'(\s*# daemon)"  = "`$1'$($Latest.ChecksumDaemon)'`$2"
        }
        'pueue.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    $release = Invoke-RestMethod 'https://api.github.com/repos/Nukesor/pueue/releases/latest'
    if ($release.tag_name -notmatch '^v(\d+\.\d+\.\d+)$') { throw "Unexpected tag: $($release.tag_name)" }
    $version = $Matches[1]
    $latest = @{ Version = $version; ReleaseNotes = $release.html_url }
    foreach ($file in @{ 64 = 'pueue-x86_64-pc-windows-msvc.exe'; Daemon = 'pueued-x86_64-pc-windows-msvc.exe' }.GetEnumerator()) {
        $asset = $release.assets | Where-Object { $_.name -eq $file.Value }
        if ($asset.digest -notmatch '^sha256:([0-9a-f]{64})$') { throw "No $($file.Value) with a checksum in $($release.tag_name)" }
        $latest["URL$($file.Key)"] = $asset.browser_download_url
        $latest["Checksum$($file.Key)"] = $Matches[1]
    }
    $latest
}

update -ChecksumFor none
