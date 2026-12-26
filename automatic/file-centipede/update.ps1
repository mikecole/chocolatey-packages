$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$repo = 'filecxx/FileCentipede'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    # The publisher keeps the downloads in a folder of the repository
    $files = Invoke-RestMethod "https://api.github.com/repos/$repo/contents/release"
    $latest = $files | Where-Object { $_.name -match '^filecxx_(\d+\.\d+)_win_x64\.zip$' } |
        Sort-Object { [double]::Parse(($_.name -replace '^filecxx_(\d+\.\d+)_.*$', '$1'), [Globalization.CultureInfo]::InvariantCulture) } | Select-Object -Last 1
    if (-not $latest) { throw 'No Windows download in the release folder' }

    @{ URL64 = $latest.download_url; Version = $latest.name -replace '^filecxx_(\d+\.\d+)_.*$', '$1' }
}

update -ChecksumFor 64
