$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

# Vonage keeps a copy of each release under its own name, next to the unversioned file that changes with
# every release. The per-machine MSI often comes out later than the version in latest.yml, or not at all.
$bucket = 'https://s3.amazonaws.com/vbcdesktop.vonage.com'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:au_GetLatest {
    $listing = (Invoke-WebRequest "$bucket/?prefix=prod/win/VonageBusinessSetupPerMachine.msi" -UseBasicParsing).Content
    $version = [regex]::Matches($listing, '<Key>prod/win/VonageBusinessSetupPerMachine\.msi (\d+\.\d+\.\d+)\.msi</Key>') |
        ForEach-Object { [version] $_.Groups[1].Value } | Sort-Object -Descending | Select-Object -First 1
    if (-not $version) { throw "No per-machine MSI in the listing of $bucket" }

    @{ URL64 = "$bucket/prod/win/VonageBusinessSetupPerMachine.msi%20$version.msi"; Version = "$version" }
}

update -ChecksumFor 64
