$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$downloads = 'https://www.fluentd.org/download/fluent_package'
$ltsPattern = 'https://packages\.fluentd\.org/(lts/\d+/windows)/index\.html'
$msiPattern = 'fluent-package-(\d+(?:\.\d+)+)-x64\.msi'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    # The download page links to the folder of the newest long-term support series first
    $page = (Invoke-WebRequest $downloads -UseBasicParsing).Content
    if ($page -notmatch $ltsPattern) { throw "No LTS folder for Windows on $downloads" }
    $folder = "https://fluentd.cdn.cncf.io/$($Matches[1])"

    $index = (Invoke-WebRequest "$folder/index.html" -UseBasicParsing).Content
    $version = [regex]::Matches($index, $msiPattern) | ForEach-Object { [version] $_.Groups[1].Value } |
        Sort-Object -Descending | Select-Object -First 1
    if (-not $version) { throw "No .msi in $folder" }

    @{ URL64 = "$folder/fluent-package-$version-x64.msi"; Version = "$version" }
}

update -NoCheckUrl -ChecksumFor 64
