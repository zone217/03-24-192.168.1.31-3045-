@echo off
echo Network Monitoring Script - %date% %time%
echo ========================================
echo.

echo 1. Network Adapter Status:
powershell -Command "Get-NetAdapter | Select-Object Name, Status, LinkSpeed | Format-Table"
echo.

echo 2. IP Configuration:
ipconfig | findstr "IPv4"
echo.

echo 3. Ping Test to Gateway (192.168.1.10):
ping 192.168.1.10 -n 4
echo.

echo 4. Ping Test to Google DNS (8.8.8.8):
ping 8.8.8.8 -n 4
echo.

echo 5. Active TCP Connections Count:
netstat -an | find /c "ESTABLISHED"
echo.

echo 6. Listening Ports Count:
netstat -an | find /c "LISTENING"
echo.

echo 7. DNS Cache Entries:
powershell -Command "Get-DnsClientCache | Measure-Object | Select-Object -ExpandProperty Count"
echo.

echo 8. Network Statistics Summary:
powershell -Command "Get-NetStatistics | Select-Object -First 10"
echo.

echo 9. Current Time: %time%
echo Monitoring completed.
echo.
pause