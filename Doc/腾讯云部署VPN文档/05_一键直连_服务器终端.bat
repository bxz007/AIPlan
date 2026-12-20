@echo off
chcp 65001 >nul
title 05 - 一键直连新加坡服务器终端 (sg)

set "SSH_ALIAS=sg"

echo 正在免密连接服务器 (%SSH_ALIAS%) ...
ssh %SSH_ALIAS%
pause
