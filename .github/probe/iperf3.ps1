Run 'version' { iperf3 -v }
$p = Background iperf3 @('-s'); Start-Sleep 2
Run 'tcp' { iperf3 -c 127.0.0.1 -t 2 }
Run 'reverse json' { iperf3 -c 127.0.0.1 -t 2 -R -P 3 -J | Select-Object -Last 12 }
Check 'client' { iperf3 -c 127.0.0.1 -t 1 | Out-Null; $LASTEXITCODE -eq 0 }
Check 'udp' { iperf3 -c 127.0.0.1 -u -b 100M -t 1 | Out-Host; $LASTEXITCODE -eq 0 }
Check 'ipv6 and both ways' { iperf3 -c ::1 --bidir -t 1 | Out-Null; $LASTEXITCODE -eq 0 }
