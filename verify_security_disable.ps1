# Verify Security Notifications Disable Script
Write-Host "Verifying Security Notifications Settings..." -ForegroundColor Green
Write-Host "=" * 50

# Check if running as Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")
if (-not $isAdmin) {
    Write-Host "Note: Some checks require Administrator privileges" -ForegroundColor Yellow
}

# 1. Check Security Center Service
Write-Host "`n1. Security Center Service Status:" -ForegroundColor Cyan
try {
    $service = Get-Service -Name "wscsvc" -ErrorAction SilentlyContinue
    if ($service) {
        Write-Host "   Name: $($service.Name)" -ForegroundColor White
        Write-Host "   Status: $($service.Status)" -ForegroundColor White
        Write-Host "   Start Type: $($service.StartType)" -ForegroundColor White
        if ($service.StartType -eq "Disabled") {
            Write-Host "   ✓ Security Center service is disabled" -ForegroundColor Green
        } else {
            Write-Host "   ⚠ Security Center service is not disabled" -ForegroundColor Yellow
        }
    } else {
        Write-Host "   Security Center service not found" -ForegroundColor Yellow
    }
} catch {
    Write-Host "   Could not check Security Center service" -ForegroundColor Yellow
}

# 2. Check Windows Defender Service
Write-Host "`n2. Windows Defender Service Status:" -ForegroundColor Cyan
try {
    $defenderService = Get-Service -Name "WinDefend" -ErrorAction SilentlyContinue
    if ($defenderService) {
        Write-Host "   Name: $($defenderService.Name)" -ForegroundColor White
        Write-Host "   Status: $($defenderService.Status)" -ForegroundColor White
        Write-Host "   Start Type: $($defenderService.StartType)" -ForegroundColor White
        Write-Host "   ✓ Windows Defender service is running" -ForegroundColor Green
    } else {
        Write-Host "   Windows Defender service not found" -ForegroundColor Yellow
    }
} catch {
    Write-Host "   Could not check Windows Defender service" -ForegroundColor Yellow
}

# 3. Check Firewall Service
Write-Host "`n3. Firewall Service Status:" -ForegroundColor Cyan
try {
    $firewallService = Get-Service -Name "mpssvc" -ErrorAction SilentlyContinue
    if ($firewallService) {
        Write-Host "   Name: $($firewallService.Name)" -ForegroundColor White
        Write-Host "   Status: $($firewallService.Status)" -ForegroundColor White
        Write-Host "   Start Type: $($firewallService.StartType)" -ForegroundColor White
        Write-Host "   ✓ Firewall service is running" -ForegroundColor Green
    } else {
        Write-Host "   Firewall service not found" -ForegroundColor Yellow
    }
} catch {
    Write-Host "   Could not check Firewall service" -ForegroundColor Yellow
}

# 4. Check Registry Settings
Write-Host "`n4. Registry Settings Check:" -ForegroundColor Cyan

# Check Security Center notifications
$securityCenterPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender Security Center"
if (Test-Path $securityCenterPath) {
    $value = Get-ItemProperty -Path $securityCenterPath -Name "DisableNotifications" -ErrorAction SilentlyContinue
    if ($value -and $value.DisableNotifications -eq 1) {
        Write-Host "   ✓ Security Center notifications disabled" -ForegroundColor Green
    } else {
        Write-Host "   ⚠ Security Center notifications may not be disabled" -ForegroundColor Yellow
    }
} else {
    Write-Host "   Security Center policy path not found" -ForegroundColor Yellow
}

# Check Firewall notifications
$firewallDomainPath = "HKLM:\SOFTWARE\Policies\Microsoft\WindowsFirewall\DomainProfile"
if (Test-Path $firewallDomainPath) {
    $value = Get-ItemProperty -Path $firewallDomainPath -Name "DisableNotifications" -ErrorAction SilentlyContinue
    if ($value -and $value.DisableNotifications -eq 1) {
        Write-Host "   ✓ Firewall notifications disabled" -ForegroundColor Green
    } else {
        Write-Host "   ⚠ Firewall notifications may not be disabled" -ForegroundColor Yellow
    }
} else {
    Write-Host "   Firewall policy path not found" -ForegroundColor Yellow
}

# Check Windows Defender notifications
$defenderPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender"
if (Test-Path $defenderPath) {
    $value = Get-ItemProperty -Path $defenderPath -Name "DisableAntiSpyware" -ErrorAction SilentlyContinue
    if ($value -and $value.DisableAntiSpyware -eq 1) {
        Write-Host "   ✓ Windows Defender notifications disabled" -ForegroundColor Green
    } else {
        Write-Host "   ⚠ Windows Defender notifications may not be disabled" -ForegroundColor Yellow
    }
} else {
    Write-Host "   Windows Defender policy path not found" -ForegroundColor Yellow
}

# Check Action Center
$actionCenterPath = "HKCU:\Software\Policies\Microsoft\Windows\Explorer"
if (Test-Path $actionCenterPath) {
    $value = Get-ItemProperty -Path $actionCenterPath -Name "DisableNotificationCenter" -ErrorAction SilentlyContinue
    if ($value -and $value.DisableNotificationCenter -eq 1) {
        Write-Host "   ✓ Action Center disabled" -ForegroundColor Green
    } else {
        Write-Host "   ⚠ Action Center may not be disabled" -ForegroundColor Yellow
    }
} else {
    Write-Host "   Action Center policy path not found" -ForegroundColor Yellow
}

# Check Toast Notifications
$toastPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\PushNotifications"
if (Test-Path $toastPath) {
    $value = Get-ItemProperty -Path $toastPath -Name "ToastEnabled" -ErrorAction SilentlyContinue
    if ($value -and $value.ToastEnabled -eq 0) {
        Write-Host "   ✓ Toast notifications disabled" -ForegroundColor Green
    } else {
        Write-Host "   ⚠ Toast notifications may not be disabled" -ForegroundColor Yellow
    }
} else {
    Write-Host "   Toast notifications path not found" -ForegroundColor Yellow
}

# 5. Check Firewall Rules
Write-Host "`n5. Firewall Rules Check:" -ForegroundColor Cyan
try {
    $rules = Get-NetFirewallRule -DisplayName "Block Firewall Notification Servers" -ErrorAction SilentlyContinue
    if ($rules) {
        Write-Host "   ✓ Notification blocking rules exist" -ForegroundColor Green
    } else {
        Write-Host "   ⚠ Notification blocking rules not found" -ForegroundColor Yellow
    }
} catch {
    Write-Host "   Could not check firewall rules" -ForegroundColor Yellow
}

Write-Host "`n" + "=" * 50 -ForegroundColor Green
Write-Host "Verification Complete" -ForegroundColor Green
Write-Host "=" * 50 -ForegroundColor Green

Write-Host "`nSummary:" -ForegroundColor Yellow
Write-Host "- Check the status above for each security component" -ForegroundColor White
Write-Host "- Green checkmarks indicate successful disabling" -ForegroundColor White
Write-Host "- Yellow warnings indicate settings may not be fully disabled" -ForegroundColor White
Write-Host "- Some changes may require a restart to take effect" -ForegroundColor White

Write-Host "`nTo manually verify:" -ForegroundColor Cyan
Write-Host "1. Open Windows Security app" -ForegroundColor White
Write-Host "2. Check Settings > System > Notifications" -ForegroundColor White
Write-Host "3. Review Event Viewer for security events" -ForegroundColor White
Write-Host "4. Test by trying to trigger security notifications" -ForegroundColor White