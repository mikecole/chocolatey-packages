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

function global:au_BeforeUpdate {
    # The server sends the MSI gzipped, and Chocolatey unzips it while downloading. Its size then doesn't match
    # the Content-Length header, which makes Chocolatey-AU's own checksum download fail, so do it here.
    $file = [IO.Path]::GetTempFileName()
    $client = New-Object System.Net.WebClient
    try {
        $client.DownloadFile($Latest.URL64, $file)
        if ((Get-Item $file).Length -ne [long] $client.ResponseHeaders['Content-Length']) { throw "Incomplete download of $($Latest.URL64)" }

        $stream = [IO.File]::OpenRead($file)
        if ($client.ResponseHeaders['Content-Encoding'] -eq 'gzip') {
            $stream = New-Object System.IO.Compression.GZipStream $stream, ([IO.Compression.CompressionMode]::Decompress)
        }
        $Latest.Checksum64 = (Get-FileHash -InputStream $stream -Algorithm SHA256).Hash.ToLower()
    } finally {
        if ($stream) { $stream.Dispose() }
        $client.Dispose()
        Remove-Item $file -ErrorAction SilentlyContinue
    }
}

function global:au_GetLatest {
    $listing = (Invoke-WebRequest "$bucket/?prefix=prod/win/VonageBusinessSetupPerMachine.msi" -UseBasicParsing).Content
    $version = [regex]::Matches($listing, '<Key>prod/win/VonageBusinessSetupPerMachine\.msi (\d+\.\d+\.\d+)\.msi</Key>') |
        ForEach-Object { [version] $_.Groups[1].Value } | Sort-Object -Descending | Select-Object -First 1
    if (-not $version) { throw "No per-machine MSI in the listing of $bucket" }

    @{ URL64 = "$bucket/prod/win/VonageBusinessSetupPerMachine.msi%20$version.msi"; Version = "$version" }
}

update -ChecksumFor none
