$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$packages = 'https://api.bitfocus.io/v1/product/companion/packages?limit=100'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    # The list also has the experimental builds, whose file names do not say "stable"
    $newest = (Invoke-RestMethod $packages).packages |
        Where-Object { $_.target -eq 'win-x64' -and $_.version -match '^v\d+(\.\d+)+$' -and $_.uri -match '/companion-win64-[^/]*-stable-[^/]*\.exe$' } |
        Sort-Object { [version] $_.version.TrimStart('v') } -Descending | Select-Object -First 1
    if (-not $newest) { throw 'No stable 64-bit Windows installer in the list of Companion downloads' }

    @{ URL64 = $newest.uri; Version = $newest.version.TrimStart('v') }
}

update -ChecksumFor 64
