@echo off
:: ============================================================
:: SJ Incubator — Self-Elevating Service Installer
:: Double-click this file — it will request Admin via UAC
:: ============================================================

:: Check if already running as Admin
net session >nul 2>&1
if %errorlevel% == 0 goto :RUN_AS_ADMIN

:: Not admin — re-launch self with elevation via UAC prompt
echo Requesting Administrator privileges...
powershell -Command "Start-Process cmd -ArgumentList '/c \"%~f0\"' -Verb RunAs"
exit /b

:RUN_AS_ADMIN
title SJ Incubator - Service Installer (Admin)
cd /d "%~dp0"

echo.
echo =============================================
echo   SJ Incubator - Windows Service Installer
echo =============================================
echo.

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install_service.ps1"

pause
