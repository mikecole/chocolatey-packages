$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_BeforeUpdate {
    # Not with -ChecksumFor, which would leave the program in the package
    $Latest.Checksum32 = Get-RemoteChecksum $Latest.URL32
}

function global:au_GetLatest {
    # Not every release has a program for Windows, so take the newest one that does
    $newest = Invoke-RestMethod 'https://api.github.com/repos/Bitmessage/PyBitmessage/releases' |
        ForEach-Object { $_ } | Where-Object { -not $_.prerelease -and -not $_.draft } |
        ForEach-Object { $_.assets } |
        Where-Object { $_.name -match '^Bitmessage_x86_(\d+(?:\.\d+)+)\.exe$' } |
        Sort-Object { [version] ($_.name -replace '^Bitmessage_x86_|\.exe$') } -Descending | Select-Object -First 1
    if (-not $newest) { throw 'No release with a program for Windows found' }

    @{ URL32 = $newest.browser_download_url; Version = $newest.name -replace '^Bitmessage_x86_|\.exe$' }
}

update -ChecksumFor none
