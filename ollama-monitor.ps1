param(
    [string]$TargetIP = "192.168.1.31",
    [int]$Port = 11434
)

Write-Host "监控 Ollama 端口 $Port，等待来自 $TargetIP 的连接..." -ForegroundColor Green

while ($true) {
    $connections = netstat -ano | Select-String "$TargetIP" | Select-String "$Port"
    
    if ($connections) {
        $time = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        Write-Host "[$time] 检测到 $TargetIP 已连接!" -ForegroundColor Red
        [Console]::Beep(800, 500)
        Start-Sleep -Seconds 2
    }
    
    Start-Sleep -Seconds 1
}
