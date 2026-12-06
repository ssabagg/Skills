@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\quitar.ps1" %*
echo.
pause
