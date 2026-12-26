# ============================================================
# SJ Incubator — Windows Service Installer
# Run via install_service.bat (self-elevates) or manually as Admin
# ============================================================

$ServiceName  = "SJIncubator"
$DisplayName  = "SJ Incubator Server"
$Description  = "SJ Digital Creatures - AI Incubator web server on port 8080"
$PythonExe    = "C:\Python314\python.exe"
# Just the filename — AppDirectory sets the working dir, no spaces problem
$ScriptPath   = "server.py"
$WorkDir      = "d:\github repos\Sj\ai-incubator"
$LogDir       = "d:\github repos\Sj\ai-incubator\logs"
$LogOut       = "$LogDir\service_stdout.log"
$LogErr       = "$LogDir\service_stderr.log"

Write-Host ""
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host "  SJ Incubator - Windows Service Installer" -ForegroundColor Cyan
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host ""

# -- Check admin
if (-NOT ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "[ERROR] Please run this script as Administrator." -ForegroundColor Red
    Write-Host "        Use install_service.bat to auto-elevate." -ForegroundColor Yellow
    pause; exit 1
}

# -- Find NSSM
Write-Host "[1/6] Checking NSSM..." -ForegroundColor Yellow
$nssmCmd = Get-Command nssm -ErrorAction SilentlyContinue
if ($nssmCmd) {
    $nssmExe = $nssmCmd.Source
} else {
    $wingetBase = "$env:LOCALAPPDATA\Microsoft\WinGet\Packages"
    $nssmExe = $null
    if (Test-Path $wingetBase) {
        $found = Get-ChildItem -Path $wingetBase -Recurse -Filter "nssm.exe" -ErrorAction SilentlyContinue |
                 Where-Object { $_.FullName -like "*win64*" } | Select-Object -First 1
        if ($found) { $nssmExe = $found.FullName }
    }
}
if (-not $nssmExe) {
    Write-Host "[ERROR] NSSM not found. Run: winget install nssm" -ForegroundColor Red
    pause; exit 1
}
Write-Host "      [OK] NSSM: $nssmExe" -ForegroundColor Green

# -- Check Python
Write-Host "[2/6] Checking Python at $PythonExe..." -ForegroundColor Yellow
if (-not (Test-Path $PythonExe)) {
    Write-Host "[ERROR] Python not found at $PythonExe" -ForegroundColor Red
    pause; exit 1
}
Write-Host "      [OK] Python found." -ForegroundColor Green

# -- Create logs dir
Write-Host "[3/6] Creating logs directory..." -ForegroundColor Yellow
New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
Write-Host "      [OK] $LogDir" -ForegroundColor Green

# -- Remove existing service
Write-Host "[4/6] Checking for existing service..." -ForegroundColor Yellow
$existing = Get-Service -Name $ServiceName -ErrorAction SilentlyContinue
if ($existing) {
    Write-Host "      Found existing service. Stopping and removing..." -ForegroundColor Yellow
    & $nssmExe stop $ServiceName 2>$null
    Start-Sleep -Seconds 2
    & $nssmExe remove $ServiceName confirm
    Write-Host "      [OK] Old service removed." -ForegroundColor Green
} else {
    Write-Host "      No existing service found." -ForegroundColor Green
}

# -- Install service
# Pass "server.py" as the argument directly in the install command
# AppDirectory handles the working directory so no full path needed = no spaces issue
Write-Host "[5/6] Installing service '$ServiceName'..." -ForegroundColor Yellow
& $nssmExe install $ServiceName $PythonExe $ScriptPath
& $nssmExe set $ServiceName AppDirectory $WorkDir
& $nssmExe set $ServiceName Start SERVICE_AUTO_START
& $nssmExe set $ServiceName AppStdout $LogOut
& $nssmExe set $ServiceName AppStderr $LogErr
& $nssmExe set $ServiceName AppRotateFiles 1
& $nssmExe set $ServiceName AppRotateBytes 5242880
& $nssmExe set $ServiceName AppRestartDelay 5000
& $nssmExe set $ServiceName DisplayName $DisplayName
& $nssmExe set $ServiceName Description $Description
Write-Host "      [OK] Service installed and configured." -ForegroundColor Green

# -- Start service
Write-Host "[6/6] Starting service..." -ForegroundColor Yellow
& $nssmExe start $ServiceName
Start-Sleep -Seconds 4

$status = (Get-Service -Name $ServiceName -ErrorAction SilentlyContinue).Status
if ($status -eq "Running") {
    Write-Host ""
    Write-Host "=============================================" -ForegroundColor Green
    Write-Host "  SUCCESS! SJIncubator service is RUNNING." -ForegroundColor Green
    Write-Host "  App available at: http://localhost:8080"   -ForegroundColor Green
    Write-Host "  Logs: $LogDir"                             -ForegroundColor Green
    Write-Host "=============================================" -ForegroundColor Green
} else {
    Write-Host "[WARNING] Service status: $status" -ForegroundColor Yellow
    Write-Host "          Check logs at: $LogErr" -ForegroundColor Yellow
}

Write-Host ""
pause
