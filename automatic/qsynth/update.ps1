$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

# Not every Qsynth release has a Windows build, so look for the newest one that does
$feed = 'https://sourceforge.net/projects/qsynth/rss?path=/qsynth'
$filePattern = '<title><!\[CDATA\[(?<path>/qsynth/[^/\]]+/qsynth-(?<version>\d+(\.\d+)+)-[\d.]+\.win-x64-setup\.exe)\]'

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
        ForEach-Object { @{ Path = $_.Groups['path'].Value; Version = [version] ($_.Groups['version'].Value) } } |
        Sort-Object { $_.Version } | Select-Object -Last 1
    if (-not $newest) { throw "No Windows download in $feed" }

    @{ URL64 = "https://sourceforge.net/projects/qsynth/files$($newest.Path)/download"; Version = $newest.Version.ToString() }
}

update -NoCheckUrl -ChecksumFor 64
