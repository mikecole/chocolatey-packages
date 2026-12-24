$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$downloads = 'https://www.visorcraft.com/api/downloads/mongrel'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    # The list has every version, and the download links only have an id in them
    $newest = (Invoke-RestMethod $downloads).files |
        Where-Object { $_.platform -eq 'windows' -and $_.arch -eq 'x64' -and $_.channel -eq 'stable' -and $_.file_name -like '*.msi' } |
        Sort-Object { [version] $_.version } -Descending | Select-Object -First 1
    if (-not $newest) { throw "No 64-bit Windows installer in $downloads" }

    @{ URL64 = "https://www.visorcraft.com$($newest.artifact_url_path)"; Version = $newest.version }
}

update -ChecksumFor 64
