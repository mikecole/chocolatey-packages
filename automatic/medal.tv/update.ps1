$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$folder = 'https://cdn.medal.tv/production/electron'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    # The file that the app itself checks for updates
    $content = (Invoke-WebRequest "$folder/releases.win.json" -UseBasicParsing).Content
    if ($content -is [byte[]]) { $content = [Text.Encoding]::UTF8.GetString($content) }
    $version = ($content | ConvertFrom-Json).Assets |
        Where-Object { $_.PackageId -eq 'Medal' -and $_.Type -eq 'Full' -and $_.Version -match '^\d+(\.\d+)+$' } |
        ForEach-Object Version | Sort-Object { [version] $_ } | Select-Object -Last 1
    if (-not $version) { throw "No version in $folder/releases.win.json" }

    @{ URL64 = "$folder/Medal-production-$version-Setup.exe"; Version = $version }
}

update -ChecksumFor 64
