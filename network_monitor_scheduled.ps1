# Network Monitoring Script for Scheduled Task
# Logs to file for historical tracking

$logFile = "D:\network_monitor_log_$(Get-Date -Format 'yyyyMMdd').txt"
$reportFile = "D:\network_monitor_report_$(Get-Date -Format 'yyyyMMdd_HHmmss').txt"

function Write-Log {
    param([string]$Message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logEntry = "$timestamp - $Message"
    Write-Host $logEntry
    Add-Content -Path $logFile -Value $logEntry
}

Write-Log "=== Network Monitoring Started ==="

# 1. Network Adapter Status
Write-Log "`n1. Network Adapter Status:"
$adapters = Get-NetAdapter | Select-Object Name, Status, LinkSpeed
$adapters | ForEach-Object { Write-Log "   $($_.Name): $($_.Status) - $($_.LinkSpeed)" }

# 2. IP Configuration
Write-Log "`n2. IP Configuration:"
$ips = Get-NetIPAddress -AddressFamily IPv4 | Select-Object InterfaceAlias, IPAddress, PrefixLength
$ips | ForEach-Object { Write-Log "   $($_.InterfaceAlias): $($_.IPAddress)/$($_.PrefixLength)" }

# 3. Ping Test to Gateway
Write-Log "`n3. Ping Test to Gateway (192.168.1.10):"
$gatewayPing = Test-Connection -ComputerName 192.168.1.10 -Count 4 -ErrorAction SilentlyContinue
if ($gatewayPing) {
    $avgTime = ($gatewayPing | Measure-Object -Property ResponseTime -Average).Average
    Write-Log "   Success - Average response time: $([math]::Round($avgTime, 2))ms"
} else {
    Write-Log "   Failed - Gateway unreachable"
}

# 4. Ping Test to Google DNS
Write-Log "`n4. Ping Test to Google DNS (8.8.8.8):"
$dnsPing = Test-Connection -ComputerName 8.8.8.8 -Count 4 -ErrorAction SilentlyContinue
if ($dnsPing) {
    $avgTime = ($dnsPing | Measure-Object -Property ResponseTime -Average).Average
    Write-Log "   Success - Average response time: $([math]::Round($avgTime, 2))ms"
} else {
    Write-Log "   Failed - DNS server unreachable"
}

# 5. Active TCP Connections
Write-Log "`n5. Active TCP Connections:"
$tcpConnections = Get-NetTCPConnection -State Established -ErrorAction SilentlyContinue
Write-Log "   Active connections: $($tcpConnections.Count)"

# 6. Listening Ports
Write-Log "`n6. Listening Ports:"
$listeningPorts = Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue
Write-Log "   Listening ports: $($listeningPorts.Count)"

# 7. DNS Cache
Write-Log "`n7. DNS Cache:"
$dnsCache = Get-DnsClientCache -ErrorAction SilentlyContinue
Write-Log "   DNS cache entries: $($dnsCache.Count)"

# 8. Network Errors
Write-Log "`n8. Network Errors (recent):"
$recentErrors = Get-EventLog -LogName System -Source "Tcpip" -Newest 5 -ErrorAction SilentlyContinue
if ($recentErrors) {
    $recentErrors | ForEach-Object { Write-Log "   $($_.TimeGenerated): $($_.Message)" }
} else {
    Write-Log "   No recent TCP/IP errors"
}

# 9. Save detailed report
Write-Log "`n9. Generating detailed report..."
$report = @"
Network Monitoring Report
Generated: $(Get-Date)
==================================================

ADAPTERS:
$($adapters | Format-Table -AutoSize | Out-String)

IP CONFIGURATION:
$($ips | Format-Table -AutoSize | Out-String)

PERFORMANCE METRICS:
- Gateway Ping: $(if($gatewayPing){[math]::Round(($gatewayPing | Measure-Object -Property ResponseTime -Average).Average, 2)}else{"Failed"})ms
- DNS Ping: $(if($dnsPing){[math]::Round(($dnsPing | Measure-Object -Property ResponseTime -Average).Average, 2)}else{"Failed"})ms
- Active Connections: $($tcpConnections.Count)
- Listening Ports: $($listeningPorts.Count)
- DNS Cache Entries: $($dnsCache.Count)

"@

$report | Out-File -FilePath $reportFile -Encoding UTF8
Write-Log "Detailed report saved to: $reportFile"

Write-Log "`n=== Network Monitoring Completed ==="

# Clean up old log files (keep last 7 days)
Get-ChildItem "D:\network_monitor_log_*.txt" | Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-7) } | Remove-Item -Force
Get-ChildItem "D:\network_monitor_report_*.txt" | Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-7) } | Remove-Item -Force