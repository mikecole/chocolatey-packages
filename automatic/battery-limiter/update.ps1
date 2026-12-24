$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$url = 'https://www.robotonfire.com/bl/download/setup.zip'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url\s*=\s*)('.*')"      = "`$1'$($Latest.URL32)'"
            "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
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
    # The link is always the same. Only the MSI in the archive has the version.
    $folder = Join-Path ([IO.Path]::GetTempPath()) "au-$([guid]::NewGuid())"
    New-Item $folder -ItemType Directory | Out-Null
    try {
        (New-Object Net.WebClient).DownloadFile($url, "$folder\setup.zip")
        Expand-Archive "$folder\setup.zip" $folder
        $version = Get-MsiVersion "$folder\BLSetup.msi"
    } finally {
        Remove-Item $folder -Recurse -Force -ErrorAction SilentlyContinue
    }
    if ($version -notmatch '^\d+(\.\d+)+$') { throw "Unexpected version in the MSI: $version" }

    @{ URL32 = $url; Version = $version }
}

update -ChecksumFor 32
