$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

function global:au_SearchReplace {
    @{
        'tools\chocolateyInstall.ps1' = @{
            "(-ge \[version\] )('[\d.]+')" = "`$1'$($Latest.Version)'"
            "(?i)(^\s*url64bit\s*=\s*)('.*')" = "`$1'$($Latest.URL64)'"
            "(?i)(^\s*checksum64\s*=\s*)('.*')" = "`$1'$($Latest.Checksum64)'"
        }
    }
}

function global:Get-MsiVersion([string] $Path) {
    $installer = New-Object -ComObject WindowsInstaller.Installer
    $invoke = { param($Object, $Name, $Kind, $Arguments) $Object.GetType().InvokeMember($Name, $Kind, $null, $Object, $Arguments) }
    $database = & $invoke $installer 'OpenDatabase' 'InvokeMethod' @($Path, 0)
    $view = & $invoke $database 'OpenView' 'InvokeMethod' @("SELECT Value FROM Property WHERE Property = 'ProductVersion'")
    & $invoke $view 'Execute' 'InvokeMethod' $null | Out-Null
    $record = & $invoke $view 'Fetch' 'InvokeMethod' $null
    & $invoke $record 'StringData' 'GetProperty' @(1)
}

function global:au_GetLatest {
    # The link for x64 devices on https://learn.microsoft.com/windows/client-management/deploy-unified-copilot-app
    $request = [Net.WebRequest]::Create('https://go.microsoft.com/fwlink/?linkid=2370805')
    $request.Method = 'HEAD'
    $response = $request.GetResponse()
    $url = $response.ResponseUri.AbsoluteUri
    $response.Close()
    if ($url -notmatch '^https://(download\.microsoft\.com/download|msedge\.sf\.dl\.delivery\.mp\.microsoft\.com/filestreamingservice/files)/[\w-]+/CopilotStableEnterpriseX64\.msi$') { throw "Unexpected download: $url" }

    # Every version has its own link, so a known link needs no download
    $script = Get-Content 'tools\chocolateyInstall.ps1' -Raw
    if (-not $global:au_Force -and $script.Contains("'$url'") -and $script -match "-ge \[version\] '([\d.]+)'") {
        $version = $Matches[1]
        if ($script -match "checksum64\s*=\s*'([0-9a-f]{64})'") { return @{ URL64 = $url; Version = $version; Checksum64 = $Matches[1] } }
    }

    $file = Join-Path ([IO.Path]::GetTempPath()) "au-$([guid]::NewGuid()).msi"
    try {
        (New-Object Net.WebClient).DownloadFile($url, $file)
        $version = Get-MsiVersion $file
        $checksum = (Get-FileHash $file -Algorithm SHA256).Hash.ToLower()
    } finally {
        Remove-Item $file -Force -ErrorAction SilentlyContinue
    }
    if ($version -notmatch '^\d+(\.\d+)+$') { throw "Unexpected version in the MSI: $version" }

    @{ URL64 = $url; Version = $version; Checksum64 = $checksum }
}

update -ChecksumFor none
