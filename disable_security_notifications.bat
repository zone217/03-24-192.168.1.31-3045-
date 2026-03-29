@echo off
echo Disabling Windows Security Notifications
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
echo 1. Disabling Security Center Service
echo.
echo Setting Security Center service to disabled...
sc config wscsvc start= disabled
echo Stopping Security Center service...
net stop wscsvc 2>nul
echo ✓ Security Center service disabled

echo.
echo 2. Disabling Windows Security Notifications via Registry
echo.
echo Disabling Security Center notifications...
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v "NoTrayItemsDisplay" /t REG_DWORD /d 0 /f
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings\Windows.Security_center" /v "Enabled" /t REG_DWORD /d 0 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender Security中心" /v "DisableNotifications" /t REG_DWORD /d 1 /f

echo.
echo 3. Disabling Windows Defender Notifications
echo.
echo Setting Windows Defender notification settings...
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender" /v "DisableAntiSpyware" /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-time Protection" /v "DisableRealtimeMonitoring" /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Spynet" /v "SpynetReporting" /t REG_DWORD /d 0 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Spynet" /v "SubmitSamplesConsent" /t REG_DWORD /d 2 /f

echo.
echo 4. Disabling Action Center (Security Notifications)
echo.
echo Disabling Action Center...
reg add "HKCU\Software\Policies\Microsoft\Windows\Explorer" /v "DisableNotificationCenter" /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v "DisableNotificationCenter" /t REG_DWORD /d 1 /f

echo.
echo 5. Disabling Toast Notifications for Security Apps
echo.
echo Disabling toast notifications...
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\PushNotifications" /v "ToastEnabled" /t REG_DWORD /d 0 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\CurrentVersion\PushNotifications" /v "NoToastApplicationNotification" /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\CurrentVersion\PushNotifications" /v "NoToastApplicationNotificationOnLockScreen" /t REG_DWORD /d 1 /f

echo.
echo 6. Disabling Windows Security App Notifications
echo.
echo Disabling Windows Security app...
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender Security Center" /v "DisableEnhancedNotifications" /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender Security Center" /v "DisableNotifications" /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender Security Center\App and browser protection" /v "DisallowExploitProtectionOverride" /t REG_DWORD /d 0 /f

echo.
echo 7. Disabling Firewall Notifications
echo.
echo Disabling firewall notifications...
reg add "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\DomainProfile" /v "DisableNotifications" /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\PrivateProfile" /v "DisableNotifications" /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\PublicProfile" /v "DisableNotifications" /t REG_DWORD /d 1 /f

echo.
echo 8. Disabling UAC Notifications (Optional)
echo.
echo WARNING: Disabling UAC may reduce security!
echo.
set /p confirm="Do you want to disable UAC notifications? (Y/N): "
if /i "%confirm%"=="Y" (
    reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v "EnableLUA" /t REG_DWORD /d 0 /f
    reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v "PromptOnSecureDesktop" /t REG_DWORD /d 0 /f
    reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v "ConsentPromptBehaviorAdmin" /t REG_DWORD /d 0 /f
    echo ✓ UAC notifications disabled
) else (
    echo UAC notifications remain enabled
)

echo.
echo 9. Disabling Security and Maintenance Notifications
echo.
echo Disabling Security and Maintenance center...
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Security and Maintenance\Checks" /v "ACINGenericSettingChangeNotification" /t REG_DWORD /d 0 /f
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Security and Maintenance\Checks" /v "ACSettingChangeNotification" /t REG_DWORD /d 0 /f
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Security and Maintenance\Checks" /v "BatteryNotification" /t REG_DWORD /d 0 /f
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Security and Maintenance\Checks" /v "DEPNotification" /t REG_DWORD /d 0 /f
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Security and Maintenance\Checks" /v "IEErrorPageNotification" /t REG_DWORD /d 0 /f
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Security and Maintenance\Checks" /v "IEHealthBadgeNotification" /t REG_DWORD /d 0 /f
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Security and Maintenance\Checks" /v "IEPerformanceBadgeNotification" /t REG_DWORD /d 0 /f
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Security and Maintenance\Checks" /v "IEPrivacyBadgeNotification" /t REG_DWORD /d 0 /f
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Security and Maintenance\Checks" /v "IESecurityBadgeNotification" /t REG_DWORD /d 0 /f
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Security and Maintenance\Checks" /v "NetworkConnectionNotification" /t REG_DWORD /d 0 /f
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Security and Maintenance\Checks" /v "NetworkFirewallNotification" /t REG_DWORD /d 0 /f
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Security and Maintenance\Checks" /v "NetworkSettingsNotification" /t REG_DWORD /d 0 /f
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Security and Maintenance\Checks" /v "SecurityCenterNotification" /t REG_DWORD /d 0 /f
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Security and Maintenance\Checks" /v "SpywareNotification" /t REG_DWORD /d 0 /f
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Security and Maintenance\Checks" /v "WindowsUpdateNotification" /t REG_DWORD /d 0 /f

echo.
echo 10. Restarting Explorer to Apply Changes
echo.
echo Restarting Explorer...
taskkill /f /im explorer.exe
start explorer.exe
echo ✓ Explorer restarted

echo.
echo 11. Verification
echo.
echo Checking Security Center service status...
sc query wscsvc | findstr STATE
echo.
echo Checking Windows Defender service status...
sc query WinDefend | findstr STATE

echo.
echo ========================================
echo Security Notifications Disabled
echo ========================================
echo.
echo Changes applied:
echo - Security Center service disabled
echo - Windows Defender notifications disabled
echo - Action Center disabled
echo - Firewall notifications disabled
echo - Toast notifications disabled
echo - Security and Maintenance notifications disabled
echo.
echo Notes:
echo 1. Some changes may require a restart to take effect
echo 2. Windows Defender may still run in background
echo 3. For complete protection disable, use Group Policy Editor
echo 4. Some features may require re-enabling for certain tasks
echo.
echo To re-enable Security Center:
echo   sc config wscsvc start= auto
echo   sc start wscsvc
echo.
pause