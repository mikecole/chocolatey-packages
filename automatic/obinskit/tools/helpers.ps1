function New-DownloadRequest([string] $Url) {
  $request = [Net.HttpWebRequest] [Net.WebRequest]::Create($Url)
  $request.UserAgent = 'Chocolatey command line'
  $request.Timeout = 60000
  $request.ReadWriteTimeout = 60000
  if ($env:chocolateyProxyLocation) {
    $request.Proxy = New-Object Net.WebProxy $env:chocolateyProxyLocation, $true
    if ($env:chocolateyProxyUser) {
      $request.Proxy.Credentials = New-Object Net.NetworkCredential $env:chocolateyProxyUser, $env:chocolateyProxyPassword
    }
  }
  $request
}

function Get-DownloadSize([string] $Url) {
  $request = New-DownloadRequest $Url
  $request.Method = 'HEAD'
  $response = $request.GetResponse()
  try { $response.ContentLength } finally { $response.Dispose() }
}

# Hexcore's server is slow and sometimes drops the connection. Get-ChocolateyWebFile would start again from the
# beginning, so this downloads the file in as many pieces as it takes. Chocolatey's own checks follow afterwards.
function Save-SlowDownload([string] $Url, [string] $Path) {
  $failures = 0
  while ($true) {
    $have = if (Test-Path -LiteralPath $Path) { (Get-Item -LiteralPath $Path).Length } else { 0 }
    $start = $have
    $response = $stream = $file = $null
    try {
      $request = New-DownloadRequest $Url
      if ($have) { $request.AddRange([long] $have) }

      try { $response = $request.GetResponse() }
      catch {
        # Hexcore's server answers with an error 500 when there is nothing after what we have, so compare the sizes
        if ($have -and $have -ge (Get-DownloadSize $Url)) { return }
        throw
      }

      # A server that ignores the range sends the whole file
      $resumed = [int] $response.StatusCode -eq 206
      if (-not $resumed) { $have = $start = 0 }
      $total = $have + $response.ContentLength
      $mode = if ($resumed) { [IO.FileMode]::Append } else { [IO.FileMode]::Create }
      $file = New-Object IO.FileStream $Path, $mode
      $stream = $response.GetResponseStream()
      if ($resumed) { Write-Host "Continuing the download at $([math]::Round($have / 1MB)) MB" }

      $buffer = New-Object byte[] 65536
      $reported = Get-Date
      while (($read = $stream.Read($buffer, 0, $buffer.Length)) -gt 0) {
        $file.Write($buffer, 0, $read)
        $have += $read
        if (((Get-Date) - $reported).TotalSeconds -ge 60) {
          Write-Host "Downloaded $([math]::Round($have / 1MB)) of $([math]::Round($total / 1MB)) MB"
          $reported = Get-Date
        }
      }
      if ($have -ge $total) { return }
      throw 'The server closed the connection early'
    } catch {
      # Only give up if several tries in a row bring nothing new
      if ($have -gt $start) { $failures = 0 }
      $failures++
      if ($failures -ge 5) { throw "Could not download $Url : $($_.Exception.Message)" }
      Write-Host "The download stopped: $($_.Exception.Message) Trying again."
    } finally {
      if ($file) { $file.Dispose() }
      if ($stream) { $stream.Dispose() }
      if ($response) { $response.Dispose() }
    }
    Start-Sleep -Seconds 5
  }
}
