@echo off
chcp 65001 >nul
title L4D2 Hextech MOD Installer
echo ============================================
echo   求生之路2 海克斯MOD 一键安装
echo   将下载专用服务器(约8GB)+MetaMod+SourceMod
echo ============================================
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1"
echo.
pause
