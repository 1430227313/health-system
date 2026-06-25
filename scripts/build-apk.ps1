param(
    [ValidateSet("release", "debug")]
    [string]$Mode = "release",
    [switch]$SplitAbi,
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

    $buildArgs = @("build", "apk")
    if ($Mode -eq "debug") {
        $buildArgs += "--debug"
    } else {
        $buildArgs += "--release"
    }
    if ($SplitAbi) {
        $buildArgs += "--split-per-abi"
    }

    Invoke-Flutter $buildArgs

    $outputDir = Join-Path $projectRoot "build\app\outputs\flutter-apk"
    $pattern = if ($Mode -eq "debug") { "app-debug*.apk" } else { "app-*release*.apk" }
    $apkFiles = Get-ChildItem -Path $outputDir -Filter $pattern -ErrorAction SilentlyContinue |
        Select-Object -ExpandProperty FullName

    if (-not $apkFiles -or $apkFiles.Count -eq 0) {
        throw "No APK files found in $outputDir"
    }

    $label = if ($SplitAbi) { "apk-split-$Mode" } else { "apk-$Mode" }
    $copied = Copy-BuildArtifacts -ProjectRoot $projectRoot -SourceFiles $apkFiles -Label $label
    Show-BuildSummary -Artifacts $copied
}
catch {
    Write-Host ""
    Write-Host "Build failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
