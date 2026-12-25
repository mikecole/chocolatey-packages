$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$releases = 'https://downloads.apache.org/spark/'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(^\s*[$]archiveUrl\s*=\s*)('.*')" = "`$1'$($Latest.Url)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')"  = "`$1'$($Latest.Checksum)'"
        }
    }
}

function global:au_GetLatest {
    # Only final versions: previews are named like spark-4.0.0-preview2
    $page = Invoke-WebRequest $releases -UseBasicParsing
    $version = [regex]::Matches($page.Content, 'href="spark-(\d+(\.\d+)+)/"') | ForEach-Object { [version] $_.Groups[1].Value } |
        Sort-Object -Descending | Select-Object -First 1
    if (-not $version) { throw "No version found on $releases" }

    # Apache publishes the checksum, so the 500 MB archive doesn't have to be downloaded here
    $file = "spark-$version/spark-$version-bin-hadoop3.tgz"
    $sha = (Invoke-WebRequest "$releases$file.sha512" -UseBasicParsing).Content
    if ($sha -is [byte[]]) { $sha = [Text.Encoding]::ASCII.GetString($sha) }
    if ($sha -notmatch '(?i)\b([0-9a-f]{128})\b') { throw "Unexpected checksum file for $file" }

    @{ Url = "https://archive.apache.org/dist/spark/$file"; Checksum = $Matches[1].ToLower(); Version = "$version" }
}

update -NoCheckUrl -ChecksumFor none
