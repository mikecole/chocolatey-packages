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
    # Microsoft's link leads to the newest MSI. Only the MSI itself has the whole version.
    $request = [Net.WebRequest]::Create('https://aka.ms/GetPCHealthCheckApp')
    $request.Method = 'HEAD'
    $response = $request.GetResponse()
    $url = $response.ResponseUri.AbsoluteUri
    $response.Close()
    if ($url -notmatch '^https://download\.microsoft\.com/.+/x64/WindowsPCHealthCheckSetup\.msi$') { throw "Unexpected download: $url" }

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
