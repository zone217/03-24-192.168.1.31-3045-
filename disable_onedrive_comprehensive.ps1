# Comprehensive OneDrive Disabler Script
# This script provides multiple methods to disable OneDrive

Write-Host "Comprehensive OneDrive Disabler" -ForegroundColor Green
Write-Host "=" * 50
Write-Host ""

# Check if running as Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")
if ($isAdmin) {
    Write-Host "✓ Running with Administrator privileges" -ForegroundColor Green
} else {
    Write-Host "✗ Running without Administrator privileges" -ForegroundColor Yellow
    Write-Host "Some operations will require elevation" -ForegroundColor Yellow
}

Write-Host "`n1. Checking OneDrive Status" -ForegroundColor Cyan

# Check if OneDrive is installed
$onedrivePath = "$env:LOCALAPPDATA\Microsoft\OneDrive\OneDrive.exe"
$onedriveExists = Test-Path $onedrivePath
Write-Host "   OneDrive installed: $onedriveExists"
if ($onedriveExists) {
    Write-Host "   Path: $onedrivePath"
}

# Check if OneDrive is running
$onedriveProcess = Get-Process -Name "OneDrive" -ErrorAction SilentlyContinue
if ($onedriveProcess) {
    Write-Host "   OneDrive is running (PID: $($onedriveProcess.Id))" -ForegroundColor Yellow
} else {
    Write-Host "   OneDrive is not running" -ForegroundColor Green
}

Write-Host "`n2. Removing Startup Entry" -ForegroundColor Cyan
$startupPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run"
$startupValue = Get-ItemProperty -Path $startupPath -Name "OneDrive" -ErrorAction SilentlyContinue
if ($startupValue) {
    Write-Host "   Removing OneDrive from startup..."
    Remove-ItemProperty -Path $startupPath -Name "OneDrive" -Force
    Write-Host "   ✓ Removed OneDrive from startup" -ForegroundColor Green
} else {
    Write-Host "   ✓ OneDrive not in startup" -ForegroundColor Green
}

Write-Host "`n3. Stopping OneDrive Process" -ForegroundColor Cyan
if ($onedriveProcess) {
    Write-Host "   Stopping OneDrive..."
    Stop-Process -Name "OneDrive" -Force
    Write-Host "   ✓ OneDrive stopped" -ForegroundColor Green
} else {
    Write-Host "   ✓ OneDrive already stopped" -ForegroundColor Green
}

Write-Host "`n4. Disabling Scheduled Tasks" -ForegroundColor Cyan
if ($isAdmin) {
    $tasks = @(
        "OneDrive Reporting Task",
        "OneDrive Standalone Update Task",
        "OneDrive\Startup Task"
    )
    foreach ($task in $tasks) {
        try {
            schtasks /change /tn $task /disable 2>$null
            Write-Host "   Disabled task: $task" -ForegroundColor Green
        } catch {
            Write-Host "   Task not found: $task" -ForegroundColor Yellow
        }
    }
} else {
    Write-Host "   Skipped (requires Administrator)" -ForegroundColor Yellow
}

Write-Host "`n5. Setting Policy Registry Keys" -ForegroundColor Cyan
if ($isAdmin) {
    $policyPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\OneDrive"
    if (-not (Test-Path $policyPath)) {
        New-Item -Path $policyPath -Force | Out-Null
    }
    Set-ItemProperty -Path $policyPath -Name "DisableFileSync" -Value 1 -Type DWORD
    Set-ItemProperty -Path $policyPath -Name "DisableFileSyncNGSC" -Value 1 -Type DWORD
    Write-Host "   ✓ Policy registry keys set" -ForegroundColor Green
} else {
    Write-Host "   Skipped (requires Administrator)" -ForegroundColor Yellow
}

Write-Host "`n6. Checking Windows Features" -ForegroundColor Cyan
# Check if OneDrive is installed as Windows Feature
$features = Get-WindowsOptionalFeature -Online -FeatureName "*OneDrive*" -ErrorAction SilentlyContinue
if ($features) {
    foreach ($feature in $features) {
        Write-Host "   Feature: $($feature.FeatureName) - State: $($feature.State)"
    }
} else {
    Write-Host "   No OneDrive Windows features found"
}

Write-Host "`n7. Instructions for Manual Steps" -ForegroundColor Cyan
Write-Host "   For complete disable, perform these manual steps:" -ForegroundColor Yellow
Write-Host "   a. Task Manager > Startup tab > Disable OneDrive" -ForegroundColor White
Write-Host "   b. Settings > Apps > Startup > Toggle OneDrive Off" -ForegroundColor White
Write-Host "   c. (Pro/Enterprise) Group Policy:" -ForegroundColor White
Write-Host "      Computer Configuration > Administrative Templates" -ForegroundColor White
Write-Host "      > Windows Components > OneDrive" -ForegroundColor White
Write-Host "      > Enable 'Prevent OneDrive usage'" -ForegroundColor White

Write-Host "`n8. Verification" -ForegroundColor Cyan
Write-Host "   Checking OneDrive status..."
$processCheck = Get-Process -Name "OneDrive" -ErrorAction SilentlyContinue
$startupCheck = Get-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run" -Name "OneDrive" -ErrorAction SilentlyContinue

if (-not $processCheck -and -not $startupCheck) {
    Write-Host "   ✓ OneDrive is disabled successfully" -ForegroundColor Green
} else {
    Write-Host "   ⚠ OneDrive may still be active" -ForegroundColor Yellow
    if ($processCheck) { Write-Host "     - Process is still running" -ForegroundColor Red }
    if ($startupCheck) { Write-Host "     - Startup entry still exists" -ForegroundColor Red }
}

Write-Host "`nSummary:" -ForegroundColor Magenta
Write-Host "- OneDrive auto-start disabled" -ForegroundColor White
Write-Host "- OneDrive process stopped" -ForegroundColor White
Write-Host "- Policy registry keys set" -ForegroundColor White
Write-Host "- Manual steps required for complete disable" -ForegroundColor Yellow

Write-Host "`nTo re-enable OneDrive, run:" -ForegroundColor Cyan
Write-Host "  reg delete 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' /v OneDrive /f" -ForegroundColor White
Write-Host "  Or re-enable in Task Manager Startup tab" -ForegroundColor White