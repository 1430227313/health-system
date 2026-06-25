@echo off
chcp 65001 >nul
setlocal

cd /d "%~dp0"

echo.
echo [Health System] Android App Bundle (AAB) for Google Play
echo.

call "%~dp0scripts\run-ps.cmd" -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\build-aab.ps1"
set EXIT_CODE=%ERRORLEVEL%

echo.
if %EXIT_CODE% neq 0 (
    echo Build failed. See messages above.
    pause
    exit /b %EXIT_CODE%
)

echo Done.
pause
