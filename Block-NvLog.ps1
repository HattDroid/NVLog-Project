# Block-NvLog.ps1
# Stops NVDisplay.Container.exe from rewriting nvlog.nvlgstg (GeForce 621.14 / 621.24 idle SSD-write bug).
# Run as Administrator. Undo with Unblock-NvLog.ps1.

$ErrorActionPreference = 'Stop'

# Relaunch elevated if needed
$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) {
    Start-Process -FilePath (Get-Process -Id $PID).Path -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    exit
}

$svc = 'NVDisplay.ContainerLocalSystem'
$dir = 'C:\ProgramData\NVIDIA Corporation\nvtopps\nct'
$f   = Join-Path $dir 'nvlog.nvlgstg'
$everyone = '*S-1-1-0'

if (-not (Test-Path $dir)) { Write-Host "Folder not found: $dir" -ForegroundColor Red; Read-Host 'Press Enter to exit'; exit 1 }

Write-Host "Stopping $svc..."
Stop-Service $svc -Force

if (Test-Path $f) {
    (Get-Item $f -Force).IsReadOnly = $true
} else {
    # File missing: put a folder with the same name in its place so it can't be recreated
    New-Item -ItemType Directory -Path $f -Force | Out-Null
    Write-Host "Log file was missing; created placeholder folder instead."
}

icacls $f   /deny "${everyone}:(W,D)"
icacls $dir /deny "${everyone}:(DC)"

Write-Host "Starting $svc..."
Start-Service $svc

Get-Item $f -Force | Select-Object FullName, Length, LastWriteTime, IsReadOnly | Format-List
Write-Host "Done. Check later that LastWriteTime has not changed." -ForegroundColor Green
Read-Host 'Press Enter to exit'
