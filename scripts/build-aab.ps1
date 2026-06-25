param(
    [switch]$SkipSetup
)

$ErrorActionPreference = "Stop"
. "$PSScriptRoot\common.ps1"

$projectRoot = Get-ProjectRoot

try {
    if (-not $SkipSetup) {
        Ensure-MobilePlatforms -ProjectRoot $projectRoot
        Set-AndroidCleartextTraffic -ProjectRoot $projectRoot
    }

    Set-Location $projectRoot
    Invoke-Flutter @("build", "appbundle", "--release")

    $aabPath = Join-Path $projectRoot "build\app\outputs\bundle\release\app-release.aab"
    if (-not (Test-Path $aabPath)) {
        throw "AAB not found at $aabPath"
    }

    $copied = Copy-BuildArtifacts -ProjectRoot $projectRoot -SourceFiles @($aabPath) -Label "aab-release"
    Show-BuildSummary -Artifacts $copied
}
catch {
    Write-Host ""
    Write-Host "Build failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
