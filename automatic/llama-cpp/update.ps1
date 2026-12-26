$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"         = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')"       = "`$1'$($Latest.Checksum64)'"
            "(?i)(^\s*\`$urlArm64\s*=\s*)('.*')"      = "`$1'$($Latest.UrlArm64)'"
            "(?i)(^\s*\`$checksumArm64\s*=\s*)('.*')" = "`$1'$($Latest.ChecksumArm64)'"
        }
        'llama-cpp.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    $api = 'https://api.github.com/repos/ggml-org/llama.cpp/releases'
    # The numbered releases have no Windows files. Their nightly-tag.txt names the daily build that has them.
    $release = Invoke-RestMethod "$api/latest"
    if ($release.tag_name -notmatch '^v(\d+\.\d+\.\d+)$') { throw "Unexpected tag: $($release.tag_name)" }
    $version = $Matches[1]
    $file = $release.assets | Where-Object { $_.name -eq 'nightly-tag.txt' }
    if (-not $file) { throw "No nightly-tag.txt in $($release.tag_name)" }
    $build = (New-Object Net.WebClient).DownloadString($file.browser_download_url).Trim()
    if ($build -notmatch '^b\d+$') { throw "Unexpected build: $build" }

    $assets = (Invoke-RestMethod "$api/tags/$build").assets
    $files = foreach ($arch in 'x64', 'arm64') {
        $asset = $assets | Where-Object { $_.name -eq "llama-$build-bin-win-vulkan-$arch.zip" }
        if ($asset.digest -notmatch '^sha256:([0-9a-f]{64})$') { throw "No $arch download with a checksum in $build" }
        @{ Url = $asset.browser_download_url; Checksum = $Matches[1] }
    }

    @{
        URL64 = $files[0].Url; Checksum64 = $files[0].Checksum
        UrlArm64 = $files[1].Url; ChecksumArm64 = $files[1].Checksum
        Version = $version; ReleaseNotes = $release.html_url
    }
}

update -ChecksumFor none
