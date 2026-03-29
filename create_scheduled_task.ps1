# Create Scheduled Task for Network Monitoring
# This script creates a scheduled task that runs daily at 8:00 AM

$taskName = "NetworkMonitor"
$scriptPath = "D:\network_monitor_scheduled.ps1"
$description = "Daily network monitoring and performance tracking"

# Check if script exists
if (-not (Test-Path $scriptPath)) {
    Write-Host "Error: Monitoring script not found at $scriptPath" -ForegroundColor Red
    exit 1
}

# Remove existing task if it exists
$existingTask = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
if ($existingTask) {
    Write-Host "Removing existing task..." -ForegroundColor Yellow
    Unregister-ScheduledTask -TaskName $taskName -Confirm:$false
}

# Create action
$action = New-ScheduledTaskAction -Execute "powershell.exe" `
    -Argument "-ExecutionPolicy Bypass -WindowStyle Hidden -File `"$scriptPath`""

# Create trigger (daily at 8:00 AM)
$trigger = New-ScheduledTaskTrigger -Daily -At 8am

# Create settings
$settings = New-ScheduledTaskSettingsSet `
    -AllowStartIfOnBatteries `
    -DontStopIfGoingOnBatteries `
    -StartWhenAvailable `
    -WakeToRun `
    -MultipleInstances IgnoreNew

# Create principal (run with highest privileges)
$principal = New-ScheduledTaskPrincipal `
    -UserId "SYSTEM" `
    -LogonType ServiceAccount `
    -RunLevel Highest

# Register the task
Write-Host "Creating scheduled task..." -ForegroundColor Green
Register-ScheduledTask `
    -TaskName $taskName `
    -Action $action `
    -Trigger $trigger `
    -Settings $settings `
    -Principal $principal `
    -Description $description

# Verify task creation
$task = Get-ScheduledTask -TaskName $taskName
if ($task) {
    Write-Host "`nScheduled task created successfully!" -ForegroundColor Green
    Write-Host "Task Name: $($task.TaskName)" -ForegroundColor Cyan
    Write-Host "Next Run Time: $($task.NextRunTime)" -ForegroundColor Cyan
    Write-Host "Status: $($task.State)" -ForegroundColor Cyan
    Write-Host "`nTask will run daily at 8:00 AM" -ForegroundColor Yellow
    Write-Host "Log files will be saved to D:\network_monitor_log_*.txt" -ForegroundColor Yellow
    Write-Host "Reports will be saved to D:\network_monitor_report_*.txt" -ForegroundColor Yellow
} else {
    Write-Host "Error: Failed to create scheduled task" -ForegroundColor Red
}

# Show how to manage the task
Write-Host "`n--- Task Management Commands ---" -ForegroundColor Magenta
Write-Host "Run task manually: Start-ScheduledTask -TaskName '$taskName'"
Write-Host "Check task status: Get-ScheduledTask -TaskName '$taskName'"
Write-Host "Disable task: Disable-ScheduledTask -TaskName '$taskName'"
Write-Host "Enable task: Enable-ScheduledTask -TaskName '$taskName'"
Write-Host "Delete task: Unregister-ScheduledTask -TaskName '$taskName' -Confirm:$false"