$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$url = 'https://installer.studio-prod.pokemon.com/installer/PokemonTCGLiveInstaller.msi'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(?i)(^\s*url64bit\s*=\s*)('.*')"   = "`$1'$($Latest.URL64)'"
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
    # The link is always the same, and only the MSI itself has the version. It's a large file, so also
    # take the checksum from this download.
    $msi = Join-Path ([IO.Path]::GetTempPath()) "au-$([guid]::NewGuid()).msi"
    try {
        (New-Object Net.WebClient).DownloadFile($url, $msi)
        $version = Get-MsiVersion $msi
        $checksum = (Get-FileHash $msi -Algorithm SHA256).Hash.ToLower()
    } finally {
        # Windows Installer can keep the file open until its objects are collected
        [GC]::Collect(); [GC]::WaitForPendingFinalizers()
        Remove-Item $msi -Force -ErrorAction SilentlyContinue
    }
    if ($version -notmatch '^\d+(\.\d+)+$') { throw "Unexpected version in the MSI: $version" }

    @{ URL64 = $url; Version = $version; Checksum64 = $checksum }
}

update -NoCheckUrl -ChecksumFor none
