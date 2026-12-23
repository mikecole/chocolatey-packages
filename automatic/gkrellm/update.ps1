$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$downloads = 'https://www.srcbox.net/projects/gkrellm/downloads'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    $html = (Invoke-WebRequest "$downloads/" -UseBasicParsing).Content
    $newest = [regex]::Matches($html, 'gkrellm-(\d+(\.\d+)+)-win64-setup\.exe') |
        Sort-Object { [version] $_.Groups[1].Value } -Descending | Select-Object -First 1
    if (-not $newest) { throw "No 64-bit installer on $downloads" }

    $version = $newest.Groups[1].Value
    @{ URL64 = "$downloads/$version/$($newest.Value)"; Version = $version }
}

update -ChecksumFor 64
