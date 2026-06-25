# Shared helpers for Flutter mobile build scripts

function Get-ProjectRoot {
    $root = Split-Path -Parent $PSScriptRoot
    if (-not (Test-Path (Join-Path $root "pubspec.yaml"))) {
        throw "Cannot find pubspec.yaml. Run scripts from health_system project."
    }
    return $root
}

function Test-FlutterBat {
    param(
        [Parameter(Mandatory = $true)]
        [string]$RootOrBatPath
    )

    if ($RootOrBatPath -match '\\bin\\flutter\.bat$' -or $RootOrBatPath -match '/bin/flutter\.bat$') {
        return (Test-Path $RootOrBatPath)
    }

    $candidate = Join-Path $RootOrBatPath "bin\flutter.bat"
    return (Test-Path $candidate)
}

function Get-FlutterBatFromRoot {
    param(
        [Parameter(Mandatory = $true)]
        [string]$RootOrBatPath
    )

    if ($RootOrBatPath -match '\\bin\\flutter\.bat$' -or $RootOrBatPath -match '/bin/flutter\.bat$') {
        return (Resolve-Path $RootOrBatPath).Path
    }

    return (Resolve-Path (Join-Path $RootOrBatPath "bin\flutter.bat")).Path
}

function Read-FlutterRootFromFile {
    param(
        [Parameter(Mandatory = $true)]
        [string]$FilePath
    )

    if (-not (Test-Path $FilePath)) {
        return $null
    }

    $line = Get-Content $FilePath -ErrorAction SilentlyContinue |
        ForEach-Object { $_.Trim() } |
        Where-Object { $_ -and -not $_.StartsWith('#') } |
        Select-Object -First 1

    if (-not $line) {
        return $null
    }

    if (Test-FlutterBat $line) {
        return (Get-FlutterBatFromRoot $line)
    }

    return $null
}

function Resolve-FlutterCommand {
    $projectRoot = Get-ProjectRoot

    $flutter = Get-Command flutter -ErrorAction SilentlyContinue
    if ($flutter) {
        return $flutter.Source
    }

    $configFiles = @(
        (Join-Path $projectRoot ".flutter-root")
        (Join-Path $projectRoot "scripts\flutter-root.local.txt")
    )

    foreach ($file in $configFiles) {
        $fromFile = Read-FlutterRootFromFile $file
        if ($fromFile) {
            Write-Host "Using Flutter from config: $fromFile" -ForegroundColor DarkGray
            return $fromFile
        }
    }

    if ($env:FLUTTER_ROOT) {
        if (Test-FlutterBat $env:FLUTTER_ROOT) {
            return (Get-FlutterBatFromRoot $env:FLUTTER_ROOT)
        }
    }

    $commonRoots = @(
        (Join-Path $projectRoot "..\..\softwares\flutter")
        (Join-Path $projectRoot "..\softwares\flutter")
        (Join-Path $projectRoot "softwares\flutter")
        "E:\biyesheji\softwares\flutter"
        "E:\flutter"
        "D:\flutter"
        "C:\flutter"
        "C:\src\flutter"
        (Join-Path $env:LOCALAPPDATA "flutter")
        (Join-Path $env:USERPROFILE "flutter")
        (Join-Path $env:USERPROFILE "dev\flutter")
        (Join-Path $env:USERPROFILE "development\flutter")
    )

    foreach ($root in $commonRoots) {
        try {
            if (Test-FlutterBat $root) {
                Write-Host "Using Flutter from: $root" -ForegroundColor DarkGray
                return (Get-FlutterBatFromRoot $root)
            }
        } catch {
            continue
        }
    }

    throw @"
Flutter not found.

Do ONE of the following:

  1. Run configure-flutter.bat and enter your Flutter SDK path
  2. Install Flutter: https://docs.flutter.dev/get-started/install/windows
     Then add Flutter\bin to PATH, or set FLUTTER_ROOT
  3. Create .flutter-root in project root with one line, e.g.:
     E:\softwares\flutter

After configuration, run setup-mobile.bat again.
"@
}

function Invoke-Flutter {
    param(
        [Parameter(Mandatory = $true)]
        [string[]]$Arguments
    )

    $flutter = Resolve-FlutterCommand
    Write-Host ">> `"$flutter`" $($Arguments -join ' ')" -ForegroundColor Cyan
    & $flutter @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "Flutter command failed (exit $LASTEXITCODE): $($Arguments -join ' ')"
    }
}

function Ensure-MobilePlatforms {
    param(
        [Parameter(Mandatory = $true)]
        [string]$ProjectRoot
    )

    Set-Location $ProjectRoot

    Invoke-Flutter @("pub", "get")

    $androidDir = Join-Path $ProjectRoot "android"
    $iosDir = Join-Path $ProjectRoot "ios"

    if (-not (Test-Path $androidDir) -or -not (Test-Path $iosDir)) {
        Write-Host "Generating android/ and ios/ platform projects..." -ForegroundColor Yellow
        Invoke-Flutter @("create", ".")
    }
}

function Set-AndroidCleartextTraffic {
    param(
        [Parameter(Mandatory = $true)]
        [string]$ProjectRoot
    )

    $manifestPath = Join-Path $ProjectRoot "android\app\src\main\AndroidManifest.xml"
    if (-not (Test-Path $manifestPath)) {
        Write-Host "AndroidManifest.xml not found, skipping cleartext patch." -ForegroundColor Yellow
        return
    }

    $content = Get-Content $manifestPath -Raw -Encoding UTF8
    if ($content -match 'usesCleartextTraffic="true"') {
        Write-Host "Android cleartext traffic already enabled." -ForegroundColor DarkGray
        return
    }

    $updated = $content -replace '<application(\s)', '<application android:usesCleartextTraffic="true"$1'
    if ($updated -eq $content) {
        Write-Host "Could not patch AndroidManifest.xml automatically." -ForegroundColor Yellow
        Write-Host "Add android:usesCleartextTraffic=`"true`" to <application> manually." -ForegroundColor Yellow
        return
    }

    Set-Content -Path $manifestPath -Value $updated -Encoding UTF8 -NoNewline
    Write-Host "Enabled HTTP cleartext traffic in AndroidManifest.xml (for LAN backend)." -ForegroundColor Green
}

function Copy-BuildArtifacts {
    param(
        [Parameter(Mandatory = $true)]
        [string]$ProjectRoot,
        [Parameter(Mandatory = $true)]
        [string[]]$SourceFiles,
        [Parameter(Mandatory = $true)]
        [string]$Label
    )

    $distDir = Join-Path $ProjectRoot "dist\$Label"
    New-Item -ItemType Directory -Force -Path $distDir | Out-Null

    $timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $copied = @()

    foreach ($source in $SourceFiles) {
        if (-not (Test-Path $source)) {
            continue
        }
        $name = [IO.Path]::GetFileNameWithoutExtension($source)
        $ext = [IO.Path]::GetExtension($source)
        $dest = Join-Path $distDir "${name}-${timestamp}${ext}"
        Copy-Item $source $dest -Force
        $copied += $dest
    }

    return $copied
}

function Show-BuildSummary {
    param(
        [Parameter(Mandatory = $true)]
        [string[]]$Artifacts
    )

    Write-Host ""
    Write-Host "========================================" -ForegroundColor Green
    Write-Host " Build completed successfully" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green

    foreach ($file in $Artifacts) {
        Write-Host "  $file"
    }

    Write-Host ""
    Write-Host "Install on Android:" -ForegroundColor Cyan
    Write-Host "  Copy APK to phone, or run: adb install <apk-path>"
    Write-Host ""
    Write-Host "Configure backend in app:" -ForegroundColor Cyan
    Write-Host "  Login screen -> Settings -> LAN: http://<PC-IP>:8080/api/v1"
    Write-Host ""
}
