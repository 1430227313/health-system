@echo off
chcp 65001 >nul
setlocal

cd /d "%~dp0"

echo.
echo [Health System] Mobile Platform Setup
echo.

call "%~dp0scripts\run-ps.cmd" -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\setup-mobile.ps1"
set EXIT_CODE=%ERRORLEVEL%

echo.
if %EXIT_CODE% neq 0 (
    echo Setup failed. See messages above.
    pause
    exit /b %EXIT_CODE%
)

echo Done.
pause
