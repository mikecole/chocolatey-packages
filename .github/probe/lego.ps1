Run 'version' { lego --version }
Run 'help' { lego --help }
Run 'run help' { lego run --help }
Run 'dnshelp' { lego dnshelp }
Run 'dnshelp cloudflare' { lego dnshelp -c cloudflare }
Run 'staging, which must be refused' { cmd /c "lego run --server letsencrypt-staging --accept-tos --email test@example.com --domains example.com --http 2>&1" }
Run 'migrate help' { lego migrate --help }
Get-ChildItem -Recurse | Select-Object -ExpandProperty FullName | Write-Host
