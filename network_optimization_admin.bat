@echo off
echo Network Optimization Script (Requires Administrator Privileges)
echo ===============================================================
echo.
echo Please run this script as Administrator!
echo.

echo 1. Resetting MTU for 2.5G adapter to 1500...
netsh interface ipv4 set subinterface "2.5G" mtu=1500 store=persistent
echo.

echo 2. Enabling TCP timestamps (RFC 1323)...
netsh interface tcp set global timestamps=enabled
echo.

echo 3. Enabling RFC 1323 support...
netsh interface tcp set global rfc1323=enabled
echo.

echo 4. Setting 2.5G adapter as primary (lower metric)...
powershell -Command "Get-NetIPInterface -InterfaceAlias '2.5G' | Set-NetIPInterface -InterfaceMetric 10"
echo.

echo 5. Setting public DNS servers (Google DNS)...
powershell -Command "Set-DnsClientServerAddress -InterfaceAlias '2.5G' -ServerAddresses ('8.8.8.8','8.8.4.4')"
echo.

echo 6. Enabling QoS Packet Scheduler...
powershell -Command "Enable-NetAdapterBinding -Name '2.5G' -ComponentID 'ms_pacer'"
echo.

echo 7. Flushing DNS cache...
ipconfig /flushdns
echo.

echo 8. Verifying changes...
echo MTU Settings:
netsh interface ipv4 show subinterfaces
echo.
echo TCP Global Settings:
netsh interface tcp show global
echo.
echo Network Adapter Metrics:
powershell -Command "Get-NetIPInterface | Select-Object InterfaceAlias, InterfaceMetric, AddressFamily | Format-Table"
echo.
echo DNS Servers:
powershell -Command "Get-DnsClientServerAddress -InterfaceAlias '2.5G' | Select-Object ServerAddresses | Format-List"
echo.

echo Optimization completed!
pause