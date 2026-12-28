$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$folder = 'https://download.xnview.com/versions/XnView_Classic'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_GetLatest {
    # The developer's list has the checksums of the newest version only
    $list = (Invoke-WebRequest "$folder/XnView_Classic-CHECKSUMS.txt" -UseBasicParsing).Content
    if ($list -is [byte[]]) { $list = [Text.Encoding]::UTF8.GetString($list) }
    $files = [regex]::Matches($list, '(?m)^([0-9a-f]{64})\s+\*?XnView(?:_Classic)?-(\d+(?:\.\d+)+)-win-full\.exe\s*$')
    if (-not $files.Count) { throw 'No installer in the checksum list' }
    $newest = $files | Sort-Object { [version] $_.Groups[2].Value } | Select-Object -Last 1
    $version = $newest.Groups[2].Value

    @{
        Version    = $version
        URL32      = "$folder/XnView_Classic-$version-win-full.exe"
        Checksum32 = $newest.Groups[1].Value
    }
}

update -ChecksumFor none
