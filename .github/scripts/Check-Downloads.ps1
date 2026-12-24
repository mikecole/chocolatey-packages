<#
.SYNOPSIS
    Starts an update of the packages whose download no longer matches their checksum.

.DESCRIPTION
    Used by .github/workflows/check-downloads.yml, for packages whose download URL has no version.
    For each package it:
      1. Reads the URL and the SHA256 checksum from the package's install script.
      2. Asks the server for the file's date and size. If they are the same as last time, it uses the
         checksum from last time. Otherwise it downloads the file.
      3. If the checksum isn't the package's, downloads the file again a minute later, in case the
         publisher's servers don't all have the same file yet.
    It then starts the update workflow once for all changed packages. Their update is forced, so that a
    file that was replaced without a new version number gets a fix version.

    A download that fails is only a warning: the daily update run reports packages that stay broken.
    The same new file starts an update at most once a day, so that a failing update isn't repeated hourly.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string[]] $Package,
    [Parameter(Mandatory)] [string] $StateFile,
    [Parameter(Mandatory)] [string] $Ref,
    [int] $RecheckSeconds = 60
)

$ErrorActionPreference = 'Stop'
$repoRoot  = Resolve-Path (Join-Path $PSScriptRoot '../..')
$userAgent = 'chocolatey-au'    # SourceForge answers browsers with a web page instead of the file

function Write-Summary([string] $Text) {
    Write-Host $Text
    if ($env:GITHUB_STEP_SUMMARY) { Add-Content $env:GITHUB_STEP_SUMMARY $Text }
}

function Get-PackageDownload([string] $Id) {
    $script = Get-Content (Join-Path $repoRoot "automatic/$Id/tools/*") -Include 'chocolateyInstall.ps1' -Raw
    $url      = [regex]::Match($script, "(?im)^\s*url\s*=\s*'([^']+)'").Groups[1].Value
    $checksum = [regex]::Match($script, "(?im)^\s*\`$?checksum\s*=\s*'([0-9a-f]{64})'").Groups[1].Value
    if (!$url -or !$checksum) { throw "No URL or SHA256 checksum in the install script of $Id" }
    @{ Url = $url; Checksum = $checksum.ToLower() }
}

# The date and size of the file on the server, or nothing if the server doesn't give a date
function Get-Signature([string] $Url) {
    $headers = curl --silent --show-error --fail --location --head --max-time 60 --retry 2 --user-agent $userAgent $Url
    if ($LASTEXITCODE -ne 0) { return }
    # With redirects there is a block of headers for each response: use the last one
    $last = @(($headers -join "`n") -split "`n\s*`n" | Where-Object { $_ -match '\S' })[-1]
    $date = [regex]::Match($last, '(?im)^last-modified:\s*(.+?)\s*$').Groups[1].Value
    $size = [regex]::Match($last, '(?im)^content-length:\s*(\d+)').Groups[1].Value
    if ($date) { "$date, $size bytes" }
}

function Get-DownloadHash([string] $Url) {
    $file = New-TemporaryFile
    try {
        curl --silent --show-error --fail --location --max-time 300 --retry 2 --user-agent $userAgent --output $file $Url
        if ($LASTEXITCODE -ne 0) { throw "curl exit code $LASTEXITCODE" }
        $start = [Text.Encoding]::ASCII.GetString((Get-Content $file -AsByteStream -TotalCount 2))
        if ($start -cnotin 'MZ', 'PK') { throw 'the server sent something other than an exe or zip file' }
        (Get-FileHash $file -Algorithm SHA256).Hash.ToLower()
    } finally { Remove-Item $file -Force }
}

$state = if (Test-Path $StateFile) { Get-Content $StateFile -Raw | ConvertFrom-Json -AsHashtable } else { @{} }
$before = $state | ConvertTo-Json -Depth 5
$changed = @()

foreach ($id in $Package) {
    try {
        $download  = Get-PackageDownload $id
        $signature = Get-Signature $download.Url
        $seen      = $state[$id]
        if ($signature -and $seen -and $seen.signature -eq $signature) {
            $hash = $seen.hash; $how = 'same file as last time'
        } else {
            Write-Host "${id}: downloading (on the server: '$signature', last time: '$($seen.signature)')"
            $hash = Get-DownloadHash $download.Url; $how = 'downloaded'
        }

        if ($hash -ne $download.Checksum -and $how -eq 'downloaded') {
            Write-Host "${id}: the file has changed; downloading it again in $RecheckSeconds seconds"
            Start-Sleep -Seconds $RecheckSeconds
            if ((Get-DownloadHash $download.Url) -ne $hash) { throw 'two downloads gave different files' }
        }
    } catch {
        Write-Host "::warning::Could not check ${id}: $_"
        Write-Summary "- :warning: ${id}: could not check the download: $_"
        continue
    }

    if (!$seen) { $seen = @{} }
    $seen.signature = $signature
    $seen.hash      = $hash
    $state[$id]     = $seen

    if ($hash -eq $download.Checksum) {
        Write-Summary "- ${id}: OK ($how)"
    } elseif ($seen.requestedHash -eq $hash -and ([datetime]::UtcNow - ([datetime] $seen.requestedAt).ToUniversalTime()).TotalHours -lt 24) {
        Write-Summary "- :hourglass: ${id}: changed, and an update was already started at $($seen.requestedAt)"
    } else {
        Write-Summary "- :arrows_counterclockwise: ${id}: the file at $($download.Url) has changed"
        $changed += $id
    }
}

if ($changed) {
    # GitHub keeps only one waiting run in the update workflow's concurrency group, so starting one
    # while another waits would cancel that one, for example the push of a new package
    $workflow = "repos/$env:GITHUB_REPOSITORY/actions/workflows/update.yml"
    $runs = gh api "$workflow/runs?per_page=30" --jq '[.workflow_runs[] | select(.status != "completed")] | length'
    if ($LASTEXITCODE -ne 0) { throw 'Could not list the update runs' }

    if ([int] $runs) {
        Write-Summary "An update run is already active, so the update of $($changed -join ', ') waits for the next check."
    } else {
        $names = $changed -join ' '
        gh api -X POST "$workflow/dispatches" -f "ref=$Ref" -f "inputs[only_packages]=$names" -f "inputs[forced_packages]=$names"
        if ($LASTEXITCODE -ne 0) { throw "Could not start the update of $names" }
        Write-Summary "Started the update workflow for: $names"
        foreach ($id in $changed) {
            $state[$id].requestedHash = $state[$id].hash
            $state[$id].requestedAt   = [datetime]::UtcNow.ToString('u')
        }
    }
}

$after = $state | ConvertTo-Json -Depth 5
if ($after -ne $before) {
    New-Item -ItemType Directory -Force (Split-Path $StateFile) | Out-Null
    Set-Content $StateFile $after
    if ($env:GITHUB_OUTPUT) { Add-Content $env:GITHUB_OUTPUT 'state_changed=true' }
}
