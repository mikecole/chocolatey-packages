$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"        = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')"   = "`$1'$($Latest.Checksum32)'"
        }
    }
}

$feed = 'https://sourceforge.net/projects/googlesyncmod/rss?path=/Releases'
$filePattern = '<title><!\[CDATA\[(?<path>/Releases/(?<version>\d+\.\d+\.\d+)/SetupGCSM-\k<version>\.msi)\]'

function global:au_GetLatest {
    $content = (Invoke-WebRequest $feed -UseBasicParsing).Content
    if ($content -is [byte[]]) { $content = [Text.Encoding]::UTF8.GetString($content) }

    $newest = [regex]::Matches($content, $filePattern) |
        ForEach-Object { @{ Path = $_.Groups['path'].Value; Version = [version] ($_.Groups['version'].Value) } } |
        Sort-Object { $_.Version } | Select-Object -Last 1
    if (-not $newest) { throw "No installer in $feed" }

    @{ URL32 = "https://sourceforge.net/projects/googlesyncmod/files$($newest.Path)/download"; Version = $newest.Version.ToString() }
}

function global:au_BeforeUpdate {
    $Latest.Checksum32 = Get-RemoteChecksum $Latest.URL32
}

update -NoCheckUrl -ChecksumFor none
