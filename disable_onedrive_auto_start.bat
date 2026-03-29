@echo off
echo Disabling OneDrive Auto-Start
echo ==============================
echo.

echo This script will disable OneDrive from starting automatically.
echo It requires administrator privileges for some operations.
echo.

echo Checking admin privileges...
net session >nul 2>&1
if %errorLevel% == 0 (
    echo ✓ Running with administrator privileges
) else (
    echo ✗ This script requires administrator privileges for full functionality.
    echo Some operations may fail without admin rights.
    echo.
)

echo.
echo 1. Removing OneDrive from Windows Startup (Registry)
echo.
echo Checking for OneDrive startup entry...
reg query "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Run" /v OneDrive >nul 2>&1
if %errorLevel% == 0 (
    echo Removing OneDrive startup entry...
    reg delete "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Run" /v OneDrive /f
    echo ✓ OneDrive startup entry removed from registry
) else (
    echo ✓ OneDrive startup entry not found in registry
)

echo.
echo 2. Disabling OneDrive via Task Manager
echo.
echo Note: Please disable OneDrive in Task Manager manually:
echo 1. Press Ctrl+Shift+Esc to open Task Manager
echo 2. Go to "Startup" tab
echo 3. Find "Microsoft OneDrive"
echo 4. Right-click and select "Disable"

echo.
echo 3. Disabling OneDrive Scheduled Tasks (Admin)
echo.
echo Disabling OneDrive scheduled tasks...
schtasks /change /tn "OneDrive Reporting Task" /disable 2>nul
schtasks /change /tn "OneDrive Standalone Update Task" /disable 2>nul
schtasks /change /tn "OneDrive\Startup Task" /disable 2>nul
echo Scheduled tasks disabled (if they existed)

echo.
echo 4. Disabling OneDrive via Group Policy (Admin)
echo.
echo Note: For Windows Pro/Enterprise users:
echo 1. Press Win+R, type gpedit.msc
echo 2. Navigate to: Computer Configuration > Administrative Templates > Windows Components > OneDrive
echo 3. Enable "Prevent the usage of OneDrive for file storage"
echo 4. Enable "Prevent OneDrive from generating network traffic"

echo.
echo 5. Stopping OneDrive Process
echo.
echo Stopping OneDrive if running...
taskkill /f /im OneDrive.exe 2>nul
if %errorLevel% == 0 (
    echo ✓ OneDrive process stopped
) else (
    echo OneDrive process was not running
)

echo.
echo 6. Disabling OneDrive via Settings App
echo.
echo Note: Please disable OneDrive in Settings:
echo 1. Open Settings (Win+I)
echo 2. Go to Apps > Startup
echo 3. Find "Microsoft OneDrive"
echo 4. Toggle it to Off

echo.
echo 7. Additional Registry Settings (Admin)
echo.
echo Setting additional registry keys to disable OneDrive...
reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\OneDrive" /v "DisableFileSync" /t REG_DWORD /d 1 /f 2>nul
reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\OneDrive" /v "DisableFileSyncNGSC" /t REG_DWORD /d 1 /f 2>nul
echo Additional registry settings applied

echo.
echo ========================================
echo OneDrive Auto-Start Disabled
echo ========================================
echo.
echo Summary:
echo - Removed OneDrive from startup registry
echo - Disabled scheduled tasks
echo - Stopped OneDrive process
echo - Applied policy registry settings
echo.
echo Note: Some changes may require a restart to take effect.
echo You may still need to:
echo 1. Disable OneDrive in Task Manager Startup tab
echo 2. Disable OneDrive in Settings > Apps > Startup
echo 3. For full disable, consider Group Policy (Pro/Enterprise)
echo.
pause