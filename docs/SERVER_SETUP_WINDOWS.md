# Windows 开服详解与排错

## 环境要求
- Windows 10/11 64 位
- 磁盘至少 12GB 空余（专用服务器本体约 8GB）
- 能联网（首次下载 SteamCMD / 服务器 / SourceMod）

## install.bat 做了什么
1. 下载 SteamCMD 官方压缩包到 `tools\steamcmd\`
2. 执行 `steamcmd +login anonymous +app_update 222860 validate +quit` 安装 L4D2 专用服务器到 `server\`
   - 222860 是 Left 4 Dead 2 Dedicated Server 的 AppID
3. 下载 MetaMod:Source Windows 版和 SourceMod Windows 版（1.12 稳定通道），解压进 `server\left4dead2\`
4. 用 SourceMod 自带的 `scripting\spcomp.exe` 编译 `l4d2_hextech.sp`，产物放到 `server\left4dead2\addons\sourcemod\plugins\`
5. 复制 `cfg\sourcemod\l4d2_hextech.cfg` 到服务器，并生成 `server\left4dead2\cfg\server.cfg`（如已存在则不覆盖）

## start_server.bat 参数
默认：`srcds.exe -console -game left4dead2 -port 27015 +maxplayers 4 +map c1m1_hotel coop`
- 想玩对抗：把最后一行改成 `+map c1m1_hotel versus`，maxplayers 改 8
- 想换地图：改 map 名，如 `c2m1_highway`（黑暗狂欢节第一章）

## 朋友连不进来？
1. Windows 防火墙放行 srcds.exe / 27015 端口（UDP+TCP）
2. 家用宽带公网开服：路由器后台做端口转发 27015 → 本机内网 IP
3. 没有公网 IP（大内网/CGNAT）：用虚拟局域网工具（如 Radmin VPN / ZeroTier / Tailscale）组网后用虚拟 IP 连接

## 常见报错
| 现象 | 原因 / 解决 |
|---|---|
| 控制台刷 `Unknown command "sm"` | MetaMod 没加载。检查 `left4dead2\addons\metamod.vdf` 是否存在，没有就重跑 install.bat |
| `sm plugins list` 里没有 l4d2_hextech | .smx 没放对位置，应在 `addons\sourcemod\plugins\`；或看 `addons\sourcemod\logs\errors_*.log` |
| 输入 !hex 没反应 | 先确认自己是幸存者且已出生；或 ConVar `sm_hextech_enabled` 被关 |
| SteamCMD 下载卡住 | 网络问题，重跑 install.bat 会断点续传；也可手动开代理后重试 |
| spcomp 编译失败 | 确认 SourceMod 解压完整，`addons\sourcemod\scripting\spcomp.exe` 存在；杀毒软件可能拦截 spcomp.exe，加白名单 |

## 在游戏里验证插件已加载
服务器控制台输入：
```
sm plugins list
sm cvar sm_hextech_enabled
```
看到 `l4d2_hextech.smx ([L4D2] Hextech Augments ...)` 即成功。进游戏后输入 `!hexhelp` 应弹出帮助。
