@echo off
REM ============================================
REM 向游戏桥发送命令
REM 用法: bridge_send <命令>
REM 示例: bridge_send cvars
REM        bridge_send bhop b春树 0
REM        bridge_send exec sv_airaccelerate 2000
REM ============================================
echo %* >> "e:\steam\steamapps\common\GarrysMod\garrysmod\data\bridge.cmd"
echo [Bridge] 已发送: %*