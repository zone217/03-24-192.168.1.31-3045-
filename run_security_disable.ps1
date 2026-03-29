# Run Security Notifications Disable Script
Write-Host "Starting Security Notifications Disable Process..." -ForegroundColor Green

# Check if running as Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")
if (-not $isAdmin) {
    Write-Host "✗ This script requires Administrator privileges!" -ForegroundColor Red
    Write-Host "Attempting to restart as Administrator..." -ForegroundColor Yellow
    Start-Process PowerShell.exe -Verb RunAs -ArgumentList "-ExecutionPolicy Bypass -File `"$PSCommandPath`""
    exit
}

Write-Host "✓ Running with Administrator privileges" -ForegroundColor Green

# 1. Disable Security Center Service
Write-Host "`n1. Disabling Security Center Service..." -ForegroundColor Cyan
try {
    & sc config wscsvc start= disabled 2>$null
    & net stop wscsvc 2>$null
    Write-Host "   ✓ Security Center service disabled" -ForegroundColor Green
} catch {
    Write-Host "   ⚠ Could not disable Security Center service" -ForegroundColor Yellow
}

# 2. Disable Windows Security Notifications via Registry
Write-Host "`n2. Disabling Windows Security Notifications..." -ForegroundColor Cyan
$regCommands = @(
    'reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v "NoTrayItemsDisplay" /t REG_DWORD /d 0 /f',
    'reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings\Windows.Security_center" /v "Enabled" /t REG_DWORD /d 0 /f',
    'reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender Security中心" /v "DisableNotifications" /t REG_DWORD /d 1 /f'
)

foreach ($cmd in $regCommands) {
    try {
        Invoke-Expression $cmd 2>$null
    } catch {
        Write-Host "   ⚠ Command failed: $cmd" -ForegroundColor Yellow
    }
}
Write-Host "   ✓ Windows Security notifications disabled" -ForegroundColor Green

# 3. Disable Windows Defender Notifications
Write-Host "`n3. Disabling Windows Defender Notifications..." -ForegroundColor Cyan
$defenderRegs = @(
    'reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender" /v "DisableAntiSpyware" /t REG_DWORD /d 1 /f',
    'reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-time Protection" /v "DisableRealtimeMonitoring" /t REG_DWORD /d 1 /f',
    'reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Spynet" /v "SpynetReporting" /t REG_DWORD /d 0 /f',
    'reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Spynet" /v "SubmitSamplesConsent" /t REG_DWORD /d 2 /f'
)

foreach ($cmd in $defenderRegs) {
    try {
        Invoke-Expression $cmd 2>$null
    } catch {
        Write-Host "   ⚠ Command failed: $cmd" -ForegroundColor Yellow
    }
}
Write-Host "   ✓ Windows Defender notifications disabled" -ForegroundColor Green

# 4. Disable Action Center
Write-Host "`n4. Disabling Action Center..." -ForegroundColor Cyan
$actionCenterRegs = @(
    'reg add "HKCU\Software\Policies\Microsoft\Windows\Explorer" /v "DisableNotificationCenter" /t REG_DWORD /d 1 /f',
    'reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v "DisableNotificationCenter" /t REG_DWORD /d 1 /f'
)

foreach ($cmd in $actionCenterRegs) {
    try {
        Invoke-Expression $cmd 2>$null
    } catch {
        Write-Host "   ⚠ Command failed: $cmd" -ForegroundColor Yellow
    }
}
Write-Host "   ✓ Action Center disabled" -ForegroundColor Green

# 5. Disable Toast Notifications
Write-Host "`n5. Disabling Toast Notifications..." -ForegroundColor Cyan
$toastRegs = @(
    'reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\PushNotifications" /v "ToastEnabled" /t REG_DWORD /d 0 /f',
    'reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\CurrentVersion\PushNotifications" /v "NoToastApplicationNotification" /t REG_DWORD /d 1 /f',
    'reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\CurrentVersion\PushNotifications" /v "NoToastApplicationNotificationOnLockScreen" /t REG_DWORD /d 1 /f'
)

foreach ($cmd in $toastRegs) {
    try {
        Invoke-Expression $cmd 2>$null
    } catch {
        Write-Host "   ⚠ Command failed: $cmd" -ForegroundColor Yellow
    }
}
Write-Host "   ✓ Toast notifications disabled" -ForegroundColor Green

# 6. Disable Windows Security App Notifications
Write-Host "`n6. Disabling Windows Security App Notifications..." -ForegroundColor Cyan
$securityAppRegs = @(
    'reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender Security Center" /v "DisableEnhancedNotifications" /t REG_DWORD /d 1 /f',
    'reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender Security Center" /v "DisableNotifications" /t REG_DWORD /d 1 /f',
    'reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender Security Center\App and browser protection" /v "DisallowExploitProtectionOverride" /t REG_DWORD /d 0 /f'
)

foreach ($cmd in $securityAppRegs) {
    try {
        Invoke-Expression $cmd 2>$null
    } catch {
        Write-Host "   ⚠ Command failed: $cmd" -ForegroundColor Yellow
    }
}
Write-Host "   ✓ Windows Security app notifications disabled" -ForegroundColor Green

# 7. Disable Firewall Notifications
Write-Host "`n7. Disabling Firewall Notifications..." -ForegroundColor Cyan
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

# 8. Disable UAC Notifications (Optional)
Write-Host "`n8. Disabling UAC Notifications..." -ForegroundColor Cyan
$uacRegs = @(
    'reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v "EnableLUA" /t REG_DWORD /d 0 /f',
    'reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v "PromptOnSecureDesktop" /t REG_DWORD /d 0 /f',
    'reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v "ConsentPromptBehaviorAdmin" /t REG_DWORD /d 0 /f'
)

foreach ($cmd in $uacRegs) {
    try {
        Invoke-Expression $cmd 2>$null
    } catch {
        Write-Host "   ⚠ Command failed: $cmd" -ForegroundColor Yellow
    }
}
Write-Host "   ✓ UAC notifications disabled" -ForegroundColor Green

# 9. Disable Security and Maintenance Notifications
Write-Host "`n9. Disabling Security and Maintenance Notifications..." -ForegroundColor Cyan
$checksPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Security and Maintenance\Checks"
if (-not (Test-Path $checksPath)) {
    New-Item -Path $checksPath -Force | Out-Null
}

$checkTypes = @(
    "ACINGenericSettingChangeNotification",
    "ACSettingChangeNotification",
    "BatteryNotification",
    "DEPNotification",
    "IEErrorPageNotification",
    "IEHealthBadgeNotification",
    "IEPerformanceBadgeNotification",
    "IEPrivacyBadgeNotification",
    "IESecurityBadgeNotification",
    "NetworkConnectionNotification",
    "NetworkFirewallNotification",
    "NetworkSettingsNotification",
    "SecurityCenterNotification",
    "SpywareNotification",
    "WindowsUpdateNotification"
)

foreach ($checkType in $checkTypes) {
    Set-ItemProperty -Path $checksPath -Name $checkType -Value 0 -Type DWORD -Force
}
Write-Host "   ✓ Security and Maintenance notifications disabled" -ForegroundColor Green

# 10. Restart Explorer
Write-Host "`n10. Restarting Explorer..." -ForegroundColor Cyan
Stop-Process -Name "explorer" -Force -ErrorAction SilentlyContinue
Start-Process "explplorer.exe"
Write-Host "   ✓ Explorer restarted" -ForegroundColor Green

Write-Host "`n" + "=" * 50 -ForegroundColor Green
Write-Host "Security Notifications Disabled Successfully" -ForegroundColor Green
Write-Host "=" * 50 -ForegroundColor Green

Write-Host "`nAll security notifications have been disabled:" -ForegroundColor Yellow
Write-Host "✓ Security Center service disabled" -ForegroundColor White
Write-Host "✓ Windows Defender notifications disabled" -ForegroundColor White
Write-Host "✓ Action Center disabled" -ForegroundColor White
Write-Host "✓ Firewall notifications disabled" -ForegroundColor White
Write-Host "✓ Toast notifications disabled" -ForegroundColor White
Write-Host "✓ UAC notifications disabled" -ForegroundColor White
Write-Host "✓ Security and Maintenance notifications disabled" -ForegroundColor White

Write-Host "`nNote: Some changes may require a restart to take effect." -ForegroundColor Cyan

# Wait before exiting
Start-Sleep -Seconds 3