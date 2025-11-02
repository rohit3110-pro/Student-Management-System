# Script to cleanly restart the backend server
Write-Host "Stopping all Node.js processes..." -ForegroundColor Yellow

# Kill all Node processes
Get-Process -Name node -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue

# Wait for ports to be released
Start-Sleep -Seconds 3

# Verify port 5000 is free
$portCheck = netstat -ano | findstr :5000
if ($portCheck) {
    Write-Host "WARNING: Port 5000 may still be in use. Killing any remaining processes..." -ForegroundColor Red
    $portProcesses = Get-NetTCPConnection -LocalPort 5000 -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess -Unique
    foreach ($procId in $portProcesses) {
        Stop-Process -Id $procId -Force -ErrorAction SilentlyContinue
    }
    Start-Sleep -Seconds 2
}

Write-Host "Starting backend server..." -ForegroundColor Green
npm start

