$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"        = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')"   = "`$1'$($Latest.Checksum32)'"
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
            "(-ge \[version\] )('[\d.]+')"      = "`$1'$($Latest.AppVersion)'"
        }
        'easytier-gui.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    $release = Invoke-RestMethod 'https://api.github.com/repos/EasyTier/EasyTier/releases/latest'
    if ($release.tag_name -notmatch '^v(\d+\.\d+\.\d+)$') { throw "Unexpected tag: $($release.tag_name)" }
    $version = $Matches[1]
    $latest = @{ Version = $version; ReleaseNotes = $release.html_url }
    foreach ($file in @{ 64 = "easytier-gui_${version}_x64-setup.exe"; 32 = "easytier-gui_${version}_x86-setup.exe" }.GetEnumerator()) {
        $asset = $release.assets | Where-Object { $_.name -eq $file.Value }
        if ($asset.digest -notmatch '^sha256:([0-9a-f]{64})$') { throw "No $($file.Value) with a checksum in $($release.tag_name)" }
        $latest["URL$($file.Key)"] = $asset.browser_download_url
        $latest["Checksum$($file.Key)"] = $Matches[1]
    }
    $latest
}

update -ChecksumFor none
