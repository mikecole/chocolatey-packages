$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*/backrest/.*')" = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*url64bit\s*=\s*)('.*/restic/.*')"   = "`$1'$($Latest.ResticURL)'"
        }
        'backrest.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

# The install script has two downloads, so tell their checksums apart by the address above them
function global:au_BeforeUpdate {
    $file = "$PSScriptRoot\tools\ChocolateyInstall.ps1"
    $text = [IO.File]::ReadAllText($file)
    foreach ($download in @{ backrest = $Latest.Checksum64; restic = $Latest.ResticChecksum }.GetEnumerator()) {
        $pattern = "(url64bit\s*=\s*'[^']*/$($download.Key)/releases/[^']*'\s*checksum64\s*=\s*')[0-9a-f]{64}"
        if ([regex]::Matches($text, $pattern).Count -ne 1) { throw "No checksum for $($download.Key) in the install script" }
        $text = [regex]::Replace($text, $pattern, "`${1}$($download.Value)")
    }
    [IO.File]::WriteAllText($file, $text)
}

function global:au_GetLatest {
    $release = Invoke-RestMethod 'https://api.github.com/repos/garethgeorge/backrest/releases/latest'
    if ($release.tag_name -notmatch '^v(\d+\.\d+\.\d+)$') { throw "Unexpected tag: $($release.tag_name)" }
    $version = $Matches[1]
    $latest = @{ Version = $version; ReleaseNotes = $release.html_url }
    foreach ($file in @{ 64 = 'backrest_Windows_x86_64.zip' }.GetEnumerator()) {
        $asset = $release.assets | Where-Object { $_.name -eq $file.Value }
        if ($asset.digest -notmatch '^sha256:([0-9a-f]{64})$') { throw "No $($file.Value) with a checksum in $($release.tag_name)" }
        $latest["URL$($file.Key)"] = $asset.browser_download_url
        $latest["Checksum$($file.Key)"] = $Matches[1]
    }

    # Backrest only works with one version of restic, which its source code names
    $source = Invoke-RestMethod "https://raw.githubusercontent.com/garethgeorge/backrest/$($release.tag_name)/internal/resticinstaller/resticinstaller.go"
    if ($source -notmatch 'RequiredResticVersion\s*=\s*"(\d+\.\d+\.\d+)"') { throw 'No restic version found' }
    $restic = $Matches[1]
    $latest.ResticURL = "https://github.com/restic/restic/releases/download/v$restic/restic_${restic}_windows_amd64.zip"
    $sums = Invoke-RestMethod "https://api.github.com/repos/restic/restic/releases/tags/v$restic"
    $asset = $sums.assets | Where-Object { $_.browser_download_url -eq $latest.ResticURL }
    if ($asset.digest -notmatch '^sha256:([0-9a-f]{64})$') { throw "No Windows file with a checksum in restic $restic" }
    $latest.ResticChecksum = $Matches[1]
    $latest
}

update -ChecksumFor none
