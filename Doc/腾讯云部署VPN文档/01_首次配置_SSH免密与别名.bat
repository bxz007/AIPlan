@echo off
chcp 65001 >nul
title 01 - 首次配置 SSH 免密登录与快捷别名

:: ========== 服务器配置（换新服务器只需改这里） ==========
set "SERVER_IP=43.156.202.75"
set "SSH_USER=ubuntu"
set "SSH_ALIAS=sg"
set "KEY_PATH=%USERPROFILE%\.ssh\id_ed25519"
:: =========================================================

echo ========================================================
echo   正在配置新加坡服务器 (%SERVER_IP%) 的 SSH 免密登录
echo ========================================================
echo.

if not exist "%USERPROFILE%\.ssh" mkdir "%USERPROFILE%\.ssh"

if not exist "%KEY_PATH%" (
    echo [1/4] 本地未检测到 SSH 密钥，正在生成 ed25519 密钥...
    ssh-keygen -t ed25519 -C "my-pc" -f "%KEY_PATH%" -N ""
    if errorlevel 1 (
        echo [错误] 密钥生成失败，请确认 Windows 已安装 OpenSSH 客户端。
        pause
        exit /b 1
    )
) else (
    echo [1/4] 检测到已有本地密钥：%KEY_PATH%，跳过生成。
)

echo.
echo [2/4] 正在将公钥推送到服务器，并配置 docker 免 sudo 权限...
echo       (请在下方输入一次 Linux 的 %SSH_USER% 密码，输入时不显示星号，输完直接回车)
echo.
type "%KEY_PATH%.pub" | ssh %SSH_USER%@%SERVER_IP% "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && sort -u ~/.ssh/authorized_keys -o ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys && (sudo -n usermod -aG docker %SSH_USER% 2>/dev/null || true)"
if errorlevel 1 (
    echo.
    echo [错误] 推送公钥失败，请检查密码是否正确或网络是否连通。
    pause
    exit /b 1
)

echo.
echo [3/4] 正在写入本地 SSH 快捷别名 "%SSH_ALIAS%" 到 %USERPROFILE%\.ssh\config ...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$cfg = Join-Path $env:USERPROFILE '.ssh\config'; $txt = if (Test-Path $cfg) { Get-Content $cfg -Raw -Encoding UTF8 } else { '' }; if ($txt -notmatch '(?m)^Host\s+%SSH_ALIAS%\b') { $lines = @('', 'Host %SSH_ALIAS%', '    HostName %SERVER_IP%', '    User %SSH_USER%', '    IdentityFile ~/.ssh/id_ed25519', '    ServerAliveInterval 60', ''); Add-Content -Path $cfg -Value ($lines -join [Environment]::NewLine) -Encoding UTF8; Write-Output '已新增别名 %SSH_ALIAS%' } else { Write-Output '别名 %SSH_ALIAS% 已存在，跳过写入' }"

echo.
echo [4/4] 正在验证免密连接与 Docker 权限...
ssh -o BatchMode=yes %SSH_ALIAS% "echo '[成功] 免密登录验证通过!' && (docker ps --format '  - {{.Names}} ({{.Status}})' 2>/dev/null || sudo -n docker ps --format '  - {{.Names}} ({{.Status}})' 2>/dev/null || echo '  (提示: 请在服务器执行 sudo usermod -aG docker ubuntu 后重试)')"

echo.
echo ========================================================
echo   配置完成！后续可直接双击 02 / 03 / 04 / 05 脚本一键使用。
echo   也可在任意 PowerShell 中直接输入: ssh %SSH_ALIAS%
echo ========================================================
pause
