@echo off
chcp 65001 >nul
title 04 - 3X-UI 测试容器一键运维菜单

set "SSH_ALIAS=sg"
set "CONTAINER=3xui_app"

:MENU
cls
echo ========================================================
echo   3X-UI 容器一键运维 (%SSH_ALIAS% / %CONTAINER%)
echo   说明：以下操作仅影响 %CONTAINER%，不会干扰 Web 服务
echo ========================================================
echo.
ssh %SSH_ALIAS% "echo -n '当前状态: ' && (docker inspect -f '{{.State.Status}} (启动时间: {{.State.StartedAt}})' %CONTAINER% 2>/dev/null || sudo docker inspect -f '{{.State.Status}}' %CONTAINER% 2>/dev/null || echo '未找到容器')"
echo.
echo   [1] 启动 3X-UI 容器 (docker start)
echo   [2] 停止 3X-UI 容器 (docker stop，闲置推荐)
echo   [3] 重启 3X-UI 容器 (docker restart)
echo   [4] 查看最近 30 条日志 (docker logs)
echo   [5] 进入 x-ui 交互菜单 (可重置忘记的后台账密)
echo   [0] 退出
echo.
choice /c 123450 /n /m "请输入操作编号 [0-5]: "

if errorlevel 6 exit /b 0
if errorlevel 5 (
    ssh -t %SSH_ALIAS% "docker exec -it %CONTAINER% x-ui 2>/dev/null || sudo docker exec -it %CONTAINER% x-ui"
    pause
    goto MENU
)
if errorlevel 4 (
    echo.
    ssh %SSH_ALIAS% "docker logs --tail 30 %CONTAINER% 2>/dev/null || sudo docker logs --tail 30 %CONTAINER%"
    echo.
    pause
    goto MENU
)
if errorlevel 3 (
    echo 正在重启 %CONTAINER% ...
    ssh %SSH_ALIAS% "docker restart %CONTAINER% 2>/dev/null || sudo docker restart %CONTAINER%"
    pause
    goto MENU
)
if errorlevel 2 (
    echo 正在停止 %CONTAINER% ...
    ssh %SSH_ALIAS% "docker stop %CONTAINER% 2>/dev/null || sudo docker stop %CONTAINER%"
    pause
    goto MENU
)
if errorlevel 1 (
    echo 正在启动 %CONTAINER% ...
    ssh %SSH_ALIAS% "docker start %CONTAINER% 2>/dev/null || sudo docker start %CONTAINER%"
    pause
    goto MENU
)
goto MENU
