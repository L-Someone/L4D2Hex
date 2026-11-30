@echo off
chcp 65001 >nul
title L4D2 Hextech Server
cd /d "%~dp0server"
if not exist srcds.exe (
  echo 未找到 server\srcds.exe, 请先运行 install.bat
  pause
  exit /b 1
)
echo 启动海克斯服务器: 地图 c1m1_hotel / 合作模式 / 端口 27015
echo 你自己进游戏控制台输入: connect 127.0.0.1:27015
srcds.exe -console -game left4dead2 -port 27015 +maxplayers 4 +map c1m1_hotel coop +exec server.cfg
pause
