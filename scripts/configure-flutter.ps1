$ErrorActionPreference = "Stop"
. "$PSScriptRoot\common.ps1"

function Test-FlutterRootPath {
    param([string]$Path)

    if (-not $Path) {
        return $false
    }

    $normalized = $Path.Trim().Trim('"')
    if (-not $normalized) {
        return $false
    }

    return (Test-FlutterBat $normalized)
}

$projectRoot = Get-ProjectRoot
$configPath = Join-Path $projectRoot ".flutter-root"
$examplePath = Join-Path $projectRoot ".flutter-root.example"

Write-Host ""
Write-Host "Flutter SDK Configuration" -ForegroundColor Cyan
Write-Host "=========================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Enter the Flutter SDK folder path."
Write-Host "It must contain: bin\flutter.bat"
Write-Host ""
Write-Host "Example: E:\softwares\flutter"
Write-Host ""

$existing = $null
if (Test-Path $configPath) {
    $existing = Read-FlutterRootFromFile $configPath
    if ($existing) {
        Write-Host "Current config points to: $existing" -ForegroundColor DarkGray
        Write-Host ""
    }
}

if (-not $existing) {
    $detected = $null
    try {
        $detected = Resolve-FlutterCommand
    } catch {
        $detected = $null
    }

    if ($detected) {
        Write-Host "Detected Flutter: $detected" -ForegroundColor Green
        $saveDetected = Read-Host "Save this path? [Y/n]"
        if ($saveDetected -eq "" -or $saveDetected -match '^[Yy]') {
            $root = Split-Path (Split-Path $detected -Parent) -Parent
            Set-Content -Path $configPath -Value $root -Encoding UTF8
            Write-Host "Saved to .flutter-root" -ForegroundColor Green
            exit 0
        }
    }
}

$inputPath = Read-Host "Flutter SDK path"
if (-not (Test-FlutterRootPath $inputPath)) {
    Write-Host ""
    Write-Host "Invalid path. Could not find bin\flutter.bat under:" -ForegroundColor Red
    Write-Host "  $($inputPath.Trim())"
    Write-Host ""
    Write-Host "Install Flutter from:" -ForegroundColor Yellow
    Write-Host "  https://docs.flutter.dev/get-started/install/windows"
    Write-Host ""
    Write-Host "After install, run this script again." -ForegroundColor Yellow
    exit 1
}

$normalized = $inputPath.Trim().Trim('"')
Set-Content -Path $configPath -Value $normalized -Encoding UTF8

$flutterBat = Get-FlutterBatFromRoot $normalized
Write-Host ""
Write-Host "Saved: $configPath" -ForegroundColor Green
Write-Host "Flutter: $flutterBat" -ForegroundColor Green
Write-Host ""
Write-Host "Next: run setup-mobile.bat" -ForegroundColor Cyan
