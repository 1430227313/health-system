@echo off
chcp 65001 >nul
setlocal

cd /d "%~dp0"

echo.
echo [Health System] Configure Flutter SDK Path
echo.

call "%~dp0scripts\run-ps.cmd" -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\configure-flutter.ps1"
set EXIT_CODE=%ERRORLEVEL%

echo.
if %EXIT_CODE% neq 0 (
    pause
    exit /b %EXIT_CODE%
)

pause
