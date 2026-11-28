# Unblock-NvLog.ps1
# Reverses Block-NvLog.ps1: removes the deny rules and read-only flag from nvlog.nvlgstg.
# Run as Administrator.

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

Write-Host "Stopping $svc..."
Stop-Service $svc -Force

if (Test-Path $dir) { icacls $dir /remove:d $everyone }

if (Test-Path $f) {
    icacls $f /remove:d $everyone
    $item = Get-Item $f -Force
    if ($item.PSIsContainer) {
        # Placeholder folder from the block script: remove it so the log can be recreated
        Remove-Item $f -Force -Recurse
        Write-Host "Removed placeholder folder."
    } else {
        $item.IsReadOnly = $false
    }
}

Write-Host "Starting $svc..."
Start-Service $svc

Write-Host "Done. NVIDIA logging restored to normal." -ForegroundColor Green
Read-Host 'Press Enter to exit'
