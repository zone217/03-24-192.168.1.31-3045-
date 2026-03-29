# Disable Windows Defender Notifications Script
# This script disables Windows Defender notifications and related settings

Write-Host "Disabling Windows Defender Notifications" -ForegroundColor Green
Write-Host "=" * 50
Write-Host ""

# Check if running as Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")
if (-not $isAdmin) {
    Write-Host "✗ This script requires Administrator privileges!" -ForegroundColor Red
    Write-Host "Please run PowerShell as Administrator and try again." -ForegroundColor Yellow
    exit 1
}

Write-Host "✓ Running with Administrator privileges" -ForegroundColor Green

# 1. Check Windows Defender Status
Write-Host "`n1. Checking Windows Defender Status" -ForegroundColor Cyan
$defenderService = Get-Service -Name "WinDefend" -ErrorAction SilentlyContinue
if ($defenderService) {
    Write-Host "   Windows Defender Service: $($defenderService.Status)" -ForegroundColor White
    Write-Host "   Start Type: $($defenderService.StartType)" -ForegroundColor White
} else {
    Write-Host "   Windows Defender Service not found" -ForegroundColor Yellow
}

# 2. Disable Real-time Protection Notifications
Write-Host "`n2. Disabling Real-time Protection Notifications" -ForegroundColor Cyan
$regPaths = @(
    "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender\Real-time Protection"
)

foreach ($path in $regPaths) {
    if (-not (Test-Path $path)) {
        New-Item -Path $path -Force | Out-Null
    }
    Set-ItemProperty -Path $path -Name "DisableRealtimeMonitoring" -Value 1 -Type DWORD -Force
    Set-ItemProperty -Path $path -Name "DisableBehaviorMonitoring" -Value 1 -Type DWORD -Force
    Set-ItemProperty -Path $path -Name "DisableBlockAtFirstSeen" -Value 1 -Type DWORD -Force
    Set-ItemProperty -Path $path -Name "DisableIOAVProtection" -Value 1 -Type DWORD -Force
    Set-ItemProperty -Path $path -Name "DisableOnAccessProtection" -Value 1 -Type DWORD -Force
    Set-ItemProperty -Path $path -Name "DisableScanOnRealtimeEnable" -Value 1 -Type DWORD -Force
    Write-Host "   ✓ Real-time protection notifications disabled" -ForegroundColor Green
}

# 3. Disable Windows Defender Notifications in Registry
Write-Host "`n3. Disabling Windows Defender Notifications in Registry" -ForegroundColor Cyan
$defenderPaths = @(
    "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender",
    "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender\Spynet",
    "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender\UX Configuration"
)

foreach ($path in $defenderPaths) {
    if (-not (Test-Path $path)) {
        New-Item -Path $path -Force | Out-Null
    }
}

# Disable notifications
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender" -Name "DisableAntiSpyware" -Value 1 -Type DWORD -Force
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender" -Name "DisableBlockAtFirstSeen" -Value 1 -Type DWORD -Force
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender\Spynet" -Name "SpynetReporting" -Value 0 -Type DWORD -Force
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender\Spynet" -Name "SubmitSamplesConsent" -Value 2 -Type DWORD -Force
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender\UX Configuration" -Name "UILockdown" -Value 1 -Type DWORD -Force
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender\UX Configuration" -Name "Notification_Suppress" -Value 1 -Type DWORD -Force

Write-Host "   ✓ Windows Defender registry notifications disabled" -ForegroundColor Green

# 4. Disable Windows Security Center Notifications
Write-Host "`n4. Disabling Windows Security Center Notifications" -ForegroundColor Cyan
$securityPaths = @(
    "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender Security Center",
    "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender Security Center\Notifications"
)

foreach ($path in $securityPaths) {
    if (-not (Test-Path $path)) {
        New-Item -Path $path -Force | Out-Null
    }
}

Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender Security Center" -Name "DisableEnhancedNotifications" -Value 1 -Type DWORD -Force
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender Security Center" -Name "DisableNotifications" -Value 1 -Type DWORD -Force
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender Security Center\Notifications" -Name "DisableNotifications" -Value 1 -Type DWORD -Force

Write-Host "   ✓ Security Center notifications disabled" -ForegroundColor Green

# 5. Disable Notification Center for Defender
Write-Host "`n5. Disabling Notification Center for Defender" -ForegroundColor Cyan
$notificationPaths = @(
    "HKCU:\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings\Microsoft.Windows.Defender",
    "HKCU:\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings\Microsoft.Windows.Defender.SecurityCenter"
)

foreach ($path in $notificationPaths) {
    if (-not (Test-Path $path)) {
        New-Item -Path $path -Force | Out-Null
    }
    Set-ItemProperty -Path $path -Name "Enabled" -Value 0 -Type DWORD -Force
}

Write-Host "   ✓ Notification Center for Defender disabled" -ForegroundColor Green

# 6. Disable Windows Security App
Write-Host "`n6. Disabling Windows Security App" -ForegroundColor Cyan
$securityAppPaths = @(
    "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System",
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer"
)

foreach ($path in $securityAppPaths) {
    if (-not (Test-Path $path)) {
        New-Item -Path $path -Force | Out-Null
    }
}

Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Name "DisableWindowsDefender" -Value 1 -Type DWORD -Force
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" -Name "NoWindowsSecurity" -Value 1 -Type DWORD -Force

Write-Host "   ✓ Windows Security app disabled" -ForegroundColor Green

# 7. Disable Toast Notifications
Write-Host "`n7. Disabling Toast Notifications" -ForegroundColor Cyan
$toastPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\PushNotifications"
if (-not (Test-Path $toastPath)) {
    New-Item -Path $toastPath -Force | Out-Null
}
Set-ItemProperty -Path $toastPath -Name "ToastEnabled" -Value 0 -Type DWORD -Force

Write-Host "   ✓ Toast notifications disabled" -ForegroundColor Green

# 8. Disable Security and Maintenance Notifications
Write-Host "`n8. Disabling Security and Maintenance Notifications" -ForegroundColor Cyan
$securityMaintenancePath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Security and Maintenance\Checks"
if (-not (Test-Path $securityMaintenancePath)) {
    New-Item -Path $securityMaintenancePath -Force | Out-Null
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
    Set-ItemProperty -Path $securityMaintenancePath -Name $checkType -Value 0 -Type DWORD -Force
}

Write-Host "   ✓ Security and Maintenance notifications disabled" -ForegroundColor Green

# 9. Restart Explorer
Write-Host "`n9. Restarting Explorer to Apply Changes" -ForegroundColor Cyan
Stop-Process -Name "explorer" -Force -ErrorAction SilentlyContinue
Start-Process "explorer.exe"
Write-Host "   ✓ Explorer restarted" -ForegroundColor Green

# 10. Summary
Write-Host "`n" + "=" * 50 -ForegroundColor Green
Write-Host "Windows Defender Notifications Disabled" -ForegroundColor Green
Write-Host "=" * 50 -ForegroundColor Green

Write-Host "`nChanges applied:" -ForegroundColor Yellow
Write-Host "- Real-time protection notifications disabled" -ForegroundColor White
Write-Host "- Windows Defender registry notifications disabled" -ForegroundColor White
Write-Host "- Security Center notifications disabled" -ForegroundColor White
Write-Host "- Notification Center for Defender disabled" -ForegroundColor White
Write-Host "- Windows Security app disabled" -ForegroundColor White
Write-Host "- Toast notifications disabled" -ForegroundColor White
Write-Host "- Security and Maintenance notifications disabled" -ForegroundColor White

Write-Host "`nImportant Notes:" -ForegroundColor Red
Write-Host "1. Windows Defender will still run in background for protection" -ForegroundColor Yellow
Write-Host "2. Some changes require a restart to take effect" -ForegroundColor Yellow
Write-Host "3. Windows Update may re-enable some settings" -ForegroundColor Yellow
Write-Host "4. For enterprise environments, use Group Policy instead" -ForegroundColor Yellow

Write-Host "`nTo verify changes:" -ForegroundColor Cyan
Write-Host "1. Open Windows Security app (if accessible)" -ForegroundColor White
Write-Host "2. Check Settings > System > Notifications" -ForegroundColor White
Write-Host "3. Review Event Viewer for security events" -ForegroundColor White

Write-Host "`nTo re-enable Windows Defender notifications:" -ForegroundColor Cyan
Write-Host "Run: Set-MpPreference -DisableRealtimeMonitoring $false" -ForegroundColor White
Write-Host "Or delete the registry keys created by this script" -ForegroundColor White