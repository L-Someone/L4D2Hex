# 求生之路2 · 海克斯科技抽卡技能 MOD

> Left 4 Dead 2 Hextech Augments — 仿《英雄联盟》斗魂竞技场海克斯强化符文的三选一抽卡服务器插件

![Version](https://img.shields.io/badge/version-1.1.0-blue) ![SourceMod](https://img.shields.io/badge/SourceMod-1.11%2B-orange) ![Game](https://img.shields.io/badge/game-L4D2-red)

**v1.1 新增：屏幕中央卡牌 UI** —— 抽卡时屏幕中央显示对应稀有度的彩色卡面（银色银灰底 / 金色金黄底 / 棱彩虹光底，样式见 `client_preview/`），中央文字同步列出 3 个技能，按菜单数字键 1/2/3 选择。卡面材质由服务器通过 downloads 表自动发给进服玩家，无需手动装客户端；没收到材质的玩家自动回退左侧菜单，不影响游玩。用 `sm_hextech_cardui 0` 可关。

击杀感染者攒积分 → 触发抽卡 → **银 / 金 / 棱彩** 三选一强化，越打越强，一局滚雪球。共 **30 个技能**，部分可叠加，每人每局 2 次重抽。

## 安装教程（服务器 + 玩家电脑，7 种语言）

[简体中文](docs/i18n/INSTALL_zh-CN.md) · [繁體中文](docs/i18n/INSTALL_zh-TW.md) · [English](docs/i18n/INSTALL_en.md) · [日本語](docs/i18n/INSTALL_ja.md) · [한국어](docs/i18n/INSTALL_ko.md) · [Français](docs/i18n/INSTALL_fr.md) · [Deutsch](docs/i18n/INSTALL_de.md)

玩家资源包 `l4d2_hextech_client.vpk` 在 Releases 页面下载，放进 `left4dead2\addons\` 即可（也可以不装，进服时服务器自动下载卡面）。

---

## 玩法

| 项目 | 说明 |
|---|---|
| 积分 | 普通感染者 1 分 / 特感 15 分 / Witch 60 分 / Tank 100 分 |
| 抽卡触发 | 每攒满 **120 分**抽一次（可改）；每章开始 20 秒后送 1 次免费抽卡 |
| 每章上限 | 4 次（含免费，可改） |
| 稀有度概率 | 银色 60% / 金色 30% / 棱彩 10%（同一次三张同稀有度，可改） |
| 重抽 | 每人整局 2 次，在抽卡菜单里点「重抽」 |
| 跨章保留 | 已获得的海克斯在同一战役内保留，越到后面越强 |

### 玩家命令（游戏内聊天框输入）

```
!hex        打开抽卡 / 查看状态
!myskill    查看我已获得的海克斯
!hexhelp    帮助
```

### 管理员命令（控制台）

```
sm_givehex <#userid|name>    给指定玩家一次抽卡机会
sm_resethex <#userid|name>   重置指定玩家的海克斯
sm plugins reload l4d2_hextech   重载插件
```

完整技能图鉴见 [docs/AUGMENTS.md](docs/AUGMENTS.md)

---

## Windows 一键安装（推荐）

适合：在自己的 Windows 电脑上开服，自己和朋友进来玩。

### 方式 A：独立专用服务器（全新下载，约 8GB）

1. 在本仓库页面点 **Code → Download ZIP**，解压到任意文件夹，例如 `D:\l4d2-hextech`
2. 双击 **`install.bat`** —— 它会自动：
   - 下载 SteamCMD 并安装 L4D2 专用服务器到 `server\` 子目录
   - 下载并安装 MetaMod + SourceMod (Windows 版)
   - 编译本插件并把 `.smx` 放进服务器插件目录、复制配置文件
3. 双击 **`start_server.bat`** 启动服务器（默认地图 c1m1_hotel，合作模式，4 人）
4. 你自己进游戏：打开 L4D2 → 控制台输入 `connect 127.0.0.1:27015`
   朋友进服：把你的局域网/公网 IP 给他，同样 `connect <IP>:27015`（公网需在路由器做 27015 端口转发 UDP/TCP）

> 第一次运行 install.bat 下载较久，之后重复运行只会更新，不会重复下载服务器本体。

### 方式 B：装进已有的 Steam 游戏本体（本地开房 Listen Server）

1. 下载并解压本仓库
2. 以管理员身份运行 PowerShell，执行：
   ```powershell
   .\install.ps1 -GameDir "C:\Program Files (x86)\Steam\steamapps\common\Left 4 Dead 2\left4dead2"
   ```
   路径换成你自己的 L4D2 安装目录（Steam 库里右键游戏 → 管理 → 浏览本地文件可确认）
3. 启动游戏 → 创建合作房间 → 开局 20 秒后按提示输入 `!hex`

---

## 手动安装（Linux / 已有 SourceMod 的服务器）

```bash
# 前提: 服务器已装 MetaMod 1.11+ 和 SourceMod 1.11+
cp addons/sourcemod/scripting/l4d2_hextech.sp  <服务器>/left4dead2/addons/sourcemod/scripting/
cp cfg/sourcemod/l4d2_hextech.cfg              <服务器>/left4dead2/cfg/sourcemod/
# 编译 (Windows 用 spcomp.exe, Linux 用 spcomp64)
cd <服务器>/left4dead2/addons/sourcemod/scripting && ./spcomp64 l4d2_hextech.sp -o ../plugins/l4d2_hextech.smx
# 或直接把仓库 releases / 本地打包里的 l4d2_hextech.smx 放进 addons/sourcemod/plugins/
# 重启服务器或控制台执行: sm plugins load l4d2_hextech
```

本仓库源码已在 SourceMod 1.12 编译器下验证通过（0 错误 0 警告）。

---

## 配置（cfg/sourcemod/l4d2_hextech.cfg，首次运行自动生成）

| ConVar | 默认 | 说明 |
|---|---|---|
| `sm_hextech_enabled` | 1 | 总开关 |
| `sm_hextech_points_per_draft` | 120 | 每多少积分抽一次 |
| `sm_hextech_first_delay` | 20.0 | 每章开始后多少秒送免费抽卡 |
| `sm_hextech_max_per_chapter` | 4 | 每章最多抽卡次数 |
| `sm_hextech_rerolls` | 2 | 每人整局重抽次数 |
| `sm_hextech_gold_chance` | 0.30 | 金色概率 |
| `sm_hextech_prismatic_chance` | 0.10 | 棱彩概率 |
| `sm_hextech_debug` | 0 | 调试日志 |
| `sm_hextech_cardui` | 1 | 中央卡牌 UI 开关（0 = 纯菜单） |

改完在控制台执行 `sm plugins reload l4d2_hextech` 生效。

---

## 目录结构

```
├── addons/sourcemod/scripting/l4d2_hextech.sp   # 插件源码 (核心)
├── addons/sourcemod/plugins/l4d2_hextech.smx    # 编译好的插件 (本地打包版含, GitHub版运行install自动编译)
├── cfg/sourcemod/l4d2_hextech.cfg               # 配置模板
├── materials/hextech/card_*.vtf/.vmt           # 中央卡牌UI卡面材质 (银/金/棱彩, 服务器自动下发)
├── client_preview/card_*.png                    # 卡面设计预览图
├── docs/AUGMENTS.md                             # 30个技能图鉴
├── docs/CARD_UI_DESIGN.md                       # 中央卡牌UI设计规格 (v2彩色卡面)
├── docs/SERVER_SETUP_WINDOWS.md                 # Windows开服图文详解/排错
├── install.bat / install.ps1                    # Windows 一键安装
├── start_server.bat                             # Windows 一键开服
└── compile.bat                                  # 单独编译插件
```

## 已知限制（v1.0）

- 「快手 / 神速」的换弹加速为近似实现（主要通过攻速间隔缩短体现手感），不是逐武器动画倍率。
- 「救援大师」的拉人加速为近似实现：以拉起后双方回血补偿，未改引擎救援进度条速度（需 Left4DHooks 才能精确改）。
- 「凤凰涅槃」复活用游戏自带 respawn 指令实现，个别战役/模式下若被其他插件拦截可能失效。
- 「轻武器专家」已在技能池中，伤害区分在 v1.0 并入通用伤害计算，逐武器精细区分计划在 v1.1。
- 爆炸/雷电目前只有伤害判定，无粒子特效（计划 v1.1 加 `point_env_explosion` 特效和音效）。

欢迎提 Issue 反馈平衡和 bug。

## License

MIT
