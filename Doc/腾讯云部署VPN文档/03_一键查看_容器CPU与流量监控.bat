@echo off
chcp 65001 >nul
title 03 - 服务器容器 CPU / 内存 / 流量实时监控

set "SSH_ALIAS=sg"

:LOOP
cls
echo ========================================================
echo   新加坡服务器 (%SSH_ALIAS%) 各服务独立资源与流量监控
echo   更新时间: %date% %time%
echo ========================================================
echo.
ssh %SSH_ALIAS% "echo '--- [1] 系统总内存 ---' && free -h && echo '' && echo '--- [2] 各容器 CPU / 内存 / 累计收发流量 (NET I/O) ---' && (docker stats --no-stream --format 'table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.NetIO}}' 2>/dev/null || sudo docker stats --no-stream --format 'table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.NetIO}}') && echo '' && echo '--- [3] 容器运行状态与端口 ---' && (docker ps -a --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}' 2>/dev/null || sudo docker ps -a --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}')"
echo.
echo ========================================================
echo   按 [R] 刷新快照  ^|  按 [L] 进入实时动态监控 (Ctrl+C退出)  ^|  按 [Q] 退出
echo ========================================================
choice /c RLQ /n /m "请选择操作 [R/L/Q]: "
if errorlevel 3 exit /b 0
if errorlevel 2 (
    cls
    echo 正在进入实时动态监控，按 Ctrl+C 返回菜单...
    ssh -t %SSH_ALIAS% "docker stats 2>/dev/null || sudo docker stats"
    goto LOOP
)
goto LOOP
