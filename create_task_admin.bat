@echo off
echo Network Monitoring Task Setup
echo ============================
echo.
echo This script will create a scheduled task for daily network monitoring.
echo Please run as Administrator!
echo.
echo Checking admin privileges...
net session >nul 2>&1
if %errorLevel% == 0 (
    echo ✓ Running with administrator privileges
) else (
    echo ✗ This script requires administrator privileges!
    echo Please right-click and select "Run as administrator"
    pause
    exit /b 1
)
echo.
echo Creating scheduled task "NetworkMonitor"...
echo.

schtasks /create /tn "NetworkMonitor" /tr "powershell.exe -ExecutionPolicy Bypass -WindowStyle Hidden -File \"D:\network_monitor_scheduled.ps1\"" /sc daily /st 08:00 /ru SYSTEM /rl HIGHEST

if %errorLevel% == 0 (
    echo.
    echo ✓ Task created successfully!
    echo.
    echo Task Details:
    echo   Name: NetworkMonitor
    echo   Schedule: Daily at 08:00 AM
    echo   User: SYSTEM
    echo   Script: D:\network_monitor_scheduled.ps1
    echo.
    echo Task will run automatically every day at 8:00 AM.
    echo Log files: D:\network_monitor_log_YYYYMMDD.txt
    echo Reports: D:\network_monitor_report_YYYYMMDD_HHmmss.txt
    echo.
    echo To run task manually: schtasks /run /tn "NetworkMonitor"
    echo To check task status: schtasks /query /tn "NetworkMonitor"
) else (
    echo.
    echo ✗ Failed to create task!
    echo Error code: %errorLevel%
    echo.
    echo Please ensure:
    echo 1. You are running as administrator
    echo 2. The monitoring script exists: D:\network_monitor_scheduled.ps1
    echo 3. No conflicting task exists
)

echo.
pause