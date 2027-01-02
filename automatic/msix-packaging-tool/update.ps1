$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(-ge \[version\] )('[\d.]+')" = "`$1'$($Latest.Version)'"
            "(?i)(^\s*url\s*=\s*)('.*')" = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_BeforeUpdate { $Latest.Checksum32 = Get-RemoteChecksum $Latest.URL32 }

function global:au_GetLatest {
    # The source of Microsoft's page with the download for PCs without the Store
    $page = Invoke-RestMethod 'https://raw.githubusercontent.com/MicrosoftDocs/msix-docs/main/msix-src/packaging-tool/disconnected-environment.md'
    $found = [regex]::Matches($page, '(?i)https://download\.microsoft\.com/download/[\w/-]+/MSIXPackagingToolv(\d+(?:\.\d+){3})\.msixbundle')
    $urls = @($found | ForEach-Object { $_.Value } | Select-Object -Unique)
    if ($urls.Count -ne 1) { throw "Expected one download, found $($urls.Count): $($urls -join ', ')" }

    @{ URL32 = $urls[0]; Version = $found[0].Groups[1].Value }
}

update -ChecksumFor none
