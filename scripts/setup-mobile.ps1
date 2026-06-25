$ErrorActionPreference = "Stop"
. "$PSScriptRoot\common.ps1"

$projectRoot = Get-ProjectRoot

try {
    Ensure-MobilePlatforms -ProjectRoot $projectRoot
    Set-AndroidCleartextTraffic -ProjectRoot $projectRoot

    Write-Host ""
    Write-Host "Mobile platform setup complete." -ForegroundColor Green
    Write-Host "Run build-apk.bat to create an Android APK." -ForegroundColor Cyan
    Invoke-Flutter @("doctor")
}
catch {
    Write-Host ""
    Write-Host "Setup failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
