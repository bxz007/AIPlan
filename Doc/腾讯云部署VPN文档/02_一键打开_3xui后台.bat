@echo off
chcp 65001 >nul
title 02 - 3X-UI 安全管理隧道 (关闭此窗口即断开后台)

set "SSH_ALIAS=sg"
set "LOCAL_PORT=2053"
set "REMOTE_PORT=2053"

echo ========================================================
echo   正在建立 3X-UI 加密隧道: 127.0.0.1:%LOCAL_PORT% -^> %SSH_ALIAS%:%REMOTE_PORT%
echo   2 秒后将自动打开浏览器访问 http://127.0.0.1:%LOCAL_PORT%/
echo.
echo   [安全提示]
echo   1. 请保持此黑框窗口开启，管理完成后直接关闭窗口即可断开。
echo   2. 导出节点链接后，记得在 v2rayN 中把 127.0.0.1 改为服务器公网 IP。
echo ========================================================
echo.

start "" /b cmd /c "timeout /t 2 /nobreak >nul && start http://127.0.0.1:%LOCAL_PORT%/"
ssh -N -L %LOCAL_PORT%:127.0.0.1:%REMOTE_PORT% %SSH_ALIAS%

echo.
echo 隧道已断开。如果连接失败，请确认已运行过 01_首次配置_SSH免密与别名.bat。
pause
