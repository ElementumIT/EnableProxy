@echo off
setlocal
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0EnableProxy.ps1"
if errorlevel 1 (
    echo Failed to enable the proxy. See the PowerShell output above.
    pause
)
