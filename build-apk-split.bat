@echo off
chcp 65001 >nul
setlocal

cd /d "%~dp0"

echo.
echo [Health System] Android APK Split-ABI Release Build
echo.

call "%~dp0scripts\run-ps.cmd" -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\build-apk.ps1" -Mode release -SplitAbi
set EXIT_CODE=%ERRORLEVEL%

echo.
if %EXIT_CODE% neq 0 (
    echo Build failed. See messages above.
    pause
    exit /b %EXIT_CODE%
)

echo Done.
pause
