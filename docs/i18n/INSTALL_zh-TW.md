# 求生之路2 · 海克斯科技 MOD 安裝教學（繁體中文）

本 MOD 分兩部分，請依你的身分選擇教學：
- **A. 伺服器安裝**：你要開服給別人玩（房主 / 服主）
- **B. 電腦安裝（玩家）**：你只想進別人的海克斯伺服器玩，並看到螢幕中央的彩色卡牌

> 玩法一句話：擊殺累積積分（普感1 / 特感15 / Witch60 / Tank100），每 120 分抽一次卡，銀 60% / 金 30% / 棱彩 10%，三選一，整局 2 次重抽。

---

## A. 伺服器安裝教學（Windows）

### A1. 全新開服（一鍵安裝，推薦）
1. 開啟倉庫主頁 https://github.com/L-Someone/L4D2Hex ，點 **Code → Download ZIP**，解壓縮到任意資料夾，例如 `D:\l4d2-hextech`
2. 雙擊 **`install.bat`**，它會自動完成：
   - 下載 SteamCMD 並安裝 L4D2 專用伺服器（約 8GB）到 `server\` 資料夾
   - 安裝 MetaMod + SourceMod
   - 編譯海克斯外掛並安裝、複製設定檔和卡牌材質
3. 雙擊 **`start_server.bat`** 啟動伺服器（預設：合作模式，地圖 c1m1_hotel，連接埠 27015）
4. 自己進服：啟動遊戲 → 按 `~` 開啟主控台 → 輸入 `connect 127.0.0.1:27015`
5. 朋友進服：把你的 IP 給他，同樣在主控台輸入 `connect <你的IP>:27015`
   - 區域網路：用你的內網 IP（如 192.168.1.x）
   - 公網：需在路由器把 27015 連接埠（UDP/TCP）轉發到你的電腦，並放行 Windows 防火牆

### A2. 裝進已有的伺服器 / 遊戲本體
以系統管理員身分開啟 PowerShell，執行：
```powershell
.\install.ps1 -GameDir "你的\left4dead2\目錄路徑"
```
Steam 遊戲目錄範例：`C:\Program Files (x86)\Steam\steamapps\common\Left 4 Dead 2\left4dead2`

### A3. 驗證是否安裝完成
伺服器主控台輸入 `sm plugins list`，能看到 `l4d2_hextech` 即成功。進遊戲後輸入 `!hexhelp` 應顯示說明。

### A4. 常用設定（cfg/sourcemod/l4d2_hextech.cfg）
- `sm_hextech_points_per_draft 120` 每多少積分抽一次
- `sm_hextech_gold_chance 0.30` / `sm_hextech_prismatic_chance 0.10` 金色 / 棱彩機率
- `sm_hextech_cardui 1` 中央卡牌 UI 開關（0 = 純左側選單）
改完執行 `sm plugins reload l4d2_hextech` 生效。

---

## B. 電腦安裝教學（玩家，只玩不開服）

玩家有兩種方式看到中央彩色卡牌，任選其一：

### B1. 自動下載（零操作，推薦）
什麼都不用裝。直接進海克斯伺服器，伺服器會在你進服時自動把卡面資源下載到你的電腦，進服後抽卡時即可看到中央卡牌。

### B2. 手動安裝玩家資源包（VPK）
適合自動下載慢、或想提前裝好的玩家：
1. 在倉庫的 **Releases** 頁面下載玩家資源包 `l4d2_hextech_client.vpk`
   （如果 Releases 裡還沒有，從完整安裝包 zip 裡也能找到這個檔案）
2. 把 `l4d2_hextech_client.vpk` 放進遊戲的 **addons 資料夾**：
   ```
   Steam\steamapps\common\Left 4 Dead 2\left4dead2\addons\
   ```
   在 Steam 裡右鍵遊戲 → 管理 → 瀏覽本機檔案，可以快速開啟遊戲目錄，再進入 `left4dead2\addons`
3. 啟動遊戲，進任意海克斯伺服器遊玩即可。資源包只包含卡面圖片，不影響你進其他伺服器。

### B3. 玩家指令（進服後在聊天框輸入）
```
!hex       開啟抽卡（有抽卡機會時）
!myskill   查看我已獲得的海克斯
!hexhelp   說明
```
抽卡時：螢幕中央出現三張彩色卡牌（銀/金/棱彩），看左側選單按 **1 / 2 / 3** 選擇對應卡牌，或點選單裡的「重抽」換一批（整局 2 次）。

---

## 常見問題
| 問題 | 解決 |
|---|---|
| 主控台打不開 | 遊戲設定 → 鍵盤/滑鼠 → 啟用「允許使用開發者主控台」，再按 `~` |
| 看不到中央卡牌、只有左側選單 | 表示卡面資源還沒下載完成：改用 B2 手動裝 VPK；或請服主確認伺服器裝了 v1.1 且 `sm_hextech_cardui 1` |
| 輸入 !hex 沒反應 | 確認你在裝了本 MOD 的伺服器裡，且你已經是倖存者並出生 |
| 朋友連不上伺服器 | 檢查防火牆放行、路由器 27015 連接埠轉發；沒有公網 IP 時可用虛擬區域網路工具組網 |
| 伺服器主控台報 Unknown command "sm" | MetaMod 沒裝好，重跑 install.bat |

更多技能介紹見倉庫 `docs/AUGMENTS.md`（30 個技能圖鑑）。
