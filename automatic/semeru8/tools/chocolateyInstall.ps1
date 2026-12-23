$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'semeru8'
  fileType       = 'msi'
  url            = 'https://github.com/ibmruntimes/semeru8-binaries/releases/download/jdk-8.0.514.0/ibm-semeru-open-jdk_x86-32_windows_8.0.514.0.msi'
  checksum       = '2c7bb424620ffa6259a0f7cb55d86d82f576483a6d904a0cc884fa02f5160b8b'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/ibmruntimes/semeru8-binaries/releases/download/jdk-8.0.514.0/ibm-semeru-open-jdk_x64_windows_8.0.514.0.msi'
  checksum64     = 'f8bc0aaa95017af1f33c20fab38f8e854eec6af010a8e0cbd262a093ff097941'
  checksumType64 = 'sha256'
  # JAVA_HOME isn't one of the installer's default features, but Java tools expect it
  silentArgs     = '/qn /norestart ALLUSERS=1 ADDLOCAL=FeatureMain,FeatureEnvironment,FeatureJarFileRunWith,FeatureJavaHome'
  validExitCodes = @(0, 3010, 1641)
  softwareName   = 'IBM Semeru Runtime Open Edition (JDK) 8.*'
}

Install-ChocolateyPackage @packageArgs
