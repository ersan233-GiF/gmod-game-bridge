# Game Bridge — 开发心得与经验

> 版本 v6 · GMod ↔ 外部进程 HTTP 桥接器

## 项目定位
让外部 Python 进程能远程操控 GMod 服务端（执行命令、注入 Lua、切图、切换模式、查询状态），是整套数据采集/机器人系统的**控制中枢**。

## 核心技术要点
- **HTTP 模式（v6 核心变更）**：用 `http.Fetch` 与本地 `127.0.0.1:27808` 通信，替代早期文件/轮询方案。HTTP 天然支持请求-响应语义，命令能拿到返回值。
- **命令协议**：`op arg` 格式，支持 `exec / lua / map / gamemode / cvars / players`。
- **Lua 注入安全**：`CompileString(code, "bridge", false)` 编译用户代码到沙盒，`pcall` 包裹，错误回传 `LUA_ERR`，不污染服务端环境。
- **心跳保活**：每 2s 一次，配合 `retry_count` 断线重连，保证 Python 端能感知 GMod 是否在线。

## 踩过的坑
1. **`http.Fetch` 异步性**：不能同步等待返回，命令结果需通过回调/文件回传，设计协议时把"请求"和"结果"解耦。
2. **命令参数拆分**：`%S+` 按空格拆分会破坏带空格参数 → 用 `string.Explode(" ", cmd)` 并特殊处理 `exec`（`cmd:sub(6)` 保留原样）。
3. **`RunConsoleCommand` 参数限制**：不能传带空格的值，需要时改用 `lua` 通道。
4. **端口固定**：`BRIDGE_URL` 硬编码 127.0.0.1:27808，换机需改（建议后续做成 ConVar）。

## 下一步规划
- [ ] **Python 桥接服务器（缺失，最重要）**：`server.py` 尚未实现，当前 `bridge_launch/send.bat` 只是文件管道方式。补齐后才能真正双向控制。
- [ ] 命令结果结构化（JSON）返回
- [ ] 鉴权（防止本机其他进程滥用）

## 关联仓库
- `gmod-data-crawler` / `gmod-lidar-core` — 被控采样端
- 配套 `.bat`（bridge_launch / bridge_send）在仓库内
