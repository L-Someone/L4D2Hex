<#
  L4D2 Hextech - Windows 安装脚本
  用法:
    .\install.ps1                                  # 全新安装专用服务器到 .\server
    .\install.ps1 -GameDir "D:\...\left4dead2"     # 只把 MOD 装进已有游戏/服务器目录
  做的事情: [全新模式] SteamCMD下载服务器 -> 装 MetaMod+SourceMod -> 编译并安装插件
           [GameDir模式] 装 MetaMod+SourceMod (如缺) -> 编译并安装插件
#>
param(
    [string]$GameDir = "",
    [string]$ServerRoot = "$PSScriptRoot\server"
)
$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

function Download($url, $out) {
    Write-Host "下载 $url"
    Invoke-WebRequest -Uri $url -OutFile $out -UseBasicParsing
}
function ExtractZip($zip, $dest) {
    if (Test-Path $dest) { Remove-Item $dest -Recurse -Force }
    Expand-Archive -Path $zip -DestinationPath $dest -Force
}

$ModRoot = $PSScriptRoot

if ($GameDir -eq "") {
    # ---------- 1. SteamCMD + 专用服务器 ----------
    $steamcmdDir = "$PSScriptRoot\tools\steamcmd"
    New-Item -ItemType Directory -Force -Path $steamcmdDir | Out-Null
    if (-not (Test-Path "$steamcmdDir\steamcmd.exe")) {
        Download "https://steamcdn-a.akamaihd.net/client/installer/steamcmd.zip" "$steamcmdDir\steamcmd.zip"
        ExtractZip "$steamcmdDir\steamcmd.zip" $steamcmdDir
    }
    Write-Host "安装/更新 L4D2 专用服务器 (App 222860) 到 $ServerRoot ..."
    & "$steamcmdDir\steamcmd.exe" +force_install_dir $ServerRoot +login anonymous +app_update 222860 validate +quit
    $GameDir = "$ServerRoot\left4dead2"
}

if (-not (Test-Path $GameDir)) { throw "找不到游戏目录: $GameDir" }
Write-Host "目标目录: $GameDir"

# ---------- 2. MetaMod + SourceMod (Windows) ----------
$tmp = "$PSScriptRoot\tools\downloads"; New-Item -ItemType Directory -Force -Path $tmp | Out-Null
if (-not (Test-Path "$GameDir\addons\sourcemod")) {
    Write-Host "安装 MetaMod + SourceMod ..."
    # 使用 sourcemod.net / metamodsource.net 的 latest 稳定通道
    Download "https://www.metamodsource.net/latest.php?version=1.11&os=windows" "$tmp\mms.zip"
    ExtractZip "$tmp\mms.zip" "$tmp\mms"; Copy-Item "$tmp\mms\*" $GameDir -Recurse -Force
    Download "https://www.sourcemod.net/latest.php?version=1.12&os=windows" "$tmp\sm.zip"
    ExtractZip "$tmp\sm.zip" "$tmp\sm"; Copy-Item "$tmp\sm\*" $GameDir -Recurse -Force
} else {
    Write-Host "已检测到 SourceMod, 跳过安装"
}

# ---------- 3. 编译并安装本插件 ----------
$spcomp = "$GameDir\addons\sourcemod\scripting\spcomp.exe"
$spSrc  = "$ModRoot\addons\sourcemod\scripting\l4d2_hextech.sp"
$pluginOut = "$GameDir\addons\sourcemod\plugins\l4d2_hextech.smx"
if (Test-Path $spcomp) {
    Write-Host "编译 l4d2_hextech.sp ..."
    Copy-Item $spSrc "$GameDir\addons\sourcemod\scripting\" -Force
    Push-Location "$GameDir\addons\sourcemod\scripting"
    & .\spcomp.exe l4d2_hextech.sp -o"..\plugins\l4d2_hextech.smx"
    Pop-Location
    if (-not (Test-Path $pluginOut)) { throw "编译失败, 请看上方报错" }
} elseif (Test-Path "$ModRoot\addons\sourcemod\plugins\l4d2_hextech.smx") {
    Write-Host "未找到 spcomp.exe, 使用仓库自带预编译 .smx"
    Copy-Item "$ModRoot\addons\sourcemod\plugins\l4d2_hextech.smx" $pluginOut -Force
} else {
    throw "既没有 spcomp.exe 也没有预编译 .smx, 无法安装插件"
}

# ---------- 3.5 中央卡牌UI材质 (v1.1) ----------
# 复制卡面材质到服务器目录: 插件会通过 downloads 表自动发给进服玩家
if (Test-Path "$ModRoot\materials\hextech") {
    New-Item -ItemType Directory -Force -Path "$GameDir\materials\hextech" | Out-Null
    Copy-Item "$ModRoot\materials\hextech\*" "$GameDir\materials\hextech\" -Force
    Write-Host "已安装中央卡牌UI材质 (银/金/棱彩)"
}

# ---------- 4. 配置 ----------
New-Item -ItemType Directory -Force -Path "$GameDir\cfg\sourcemod" | Out-Null
Copy-Item "$ModRoot\cfg\sourcemod\l4d2_hextech.cfg" "$GameDir\cfg\sourcemod\" -Force
$serverCfg = "$GameDir\cfg\server.cfg"
if (-not (Test-Path $serverCfg)) {
    @"
hostname "L4D2 Hextech Server"
rcon_password ""
sv_lan 0
sv_region 255
exec sourcemod/l4d2_hextech.cfg
"@ | Out-File $serverCfg -Encoding ascii
    Write-Host "已生成默认 server.cfg"
}

Write-Host ""
Write-Host "=== 安装完成! ===" -ForegroundColor Green
Write-Host "插件: $pluginOut"
if ($ServerRoot -and $GameDir -eq "$ServerRoot\left4dead2") {
    Write-Host "双击 start_server.bat 即可开服, 然后在游戏控制台输入: connect 127.0.0.1:27015"
} else {
    Write-Host "启动游戏创建房间, 开局后输入 !hex 即可抽卡"
}
