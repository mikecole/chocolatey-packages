$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
            "(?i)(^\s*url\s*=\s*)('.*')"        = "`$1'$($Latest.SkillsURL)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')"   = "`$1'$($Latest.SkillsChecksum)'"
        }
        'agent-browser.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    $release = Invoke-RestMethod 'https://api.github.com/repos/vercel-labs/agent-browser/releases/latest'
    if ($release.tag_name -notmatch '^v(\d+\.\d+\.\d+)$') { throw "Unexpected tag: $($release.tag_name)" }
    $version = $Matches[1]
    $asset = $release.assets | Where-Object { $_.name -eq 'agent-browser-win32-x64.exe' }
    if ($asset.digest -notmatch '^sha256:([0-9a-f]{64})$') { throw "No Windows file with a checksum in $($release.tag_name)" }
    $latest = @{ URL64 = $asset.browser_download_url; Checksum64 = $Matches[1]; Version = $version; ReleaseNotes = $release.html_url }

    # npm has the checksum as base64
    $npm = Invoke-RestMethod "https://registry.npmjs.org/agent-browser/$version"
    if ($npm.dist.integrity -notmatch '^sha512-([A-Za-z0-9+/]{86}==)$') { throw "No checksum for version $version on npm" }
    $latest.SkillsURL = $npm.dist.tarball
    $latest.SkillsChecksum = -join ([Convert]::FromBase64String($Matches[1]) | ForEach-Object { $_.ToString('x2') })
    $latest
}

update -ChecksumFor none
