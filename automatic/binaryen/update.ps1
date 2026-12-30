$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
        'binaryen.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    $release = Invoke-RestMethod 'https://api.github.com/repos/WebAssembly/binaryen/releases/latest'
    if ($release.tag_name -notmatch '^version_(\d+)(?:\.([a-z]))?$') { throw "Unexpected tag: $($release.tag_name)" }
    # Versions are a number, sometimes with a letter: 134 becomes 134.0.0, and 134.a becomes 134.0.1
    $fix = if ($Matches[2]) { [int] [char] $Matches[2] - [int] [char] 'a' + 1 } else { 0 }
    $version = "$($Matches[1]).0.$fix"
    $latest = @{ Version = $version; ReleaseNotes = $release.html_url }
    foreach ($file in @{ 64 = "binaryen-$($release.tag_name)-x86_64-windows.tar.gz" }.GetEnumerator()) {
        $asset = $release.assets | Where-Object { $_.name -eq $file.Value }
        if ($asset.digest -notmatch '^sha256:([0-9a-f]{64})$') { throw "No $($file.Value) with a checksum in $($release.tag_name)" }
        $latest["URL$($file.Key)"] = $asset.browser_download_url
        $latest["Checksum$($file.Key)"] = $Matches[1]
    }
    $latest
}

update -ChecksumFor none
