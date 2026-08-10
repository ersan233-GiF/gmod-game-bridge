# Game Bridge — 架构说明

## 通信架构
```
Python 服务器 (127.0.0.1:27808) ⇄ http.Fetch ⇄ GMod 服务端 (lua/autorun/init.lua)
        ▲                                        │
        └────────── 心跳(2s) / 命令响应 ──────────┘
```

## 文件结构
```
game_bridge/
├── bridge_launch.bat   # 启动/重启 GMod（可指定 地图+模式，如 bridge_launch gm_construct murder）
├── bridge_send.bat     # 向桥发送命令（追加到 data/bridge.cmd）
└── lua/autorun/init.lua # GMod 服务端桥接逻辑
```

## 支持的命令（HTTP POST → GMod）
| 命令 | 说明 | 示例 |
|------|------|------|
| `exec <cmd>` | 执行控制台命令 | `exec sv_airaccelerate 2000` |
| `lua <code>` | 编译执行 Lua，返回结果 | `lua return player.GetCount()` |
| `map <name>` | 切图 | `map gm_construct` |
| `gamemode <name>` | 切换模式 | `gamemode sandbox` |
| `cvars` | 查询物理/沙盒 cvars | `cvars` |
| `players` | 查询玩家（SteamID/HP/速度/重力等） | `players` |

## 配置
- `BRIDGE_URL = "http://127.0.0.1:27808"` — Python 服务器地址
- `HB_INTERVAL = 2` — 心跳间隔（秒）
- `.bat` 中 `set STEAM=E:\steam\steam.exe` 需按本机路径修改

## 依赖
- 外部 Python HTTP 服务器监听 27808（**尚未实现**，见 DEVELOPMENT.md）
