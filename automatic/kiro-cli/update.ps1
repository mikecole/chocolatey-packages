$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
            "(-gt \[version\] )('[\d.]+')"      = "`$1'$($Latest.Version).0'"
        }
        'kiro-cli.nuspec' = @{
            '(<releaseNotes>).*(</releaseNotes>)' = "`${1}$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    $stable = 'https://prod.download.cli.kiro.dev/stable'
    $manifest = Invoke-RestMethod "$stable/latest/manifest.json"
    if ($manifest.version -notmatch '^\d+\.\d+\.\d+$') { throw "Unexpected version: $($manifest.version)" }
    $version = $manifest.version
    # "system" is the installer for all users
    $file = @($manifest.packages | Where-Object { $_.os -eq 'windows' -and $_.architecture -eq 'x86_64' -and $_.fileType -eq 'msi' -and $_.variant -eq 'system' })
    if ($file.Count -ne 1 -or $file[0].download -notlike "$version/*.msi" -or $file[0].sha256 -notmatch '^[0-9a-f]{64}$') { throw "No Windows installer for all users in $version" }

    # 3.14.0 is on the page 3-14, and 3.14.1 on 3-14-1
    $page = $version -replace '\.0$' -replace '\.', '-'
    @{ URL64 = "$stable/$($file[0].download)"; Checksum64 = $file[0].sha256; Version = $version; ReleaseNotes = "https://kiro.dev/changelog/cli/$page/" }
}

update -ChecksumFor none
