@echo off
REM ============================================
REM Game Bridge — 启动 / 重启 GMod
REM 用法:
REM   bridge_launch              — 启动游戏
REM   bridge_launch sandbox       — 用沙盒模式启动
REM   bridge_launch murder        — 用 Murder 模式
REM   bridge_launch gm_construct murder  — 指定地图+模式
REM ============================================

set STEAM=E:\steam\steam.exe
set MAP=%1
set MODE=%2
if "%MAP%"=="" set MAP=gm_construct
if "%MODE%"=="" set MODE=sandbox

REM 先关掉现有的 GMod 进程
taskkill /f /im hl2.exe >nul 2>&1
timeout /t 2 /nobreak >nul

REM 启动
echo [Bridge] 启动 GMod | 地图=%MAP% 模式=%MODE%
start "" "%STEAM%" -applaunch 4000 +map %MAP% +gamemode %MODE%