@echo off
echo Disabling Windows Firewall Notifications
echo ==========================================
echo.
echo This script requires Administrator privileges!
echo.

echo Checking admin privileges...
net session >nul 2>&1
if %errorLevel% == 0 (
    echo ✓ Running with administrator privileges
) else (
    echo ✗ ERROR: This script requires administrator privileges!
    echo Please right-click and select "Run as administrator"
    pause
    exit /b 1
)

echo.
echo 1. Disabling Firewall Notifications via Registry
echo.
echo Disabling Domain Profile notifications...
reg add "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\DomainProfile" /v "DisableNotifications" /t REG_DWORD /d 1 /f
echo Disabling Private Profile notifications...
reg add "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\PrivateProfile" /v "DisableNotifications" /t REG_DWORD /d 1 /f
echo Disabling Public Profile notifications...
reg add "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\PublicProfile" /v "DisableNotifications" /t REG_DWORD /d 1 /f

echo.
echo 2. Disabling Firewall Application Notifications
echo.
echo Disabling application notifications...
reg add "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\DomainProfile\AuthorizedApplications" /v "DisableAppNotifications" /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\PrivateProfile\AuthorizedApplications" /v "DisableAppNotifications" /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\PublicProfile\AuthorizedApplications" /v "DisableAppNotifications" /t REG_DWORD /d 1 /f

echo.
echo 3. Disabling Firewall Logging Notifications
echo.
echo Disabling firewall logging...
reg add "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\DomainProfile\Logging" /v "LogAllowedConnections" /t REG_DWORD /d 0 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\PrivateProfile\Logging" /v "LogAllowedConnections" /t REG_DWORD /d 0 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\PublicProfile\Logging" /v "LogAllowedConnections" /t REG_DWORD /d 0 /f

echo.
echo 4. Disabling Firewall Notifications in Windows Security
echo.
echo Disabling security center firewall notifications...
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender Security Center\Firewall and network protection" /v "DisableNotifications" /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender Security Center\App and browser protection" /v "DisableNotifications" /t REG_DWORD /d 1 /f

echo.
echo 5. Disabling Action Center Firewall Notifications
echo.
echo Disabling action center firewall notifications...
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings\Microsoft.Windows.SecHealthUI_cw5n1h2txyewy!SecHealthUI" /v "Enabled" /t REG_DWORD /d 0 /f

echo.
echo 6. Disabling Network Location Awareness Notifications
echo.
echo Disabling network location notifications...
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Reliability" /v "IgnoreNetworkLocationChange" /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Reliability" /v "IgnoreNoncriticalNotifications" /t REG_DWORD /d 1 /f

echo.
echo 7. Disabling Toast Notifications for Firewall
echo.
echo Disabling toast notifications for firewall...
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\PushNotifications" /v "ToastEnabled" /t REG_DWORD /d 0 /f

echo.
echo 8. Restarting Windows Firewall Service (Optional)
echo.
echo WARNING: Restarting firewall service may cause temporary network interruption!
echo.
set /p confirm="Do you want to restart Windows Firewall service? (Y/N): "
if /i "%confirm%"=="Y" (
    echo Restarting Windows Firewall service...
    net stop mpssvc
    timeout /t 3
    net start mpssvc
    echo ✓ Firewall service restarted
) else (
    echo Firewall service not restarted
)

echo.
echo 9. Creating Firewall Rules to Block Notifications
echo.
echo Creating outbound rule to block firewall notification servers...
netsh advfirewall firewall add rule name="Block Firewall Notification Servers" dir=out action=block remoteip=13.107.4.50,40.126.28.11,23.103.136.0/24 enable=yes
echo Creating rule to block Windows Update notification servers...
netsh advfirewall firewall add rule name="Block Windows Update Notifications" dir=out action=block remoteip=20.190.128.0/18,40.126.0.0/18 enable=yes

echo.
echo 10. Verification
echo.
echo Checking firewall status...
netsh advfirewall show allprofiles state
echo.
echo Checking notification settings...
reg query "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\DomainProfile" /v DisableNotifications 2>nul
reg query "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\PrivateProfile" /v DisableNotifications 2>nul
reg query "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\PublicProfile" /v DisableNotifications 2>nul

echo.
echo ========================================
echo Firewall Notifications Disabled
echo ========================================
echo.
echo Changes applied:
echo - Domain/Private/Public Profile notifications disabled
echo - Application notifications disabled
echo - Firewall logging disabled
echo - Security center firewall notifications disabled
echo - Action center firewall notifications disabled
echo - Network location notifications disabled
echo - Toast notifications disabled
echo - Notification servers blocked (optional)
echo.
echo Notes:
echo 1. Firewall will still block unauthorized connections
echo 2. Some changes may require restart
echo 3. Windows Update may re-enable some settings
echo 4. Consider using Group Policy for permanent changes
echo.
echo To re-enable firewall notifications:
echo   reg delete "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\DomainProfile" /v DisableNotifications /f
echo   reg delete "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\PrivateProfile" /v DisableNotifications /f
echo   reg delete "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\PublicProfile" /v DisableNotifications /f
echo.
pause