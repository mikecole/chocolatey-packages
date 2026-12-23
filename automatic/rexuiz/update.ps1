$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

# Rexuiz-2.5.5-260531.zip, where the last part is the build date, is package version 2.5.5.260531
$feed = 'https://sourceforge.net/projects/rexuiz/rss?path=/'
$filePattern = '<title><!\[CDATA\[(?<path>/Rexuiz-(?<version>\d+\.\d+\.\d+)-(?<date>\d{6})\.zip)\]'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    $content = (Invoke-WebRequest $feed -UseBasicParsing).Content
    if ($content -is [byte[]]) { $content = [Text.Encoding]::UTF8.GetString($content) }

    $newest = [regex]::Matches($content, $filePattern) |
        ForEach-Object { @{ Path = $_.Groups['path'].Value; Version = [version] ("$($_.Groups['version'].Value).$($_.Groups['date'].Value)") } } |
        Sort-Object { $_.Version } | Select-Object -Last 1
    if (-not $newest) { throw "No Windows download in $feed" }

    @{ URL64 = "https://sourceforge.net/projects/rexuiz/files$($newest.Path)/download"; Version = $newest.Version.ToString() }
}

update -NoCheckUrl -ChecksumFor 64
