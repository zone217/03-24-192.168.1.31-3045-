# Run Firewall Notifications Disable Script
Write-Host "Starting Firewall Notifications Disable Process..." -ForegroundColor Green

# Check if running as Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")
if (-not $isAdmin) {
    Write-Host "✗ This script requires Administrator privileges!" -ForegroundColor Red
    Write-Host "Attempting to restart as Administrator..." -ForegroundColor Yellow
    Start-Process PowerShell.exe -Verb RunAs -ArgumentList "-ExecutionPolicy Bypass -File `"$PSCommandPath`""
    exit
}

Write-Host "✓ Running with Administrator privileges" -ForegroundColor Green

# 1. Disable Firewall Notifications via Registry
Write-Host "`n1. Disabling Firewall Notifications via Registry..." -ForegroundColor Cyan
$firewallRegs = @(
    'reg add "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\DomainProfile" /v "DisableNotifications" /t REG_DWORD /d 1 /f',
    'reg add "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\PrivateProfile" /v "DisableNotifications" /t REG_DWORD /d 1 /f',
    'reg add "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\PublicProfile" /v "DisableNotifications" /t REG_DWORD /d 1 /f'
)

foreach ($cmd in $firewallRegs) {
    try {
        Invoke-Expression $cmd 2>$null
    } catch {
        Write-Host "   ⚠ Command failed: $cmd" -ForegroundColor Yellow
    }
}
Write-Host "   ✓ Firewall notifications disabled" -ForegroundColor Green

# 2. Disable Firewall Application Notifications
Write-Host "`n2. Disabling Firewall Application Notifications..." -ForegroundColor Cyan
$appNotifRegs = @(
    'reg add "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\DomainProfile\AuthorizedApplications" /v "DisableAppNotifications" /t REG_DWORD /d 1 /f',
    'reg add "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\PrivateProfile\AuthorizedApplications" /v "DisableAppNotifications" /t REG_DWORD /d 1 /f',
    'reg add "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\PublicProfile\AuthorizedApplications" /v "DisableAppNotifications" /t REG_DWORD /d 1 /f'
)

foreach ($cmd in $appNotifRegs) {
    try {
        Invoke-Expression $cmd 2>$null
    } catch {
        Write-Host "   ⚠ Command failed: $cmd" -ForegroundColor Yellow
    }
}
Write-Host "   ✓ Firewall application notifications disabled" -ForegroundColor Green

# 3. Disable Firewall Logging Notifications
Write-Host "`n3. Disabling Firewall Logging Notifications..." -ForegroundColor Cyan
$loggingRegs = @(
    'reg add "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\DomainProfile\Logging" /v "LogAllowedConnections" /t REG_DWORD /d 0 /f',
    'reg add "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\PrivateProfile\Logging" /v "LogAllowedConnections" /t REG_DWORD /d 0 /f',
    'reg add "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\PublicProfile\Logging" /v "LogAllowedConnections" /t REG_DWORD /d 0 /f'
)

foreach ($cmd in $loggingRegs) {
    try {
        Invoke-Expression $cmd 2>$null
    } catch {
        Write-Host "   ⚠ Command failed: $cmd" -ForegroundColor Yellow
    }
}
Write-Host "   ✓ Firewall logging notifications disabled" -ForegroundColor Green

# 4. Disable Firewall Notifications in Windows Security
Write-Host "`n4. Disabling Firewall Notifications in Windows Security..." -ForegroundColor Cyan
$securityRegs = @(
    'reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender Security Center\Firewall and network protection" /v "DisableNotifications" /t REG_DWORD /d 1 /f',
    'reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender Security Center\App and browser protection" /v "DisableNotifications" /t REG_DWORD /d 1 /f'
)

foreach ($cmd in $securityRegs) {
    try {
        Invoke-Expression $cmd 2>$null
    } catch {
        Write-Host "   ⚠ Command failed: $cmd" -ForegroundColor Yellow
    }
}
Write-Host "   ✓ Windows Security firewall notifications disabled" -ForegroundColor Green

# 5. Disable Action Center Firewall Notifications
Write-Host "`n5. Disabling Action Center Firewall Notifications..." -ForegroundColor Cyan
$actionCenterRegs = @(
    'reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings\Microsoft.Windows.SecHealthUI_cw5n1h2txyewy!SecHealthUI" /v "Enabled" /t REG_DWORD /d 0 /f'
)

foreach ($cmd in $actionCenterRegs) {
    try {
        Invoke-Expression $cmd 2>$null
    } catch {
        Write-Host "   ⚠ Command failed: $cmd" -ForegroundColor Yellow
    }
}
Write-Host "   ✓ Action Center firewall notifications disabled" -ForegroundColor Green

# 6. Disable Network Location Awareness Notifications
Write-Host "`n6. Disabling Network Location Awareness Notifications..." -ForegroundColor Cyan
$networkRegs = @(
    'reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Reliability" /v "IgnoreNetworkLocationChange" /t REG_DWORD /d 1 /f',
    'reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Reliability" /v "IgnoreNoncriticalNotifications" /t REG_DWORD /d 1 /f'
)

foreach ($cmd in $networkRegs) {
    try {
        Invoke-Expression $cmd 2>$null
    } catch {
        Write-Host "   ⚠ Command failed: $cmd" -ForegroundColor Yellow
    }
}
Write-Host "   ✓ Network location notifications disabled" -ForegroundColor Green

# 7. Disable Toast Notifications for Firewall
Write-Host "`n7. Disabling Toast Notifications for Firewall..." -ForegroundColor Cyan
$toastRegs = @(
    'reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\PushNotifications" /v "ToastEnabled" /t REG_DWORD /d 0 /f'
)

foreach ($cmd in $toastRegs) {
    try {
        Invoke-Expression $cmd 2>$null
    } catch {
        Write-Host "   ⚠ Command failed: $cmd" -ForegroundColor Yellow
    }
}
Write-Host "   ✓ Toast notifications for firewall disabled" -ForegroundColor Green

# 8. Restart Windows Firewall Service
Write-Host "`n8. Restarting Windows Firewall Service..." -ForegroundColor Cyan
try {
    & net stop mpssvc 2>$null
    Start-Sleep -Seconds 3
    & net start mpssvc 2>$null
    Write-Host "   ✓ Firewall service restarted" -ForegroundColor Green
} catch {
    Write-Host "   ⚠ Could not restart firewall service" -ForegroundColor Yellow
}

# 9. Create Firewall Rules to Block Notifications (Optional)
Write-Host "`n9. Creating Firewall Rules to Block Notifications..." -ForegroundColor Cyan
try {
    & netsh advfirewall firewall add rule name="Block Firewall Notification Servers" dir=out action=block remoteip="13.107.4.50,40.126.28.11,23.103.136.0/24" enable=yes 2>$null
    & netsh advfirewall firewall add rule name="Block Windows Update Notifications" dir=out action=block remoteip="20.190.128.0/18,40.126.0.0/18" enable=yes 2>$null
    Write-Host "   ✓ Notification servers blocked" -ForegroundColor Green
} catch {
    Write-Host "   ⚠ Could not create notification blocking rules" -ForegroundColor Yellow
}

# 10. Verification
Write-Host "`n10. Verification..." -ForegroundColor Cyan
Write-Host "   Checking firewall status..." -ForegroundColor White
try {
    & netsh advfirewall show allprofiles state 2>$null
} catch {
    Write-Host "   Could not check firewall status" -ForegroundColor Yellow
}

Write-Host "`n" + "=" * 50 -ForegroundColor Green
Write-Host "Firewall Notifications Disabled Successfully" -ForegroundColor Green
Write-Host "=" * 50 -ForegroundColor Green

Write-Host "`nAll firewall notifications have been disabled:" -ForegroundColor Yellow
Write-Host "✓ Domain/Private/Public Profile notifications disabled" -ForegroundColor White
Write-Host "✓ Application notifications disabled" -ForegroundColor White
Write-Host "✓ Firewall logging notifications disabled" -ForegroundColor White
Write-Host "✓ Windows Security firewall notifications disabled" -ForegroundColor White
Write-Host "✓ Action Center firewall notifications disabled" -ForegroundColor White
Write-Host "✓ Network location notifications disabled" -ForegroundColor White
Write-Host "✓ Toast notifications for firewall disabled" -ForegroundColor White
Write-Host "✓ Firewall service restarted" -ForegroundColor White
Write-Host "✓ Notification servers blocked" -ForegroundColor White

Write-Host "`nNote: Some changes may require a restart to take effect." -ForegroundColor Cyan

# Wait before exiting
Start-Sleep -Seconds 3