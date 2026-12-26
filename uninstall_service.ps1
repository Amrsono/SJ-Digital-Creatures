# ============================================================
# SJ Incubator — Windows Service Uninstaller
# Run this script as Administrator (right-click → Run as Admin)
# ============================================================

$ServiceName = "SJIncubator"

Write-Host ""
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host "  SJ Incubator - Windows Service Remover" -ForegroundColor Cyan
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host ""

if (-NOT ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "[ERROR] Please run this script as Administrator." -ForegroundColor Red
    pause; exit 1
}

$existing = Get-Service -Name $ServiceName -ErrorAction SilentlyContinue
if (-not $existing) {
    Write-Host "[INFO] Service '$ServiceName' is not installed. Nothing to do." -ForegroundColor Yellow
    pause; exit 0
}

Write-Host "[1/2] Stopping service '$ServiceName'..." -ForegroundColor Yellow
nssm stop $ServiceName
Start-Sleep -Seconds 2

Write-Host "[2/2] Removing service '$ServiceName'..." -ForegroundColor Yellow
nssm remove $ServiceName confirm

Write-Host ""
Write-Host "[OK] Service removed successfully." -ForegroundColor Green
Write-Host ""
pause
