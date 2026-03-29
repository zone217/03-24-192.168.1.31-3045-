# Network Monitoring Script
Write-Host "Network Monitoring Script - $(Get-Date)" -ForegroundColor Green
Write-Host "=" * 50

# 1. Network Adapter Status
Write-Host "`n1. Network Adapter Status:" -ForegroundColor Yellow
Get-NetAdapter | Select-Object Name, Status, LinkSpeed | Format-Table

# 2. IP Configuration
Write-Host "`n2. IP Configuration:" -ForegroundColor Yellow
Get-NetIPAddress -AddressFamily IPv4 | Select-Object InterfaceAlias, IPAddress, PrefixLength | Format-Table

# 3. Ping Test to Gateway
Write-Host "`n3. Ping Test to Gateway (192.168.1.10):" -ForegroundColor Yellow
Test-Connection -ComputerName 192.168.1.10 -Count 4 -ErrorAction SilentlyContinue | Select-Object IPV4Address, ResponseTime | Format-Table

# 4. Ping Test to Google DNS
Write-Host "`n4. Ping Test to Google DNS (8.8.8.8):" -ForegroundColor Yellow
Test-Connection -ComputerName 8.8.8.8 -Count 4 -ErrorAction SilentlyContinue | Select-Object IPV4Address, ResponseTime | Format-Table

# 5. Active TCP Connections
Write-Host "`n5. Active TCP Connections:" -ForegroundColor Yellow
$tcpConnections = Get-NetTCPConnection -State Established -ErrorAction SilentlyContinue
Write-Host "Active connections: $($tcpConnections.Count)"

# 6. Listening Ports
Write-Host "`n6. Listening Ports:" -ForegroundColor Yellow
$listeningPorts = Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue
Write-Host "Listening ports: $($listeningPorts.Count)"

# 7. DNS Cache
Write-Host "`n7. DNS Cache Entries:" -ForegroundColor Yellow
$dnsCache = Get-DnsClientCache -ErrorAction SilentlyContinue
Write-Host "DNS cache entries: $($dnsCache.Count)"

# 8. Network Statistics
Write-Host "`n8. Network Statistics Summary:" -ForegroundColor Yellow
Get-NetStatistics | Select-Object -First 5

# 9. Current Time
Write-Host "`n9. Monitoring completed at: $(Get-Date)" -ForegroundColor Green