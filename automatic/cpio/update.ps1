$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$feed = 'https://sourceforge.net/projects/gnuwin32/rss?path=/cpio'
$files = 'https://downloads.sourceforge.net/project/gnuwin32/cpio'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*-bin\.zip')" = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*url\s*=\s*)('.*-dep\.zip')" = "`$1'$($Latest.LibrariesUrl)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')(\s*# program)"   = "`$1'$($Latest.Checksum32)'`$3"
            "(?i)(^\s*checksum\s*=\s*)('.*')(\s*# libraries)" = "`$1'$($Latest.LibrariesChecksum)'`$3"
        }
    }
}

function global:au_BeforeUpdate {
    # Not Get-RemoteChecksum: SourceForge answers PowerShell's own web commands with a web page
    $zip = Join-Path ([IO.Path]::GetTempPath()) 'cpio-libraries.zip'
    (New-Object Net.WebClient).DownloadFile($Latest.LibrariesUrl, $zip)
    if ([Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes($zip), 0, 2) -ne 'PK') { throw "$($Latest.LibrariesUrl) did not return a zip file" }
    $Latest.LibrariesChecksum = (Get-FileHash $zip -Algorithm SHA256).Hash.ToLower()
    Remove-Item $zip
}

function global:au_GetLatest {
    $xml = (Invoke-WebRequest $feed -UseBasicParsing).Content
    $newest = [regex]::Matches($xml, '/cpio/(?<release>[\d.]+(-\d+)?)/cpio-\k<release>-bin\.zip') | ForEach-Object { $_.Groups['release'].Value } |
        Sort-Object { [version] $_.Replace('-', '.') } -Descending | Select-Object -First 1
    if (-not $newest) { throw "No download in $feed" }

    # 2.6-2 is the second build of cpio 2.6, so its package version is 2.6.0.2
    $number, $build = $newest -split '-'
    if (-not $build) { $build = 0 }
    $parts = @($number -split '\.')
    while ($parts.Count -lt 3) { $parts += '0' }

    @{
        URL32        = "$files/$newest/cpio-$newest-bin.zip"
        LibrariesUrl = "$files/$newest/cpio-$newest-dep.zip"
        Version      = ($parts + $build) -join '.'
    }
}

update -ChecksumFor 32
