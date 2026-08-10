# Game Bridge — GMod ↔ 外部进程桥接器

> 状态: **半成品 / 开发中** · 版本 v6

通过 HTTP 让外部 Python 进程（`127.0.0.1:27808`）远程操控 GMod 服务端。

## 安装
将 `game_bridge` 文件夹放入 `garrysmod/addons/`。

## 通信
GMod 服务端通过 `http.Fetch` 与本地 Python HTTP 服务器通信（地址 `BRIDGE_URL`，心跳间隔 2s）。

## 支持的命令（通过 HTTP POST 发送）
| 命令 | 说明 |
|------|------|
| `exec <cmd>` | 执行控制台命令 |
| `lua <code>` | 编译并运行 Lua 代码（返回结果）|
| `map <name>` | 切换地图 |
| `gamemode <name>` | 切换游戏模式 |
| `cvars` | 查询物理/沙盒 cvars 列表 |
| `players` | 查询玩家列表（SteamID/HP/速度/重力/步幅等）|

## 配套脚本
- `bridge_launch.bat` — 启动/重启 GMod（可指定地图+模式，如 `bridge_launch gm_construct sandbox`）
- `bridge_send.bat` — 向桥发送命令（追加到 `data/bridge.cmd`）

## 注意
- `.bat` 中 `set STEAM=E:\steam\steam.exe` 需按本机路径修改
- 需要外部 Python HTTP 服务器监听 `127.0.0.1:27808`
