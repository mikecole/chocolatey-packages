$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

# This page also has the newest version, and its links keep working after the next release
$downloadPage = 'https://openvsp.org/download_old.php'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

# The OpenVSP site often drops connections, so try a few times
function global:Invoke-WithRetry([scriptblock] $Action) {
    for ($attempt = 1; ; $attempt++) {
        try { return & $Action } catch {
            if ($attempt -ge 6) { throw }
            Start-Sleep -Seconds (3 * $attempt)
        }
    }
}

function global:au_BeforeUpdate {
    $file = Join-Path ([IO.Path]::GetTempPath()) 'openvsp.zip'
    Invoke-WithRetry { Invoke-WebRequest $Latest.URL64 -OutFile $file -UseBasicParsing }
    $Latest.Checksum64 = (Get-FileHash $file -Algorithm SHA256).Hash.ToLower()
    Remove-Item $file
}

function global:au_GetLatest {
    $page = (Invoke-WithRetry { Invoke-WebRequest $downloadPage -UseBasicParsing }).Content

    # There is one build for each supported Python version: take the newest
    $newest = [regex]::Matches($page, 'zips/old/windows/OpenVSP-(?<version>\d+(\.\d+)+)-win64-Python(?<python>\d+\.\d+)\.zip') |
        Sort-Object { [version] $_.Groups['version'].Value }, { [version] $_.Groups['python'].Value } | Select-Object -Last 1
    if (-not $newest) { throw "No 64-bit Windows zip in $downloadPage" }

    @{ URL64 = "https://openvsp.org/$($newest.Value)"; Version = $newest.Groups['version'].Value }
}

update -NoCheckUrl -ChecksumFor none
