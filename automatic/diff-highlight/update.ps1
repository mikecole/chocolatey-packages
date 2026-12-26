$ErrorActionPreference = 'Stop'
Import-Module Chocolatey-AU

$raw = 'https://raw.githubusercontent.com/git/git'

function global:au_SearchReplace {
    @{
        'tools\ChocolateyInstall.ps1' = @{
            "(git/git/)v[\d.]+(/contrib)"  = "`${1}v$($Latest.Tag)`$2"
            "(\`$moduleChecksum = )'.*'"   = "`$1'$($Latest.ModuleChecksum)'"
            "(\`$mainChecksum = )'.*'"     = "`$1'$($Latest.MainChecksum)'"
        }
    }
}

function Get-FileChecksum($tag, $name) {
    $bytes = (New-Object Net.WebClient).DownloadData("$raw/v$tag/contrib/diff-highlight/$name")
    [BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash($bytes)).Replace('-', '').ToLower()
}

function global:au_GetLatest {
    $install = Get-Content "$PSScriptRoot\tools\chocolateyInstall.ps1" -Raw
    if ($install -notmatch 'git/git/v([\d.]+)/contrib') { throw 'No Git version in the install script' }
    $tag = $Matches[1]

    # The version is the Git version that last changed the script, so a new Git without changes to it is no update
    $refs = Invoke-RestMethod 'https://api.github.com/repos/git/git/git/matching-refs/tags/v'
    $newest = $refs.ref -replace '^refs/tags/v' | Where-Object { $_ -match '^\d+(\.\d+)+$' } | Sort-Object { [version] $_ } | Select-Object -Last 1
    if (-not $newest) { throw 'No version tags' }
    $moduleChecksum = Get-FileChecksum $newest 'DiffHighlight.pm'
    $mainChecksum = Get-FileChecksum $newest 'diff-highlight.perl'
    if (-not ($install.Contains($moduleChecksum) -and $install.Contains($mainChecksum))) { $tag = $newest }

    @{ Version = $tag; Tag = $tag; ModuleChecksum = $moduleChecksum; MainChecksum = $mainChecksum }
}

update -NoCheckUrl -ChecksumFor none
