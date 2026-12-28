Run 'version' { kubeshark version }
Run 'help' { kubeshark --help }
Run 'config' { cmd /c "kubeshark config 2>&1" | Select-Object -First 25 }
Run 'tap without cluster' { cmd /c "kubeshark tap 2>&1" | Select-Object -First 12 }
Run 'clean help' { kubeshark clean --help }
