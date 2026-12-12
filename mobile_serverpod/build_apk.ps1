param(
  [Parameter(Mandatory = $true)]
  [string]$ServerUrl
)

$ErrorActionPreference = "Stop"
$flutterDir = Join-Path $PSScriptRoot "crimevision\crimevision_flutter"

if (-not $ServerUrl.EndsWith("/")) {
  $ServerUrl = "$ServerUrl/"
}

Push-Location $flutterDir
try {
  Write-Host "Building CrimeVision release APK for $ServerUrl ..." -ForegroundColor Cyan
  flutter build apk --release "--dart-define=SERVER_URL=$ServerUrl"
  $apkPath = Join-Path $flutterDir "build\app\outputs\flutter-apk\app-release.apk"
  Write-Host "`nAPK ready at: $apkPath" -ForegroundColor Green
}
finally {
  Pop-Location
}
