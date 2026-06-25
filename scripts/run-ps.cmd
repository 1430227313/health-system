@echo off
setlocal EnableExtensions

set "PS_EXE="

if exist "%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" (
    set "PS_EXE=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
)

if not defined PS_EXE if exist "%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe" (
    set "PS_EXE=%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe"
)

if not defined PS_EXE if exist "%ProgramFiles%\PowerShell\7\pwsh.exe" (
    set "PS_EXE=%ProgramFiles%\PowerShell\7\pwsh.exe"
)

if not defined PS_EXE if exist "%ProgramFiles(x86)%\PowerShell\7\pwsh.exe" (
    set "PS_EXE=%ProgramFiles(x86)%\PowerShell\7\pwsh.exe"
)

if not defined PS_EXE (
    where powershell >nul 2>&1
    if not errorlevel 1 set "PS_EXE=powershell"
)

if not defined PS_EXE (
    where pwsh >nul 2>&1
    if not errorlevel 1 set "PS_EXE=pwsh"
)

if not defined PS_EXE (
    echo ERROR: PowerShell not found.
    echo.
    echo Try one of the following:
    echo   1. Add %SystemRoot%\System32\WindowsPowerShell\v1.0 to PATH
    echo   2. Install PowerShell 7 from https://github.com/PowerShell/PowerShell
    exit /b 1
)

"%PS_EXE%" %*
exit /b %ERRORLEVEL%
