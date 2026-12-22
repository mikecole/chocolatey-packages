$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

# Upstream sometimes releases only source code, so look at the Windows folder rather than the project's
# latest file. The feed lists files by date, so sort by version.
$feed = 'https://sourceforge.net/projects/mtfmapper/rss?path=/windows'
$filePattern = '/windows/mtfmapper-(\d+(?:\.\d+)+)-win64\.exe\]'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    $page = Invoke-WebRequest -Uri $feed -UseBasicParsing
    $version = [regex]::Matches($page.Content, $filePattern) |
        ForEach-Object { $_.Groups[1].Value } |
        Sort-Object { [version] $_ } -Descending |
        Select-Object -First 1
    if (-not $version) { throw "No mtfmapper-<version>-win64.exe in the SourceForge feed $feed" }

    @{
        URL64   = "https://downloads.sourceforge.net/project/mtfmapper/windows/mtfmapper-$version-win64.exe"
        Version = $version
    }
}

update -NoCheckUrl -ChecksumFor 64
