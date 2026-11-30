@echo off
chcp 65001 >nul
title Compile l4d2_hextech
rem 单独编译插件: 需要本机已有 SourceMod 的 scripting 目录
rem 用法: compile.bat "C:\path\to\left4dead2\addons\sourcemod\scripting"
set SCRIPTING=%~1
if "%SCRIPTING%"=="" set SCRIPTING=%~dp0server\left4dead2\addons\sourcemod\scripting
if not exist "%SCRIPTING%\spcomp.exe" (
  echo 找不到 %SCRIPTING%\spcomp.exe
  echo 请先运行 install.bat, 或把 SourceMod scripting 目录路径作为参数传入
  pause
  exit /b 1
)
copy /y "%~dp0addons\sourcemod\scripting\l4d2_hextech.sp" "%SCRIPTING%\" >nul
pushd "%SCRIPTING%"
spcomp.exe l4d2_hextech.sp -o"..\plugins\l4d2_hextech.smx"
popd
echo 编译完成: %SCRIPTING%\..\plugins\l4d2_hextech.smx
pause
