# 求生之路2 · 海克斯科技 MOD 安装教程（简体中文）

本 MOD 分两部分，请按你的身份选择教程：
- **A. 服务器安装**：你要开服给别人玩（房主 / 服主）
- **B. 电脑安装（玩家）**：你只想进别人的海克斯服务器玩，并看到屏幕中央的彩色卡牌

> 玩法一句话：击杀攒积分（普感1 / 特感15 / Witch60 / Tank100），每 120 分抽一次卡，银 60% / 金 30% / 棱彩 10%，三选一，整局 2 次重抽。

---

## A. 服务器安装教程（Windows）

### A1. 全新开服（一键安装，推荐）
1. 打开仓库主页 https://github.com/L-Someone/L4D2Hex ，点 **Code → Download ZIP**，解压到任意文件夹，例如 `D:\l4d2-hextech`
2. 双击 **`install.bat`**，它会自动完成：
   - 下载 SteamCMD 并安装 L4D2 专用服务器（约 8GB）到 `server\` 文件夹
   - 安装 MetaMod + SourceMod
   - 编译海克斯插件并安装、复制配置文件和卡牌材质
3. 双击 **`start_server.bat`** 启动服务器（默认：合作模式，地图 c1m1_hotel，端口 27015）
4. 自己进服：启动游戏 → 按 `~` 打开控制台 → 输入 `connect 127.0.0.1:27015`
5. 朋友进服：把你的 IP 给他，同样在控制台输入 `connect <你的IP>:27015`
   - 局域网：用你的内网 IP（如 192.168.1.x）
   - 公网：需在路由器把 27015 端口（UDP/TCP）转发到你的电脑，并放行 Windows 防火墙

### A2. 装进已有的服务器 / 游戏本体
以管理员身份打开 PowerShell，运行：
```powershell
.\install.ps1 -GameDir "你的\left4dead2\目录路径"
```
Steam 游戏目录示例：`C:\Program Files (x86)\Steam\steamapps\common\Left 4 Dead 2\left4dead2`

### A3. 验证是否装好
服务器控制台输入 `sm plugins list`，能看到 `l4d2_hextech` 即成功。进游戏后输入 `!hexhelp` 应显示帮助。

### A4. 常用设置（cfg/sourcemod/l4d2_hextech.cfg）
- `sm_hextech_points_per_draft 120` 每多少积分抽一次
- `sm_hextech_gold_chance 0.30` / `sm_hextech_prismatic_chance 0.10` 金色 / 棱彩概率
- `sm_hextech_cardui 1` 中央卡牌 UI 开关（0 = 纯左侧菜单）
改完执行 `sm plugins reload l4d2_hextech` 生效。

---

## B. 电脑安装教程（玩家，只玩不开服）

玩家有两种方式看到中央彩色卡牌，任选其一：

### B1. 自动下载（零操作，推荐）
什么都不用装。直接进海克斯服务器，服务器会在你进服时自动把卡面资源下载到你的电脑，进服后抽卡时即可看到中央卡牌。

### B2. 手动安装玩家资源包（VPK）
适合自动下载慢、或想提前装好的玩家：
1. 在仓库的 **Releases** 页面下载玩家资源包 `l4d2_hextech_client.vpk`
   （如果 Releases 里还没有，从完整安装包 zip 里也能找到这个文件）
2. 把 `l4d2_hextech_client.vpk` 放进游戏的 **addons 文件夹**：
   ```
   Steam\steamapps\common\Left 4 Dead 2\left4dead2\addons\
   ```
   在 Steam 里右键游戏 → 管理 → 浏览本地文件，可以快速打开游戏目录，再进入 `left4dead2\addons`
3. 启动游戏，进任意海克斯服务器游玩即可。资源包只包含卡面图片，不影响你进其他服务器。

### B3. 玩家命令（进服后在聊天框输入）
```
!hex       打开抽卡（有抽卡机会时）
!myskill   查看我已获得的海克斯
!hexhelp   帮助
```
抽卡时：屏幕中央出现三张彩色卡牌（银/金/棱彩），看左侧菜单按 **1 / 2 / 3** 选择对应卡牌，或点菜单里的「重抽」换一批（整局 2 次）。

---

## 常见问题
| 问题 | 解决 |
|---|---|
| 控制台打不开 | 游戏设置 → 键盘/鼠标 → 启用「允许使用开发者控制台」，再按 `~` |
| 看不到中央卡牌、只有左侧菜单 | 说明卡面资源还没下好：换 B2 手动装 VPK；或让服主确认服务器装了 v1.1 且 `sm_hextech_cardui 1` |
| 输入 !hex 没反应 | 确认你在装了本 MOD 的服务器里，且你已经是幸存者并出生 |
| 朋友连不上服务器 | 检查防火墙放行、路由器 27015 端口转发；没有公网 IP 时可用虚拟局域网工具组网 |
| 服务器控制台报 Unknown command "sm" | MetaMod 没装好，重跑 install.bat |

更多技能介绍见仓库 `docs/AUGMENTS.md`（30 个技能图鉴）。
