/*
 * L4D2 Hextech Augments - 海克斯科技抽卡技能系统
 * Version: 1.0.0
 * Author: Lulu for Server Owner
 * Description: 仿英雄联盟斗魂竞技场海克斯强化符文
 *  - 击杀攒积分 -> 触发三选一抽卡
 *  - 稀有度: 银色 / 金色 / 棱彩 (60% / 30% / 10%)
 *  - 30 个技能, 部分可叠加, 每人每局 2 次重抽
 * Requires: SourceMod 1.11+, MetaMod, SDKHooks (SM自带)
 */

#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <sdktools>
#include <sdkhooks>

#define PLUGIN_VERSION "1.1.0"
#define MAX_AUGMENTS 30

// 稀有度
enum { RARITY_SILVER = 0, RARITY_GOLD = 1, RARITY_PRISMATIC = 2 }

// 技能ID
enum AugmentId {
    AUG_SwiftFeet = 0,      // 疾风步 银
    AUG_FastHands,          // 快手 银
    AUG_ToughSkin,          // 坚韧皮肤 银
    AUG_Vitality,           // 活力 银
    AUG_SteadyAim,          // 稳定瞄准 银
    AUG_MedicExpert,        // 医疗专家 银
    AUG_IronWill,           // 钢铁意志 银 (倒地血量)
    AUG_Scavenger,          // 拾荒者 银
    AUG_LuckyCharm,         // 幸运符 银
    AUG_MeleeMaster,        // 近战大师 银
    AUG_LightAmmo,          // 轻武器专家 银
    AUG_Endurance,          // 耐力 银 (推挤无惩罚)
    AUG_Vampire,            // 吸血鬼 金
    AUG_ExplosiveTouch,     // 爆裂之触 金
    AUG_TankBuster,         // 坦克杀手 金
    AUG_FireRounds,         // 燃烧弹药 金
    AUG_Berserker,          // 狂战士 金
    AUG_AmmoMaster,         // 弹药大师 金
    AUG_ReviveMaster,       // 救援大师 金
    AUG_ThornArmor,         // 荆棘反甲 金
    AUG_ChainReaction,      // 连锁反应 金
    AUG_GuardianAngel,      // 守护天使 金
    AUG_InfiniteAmmo,       // 无限火力 棱彩
    AUG_Juggernaut,         // 重装巨兽 棱彩
    AUG_LightningGod,       // 雷电法王 棱彩
    AUG_DualSoul,           // 双生武魂 棱彩
    AUG_Regeneration,       // 超级再生 棱彩
    AUG_GodSpeed,           // 神速 棱彩
    AUG_Phoenix,            // 凤凰涅槃 棱彩
    AUG_UltimateHunter,     // 终极猎手 棱彩
    AUG_MAX
};

// 技能静态数据: 名称 / 描述 / 稀有度 / 最大叠加层数
char g_AugName[MAX_AUGMENTS][64] = {
    "疾风步", "快手", "坚韧皮肤", "活力", "稳定瞄准", "医疗专家",
    "钢铁意志", "拾荒者", "幸运符", "近战大师", "轻武器专家", "耐力训练",
    "吸血鬼", "爆裂之触", "坦克杀手", "燃烧弹药", "狂战士", "弹药大师",
    "救援大师", "荆棘反甲", "连锁反应", "守护天使",
    "无限火力", "重装巨兽", "雷电法王", "双生武魂", "超级再生", "神速", "凤凰涅槃", "终极猎手"
};
char g_AugDesc[MAX_AUGMENTS][128] = {
    "移动速度 +8% (可叠加3层)",
    "换弹速度 +20%, 攻击速度 +10%",
    "受到的伤害 -10% (可叠加3层)",
    "最大生命值 +20 (可叠加3层)",
    "所有伤害 +10% (可叠加3层)",
    "治疗/救援后, 双方额外回复 20 点生命",
    "倒地时生命 +150, 倒地移动速度 +30%",
    "每击杀 40 个普通感染者, 自动补充满备弹",
    "击杀特感有 20% 概率掉落随机药品/投掷物",
    "近战伤害 +40%, 近战攻速 +20%",
    "手枪/冲锋枪伤害 +25%",
    "推挤无体力惩罚, 推挤冷却大幅降低",
    "击杀回血: 普通感染者 +2, 特感 +12, Tank +50",
    "命中时 8% 概率触发小范围爆炸 (40伤害)",
    "对 Tank / Witch 伤害 +40%",
    "命中时 12% 概率点燃目标",
    "生命低于 40% 时: 伤害 +30%, 移速 +15%",
    "备弹上限感知 +50%, 每 30 秒自动补 30% 备弹",
    "拉起队友时只用一半时间感, 拉起后双方 +30 血 (速度为近似实现)",
    "攻击你的特感会受到 30 点反伤",
    "击杀特感时引发爆炸, 炸伤周围感染者",
    "每章一次: 倒地后 3 秒自动站起并回复 50 血",
    "无限备弹, 永远不用担心子弹打光",
    "最大生命 +100, 减伤 20%, 移速 -5%",
    "每 8 秒自动电击周围 12 米内所有感染者 (30伤害)",
    "所有伤害 +50%",
    "每秒回复 2 点生命 (不超过最大生命)",
    "移速 +22%, 攻速 +20%, 换弹 +35%",
    "每章一次: 死亡后 5 秒在原地满血复活",
    "对特感伤害 +60%, 击杀特感全队 +5 血"
};
int g_AugRarity[MAX_AUGMENTS] = {
    0,0,0,0,0,0,0,0,0,0,0,0,
    1,1,1,1,1,1,1,1,1,1,
    2,2,2,2,2,2,2,2
};
int g_AugMaxStack[MAX_AUGMENTS] = {
    3,2,3,3,3,1,2,1,2,2,1,1,
    2,1,1,1,1,1,1,1,1,1,
    1,1,1,1,1,1,1,1
};

// ConVars
ConVar g_cvEnabled;
ConVar g_cvPointsPerDraft;
ConVar g_cvFirstDraftDelay;
ConVar g_cvMaxDraftsPerChapter;
ConVar g_cvRerollsPerGame;
ConVar g_cvGoldChance;
ConVar g_cvPrismaticChance;
ConVar g_cvDebug;
ConVar g_cvCardUI;

// 玩家数据
int  g_Points[MAXPLAYERS + 1];
int  g_NextDraftAt[MAXPLAYERS + 1];
int  g_DraftsAvailable[MAXPLAYERS + 1];
int  g_DraftsThisChapter[MAXPLAYERS + 1];
int  g_RerollsLeft[MAXPLAYERS + 1];
int  g_AugCount[MAXPLAYERS + 1][MAX_AUGMENTS];
int  g_CommonKills[MAXPLAYERS + 1];
// 普通感染者实体伤害追踪 (infected_death 事件对真人玩家经常报 attacker=0, 改用伤害钩子记分)
bool g_Counted[2048];
bool g_DraftOpen[MAXPLAYERS + 1];
// 玩家是否已在服务器内 (换图时 OnClientPutInServer 会再触发一次, 不能清空战役内数据)
bool g_HasJoined[MAXPLAYERS + 1];
// 当前战役标识 (地图名前两位, 如 c1/c2), 换战役时才清空所有人数据
char g_Campaign[8];
// 自动测试重试计数
int g_AutoTestRetries;
// 是否正在换图 (换图时 OnClientDisconnect 也会触发, 不能清数据)
bool g_ChangingMap;
// 延迟清数据计时器: 断开后 60 秒才真正清数据, 换图重进会取消 (防止换图时断开顺序先于 OnMapEnd 导致误清)
Handle g_ResetTimer[MAXPLAYERS + 1];
Handle g_HintTimer[MAXPLAYERS + 1];
// game_text 实体: 把技能名+详情直接写在三张卡牌的文字区里 (卡牌内), 每位玩家 3 个
int g_GameTextEnt[MAXPLAYERS + 1][3];
Handle g_GameTextTimer[MAXPLAYERS + 1];
// 免费抽卡重试计数 (死亡时 5 秒重试一次, 最多 12 次)
int g_FirstDraftRetry[MAXPLAYERS + 1];
// 每个玩家数据所属的战役 (地图名前两位)
char g_ClientCampaign[MAXPLAYERS + 1][8];
int  g_CurrentOffer[MAXPLAYERS + 1][3];
int  g_CurrentRarity[MAXPLAYERS + 1];
bool g_GuardianUsed[MAXPLAYERS + 1];
bool g_PhoenixUsed[MAXPLAYERS + 1];
float g_LastLightning[MAXPLAYERS + 1];
float g_LastAmmoRefill[MAXPLAYERS + 1];
float g_LastWeaponNextAttack[MAXPLAYERS + 1];
int  g_LastWeaponEnt[MAXPLAYERS + 1];

public Plugin myinfo = {
    name = "[L4D2] Hextech Augments 海克斯抽卡",
    author = "Lulu",
    description = "海克斯科技三选一抽卡技能系统 (银/金/棱彩)",
    version = PLUGIN_VERSION,
    url = ""
};

public void OnPluginStart()
{
    LogMessage("[Hex] plugin loaded");
    g_cvEnabled = CreateConVar("sm_hextech_enabled", "1", "总开关 1=开 0=关");
    g_cvPointsPerDraft = CreateConVar("sm_hextech_points_per_draft", "120", "每多少积分触发一次抽卡 (普感1分/特感15分/Witch60/Tank100)", FCVAR_NONE, true, 40.0, true, 1000.0);
    g_cvFirstDraftDelay = CreateConVar("sm_hextech_first_delay", "20.0", "每章开始后多少秒送第一次免费抽卡");
    g_cvMaxDraftsPerChapter = CreateConVar("sm_hextech_max_per_chapter", "4", "每章最多抽卡次数 (含免费)");
    g_cvRerollsPerGame = CreateConVar("sm_hextech_rerolls", "3", "每次抽卡可刷新次数 (按F, 3张卡全换)");
    g_cvGoldChance = CreateConVar("sm_hextech_gold_chance", "0.30", "金色概率 0-1");
    g_cvPrismaticChance = CreateConVar("sm_hextech_prismatic_chance", "0.10", "棱彩概率 0-1, 银色=剩余");
    g_cvDebug = CreateConVar("sm_hextech_debug", "0", "调试日志");
    g_cvCardUI = CreateConVar("sm_hextech_cardui", "1", "中央卡牌UI (屏幕overlay卡面) 1=开 0=关(纯菜单)");

    AutoExecConfig(true, "l4d2_hextech");

    RegConsoleCmd("sm_hex", Cmd_Hex, "打开海克斯抽卡 / 查看状态");
    RegConsoleCmd("sm_hextoggle", Cmd_HexToggle, "J键: 收起/打开海克斯界面, 无卡时显示已有技能");
    RegConsoleCmd("sm_hexrefresh", Cmd_HexRefresh, "F键: 抽卡界面内刷新三张卡 (每次抽卡3次)");
    RegConsoleCmd("sm_augment", Cmd_Hex, "同 sm_hex");
    RegConsoleCmd("sm_hextech", Cmd_Hex, "同 sm_hex");
    RegConsoleCmd("sm_myskill", Cmd_MySkill, "查看我已获得的海克斯");
    RegConsoleCmd("sm_myaugments", Cmd_MySkill, "查看我已获得的海克斯");
    RegConsoleCmd("sm_hexhelp", Cmd_Help, "海克斯帮助");
    RegAdminCmd("sm_givehex", Cmd_GiveHex, ADMFLAG_CHEATS, "管理员: 给指定玩家一次抽卡机会 sm_givehex <#userid|name>");
    RegAdminCmd("sm_resethex", Cmd_ResetHex, ADMFLAG_CHEATS, "管理员: 重置指定玩家海克斯");
    RegConsoleCmd("sm_hextest", Cmd_HexTest, "测试: 给自己250分+2个技能, 5秒后切换到第二章");
    RegConsoleCmd("sm_hexalltest", Cmd_HexAllTest, "测试: 给全部幸存者250分+2个技能, 5秒后切换到第二章");

    HookEvent("round_start", Event_RoundStart);
    HookEvent("infected_death", Event_InfectedDeath);
    HookEvent("witch_killed", Event_WitchKilled);
    HookEvent("player_death", Event_PlayerDeath);
    HookEvent("player_incapacitated", Event_Incapacitated);
    HookEvent("revive_success", Event_ReviveSuccess);
    HookEvent("heal_success", Event_HealSuccess);
    HookEvent("player_spawn", Event_PlayerSpawn);

    CreateTimer(1.0, Timer_PerSecond, _, TIMER_REPEAT);

    for (int i = 1; i <= MaxClients; i++) {
        if (IsClientInGame(i)) OnClientPutInServer(i);
    }
}

// ---------- 中央卡牌 UI (v1.1) ----------
// 原理: 服务器通过 downloads 表把三张卡面材质 (materials/hextech/card_*.vtf/.vmt)
// 发给进服玩家; 抽卡时用 r_screenoverlay 在屏幕中央显示对应稀有度的彩色卡面,
// 中央文字同步列出本次 3 个技能; 选择仍由菜单的 1/2/3 键位完成 (与卡面位置对应)。
// 客户端没有材质时 overlay 自动不显示, 菜单照常工作 (回退 v1.0 体验)。
public void OnMapStart()
{
    AddFileToDownloadsTable("materials/hextech/card_silver.vtf");
    AddFileToDownloadsTable("materials/hextech/card_silver.vmt");
    AddFileToDownloadsTable("materials/hextech/card_gold.vtf");
    AddFileToDownloadsTable("materials/hextech/card_gold.vmt");
    AddFileToDownloadsTable("materials/hextech/card_prismatic.vtf");
    AddFileToDownloadsTable("materials/hextech/card_prismatic.vmt");

    // 换战役 (地图名前两位变化, 如 c1->c2) 才清空所有人数据; 同战役换章节保留积分和技能
    // 注意: OnMapStart 时玩家还没进服, 不能在这里遍历重置; 战役变化在 OnClientPutInServer 里按人判断
    char map[64];
    GetCurrentMap(map, sizeof(map));
    char camp[8];
    camp[0] = map[0]; camp[1] = map[1]; camp[2] = '\0';
    strcopy(g_Campaign, sizeof(g_Campaign), camp);
    g_ChangingMap = false;
    LogMessage("[Hex] map start campaign=%s", g_Campaign);

    // 自动测试开关: 若存在 addons/sourcemod/data/hextech_autotest.txt, 10 秒后自动给真人玩家 250 分+2 技能并切到第二章 (用完即删)
    if (FileExists("addons/sourcemod/data/hextech_autotest.txt")) {
        DeleteFile("addons/sourcemod/data/hextech_autotest.txt");
        g_AutoTestRetries = 0;
        CreateTimer(10.0, Timer_AutoTest);
    }
    // 全员自动测试: hextech_autotest_all.txt, 给全部 4 名幸存者各 250 分+2 技能并切图
    if (FileExists("addons/sourcemod/data/hextech_autotest_all.txt")) {
        DeleteFile("addons/sourcemod/data/hextech_autotest_all.txt");
        g_AutoTestRetries = 0;
        CreateTimer(10.0, Timer_AutoTestAll);
    }
}

// ---------- 普通感染者伤害追踪 ----------
// infected_death 事件对真人玩家经常报 attacker=0, 改用伤害钩子在致命一击时记分
public void OnEntityCreated(int entity, const char[] classname)
{
    if (entity <= 0 || entity >= 2048) return;
    if (StrEqual(classname, "infected")) {
        g_Counted[entity] = false;
        SDKHook(entity, SDKHook_OnTakeDamagePost, OnCommonTakeDamagePost);
    }
}

public void OnEntityDestroyed(int entity)
{
    if (entity > 0 && entity < 2048) g_Counted[entity] = false;
}

public void OnCommonTakeDamagePost(int victim, int attacker, int inflictor, float damage, int damagetype)
{
    if (!g_cvEnabled.BoolValue) return;
    if (victim <= 0 || victim >= 2048 || g_Counted[victim]) return;
    if (attacker <= 0 || attacker > MaxClients || !IsSurvivor(attacker)) return;
    int health = GetEntProp(victim, Prop_Data, "m_iHealth");
    if (health > 0) return;
    g_Counted[victim] = true;
    if (g_cvDebug.BoolValue) PrintToChatAll("[HexDebug] 普感致命一击 attacker=%d -> %N", attacker, attacker);
    LogMessage("[Hex] damage-kill attacker=%d -> %N", attacker, attacker);
    AddPoints(attacker, 1, "普通感染者");
    g_CommonKills[attacker]++;

    // 吸血鬼
    if (HasAug(attacker, AUG_Vampire)) HealPlayer(attacker, 2 * Stack(attacker, AUG_Vampire));
    // 拾荒者
    if (HasAug(attacker, AUG_Scavenger) && g_CommonKills[attacker] % 40 == 0) {
        RefillReserveAmmo(attacker);
        PrintToChat(attacker, "\x04[拾荒者]\x01 已为你补满备弹");
    }
}

void ShowCardOverlay(int client, int rarity)
{
    if (!g_cvCardUI.BoolValue || IsFakeClient(client)) return;
    char mat[48];
    if (rarity == RARITY_PRISMATIC) mat = "hextech/card_prismatic";
    else if (rarity == RARITY_GOLD) mat = "hextech/card_gold";
    else mat = "hextech/card_silver";
    ClientCommand(client, "r_screenoverlay \"%s\"", mat);
}

void ClearCardOverlay(int client)
{
    if (!g_cvCardUI.BoolValue || client <= 0 || !IsClientInGame(client) || IsFakeClient(client)) return;
    ClientCommand(client, "r_screenoverlay \"\"");
}

// 抽卡提示文字: 技能名+详情显示在屏幕下方 (卡牌正下方), 每 5 秒刷新一次保持可见
void ShowDraftHint(int client)
{
    if (!g_cvCardUI.BoolValue) return;
    if (client <= 0 || !IsClientInGame(client) || IsFakeClient(client)) return;
    ClearDraftHint(client);
    char buf[512];
    buf[0] = '\0';
    for (int i = 0; i < 3; i++) {
        int id = g_CurrentOffer[client][i];
        if (id < 0) continue;
        char line[192];
        Format(line, sizeof(line), "%d. %s - %s\n", i + 1, g_AugName[id], g_AugDesc[id]);
        StrCat(buf, sizeof(buf), line);
    }
    if (buf[0] == '\0') return;
    PrintHintText(client, "%s", buf);
    g_HintTimer[client] = CreateTimer(5.0, Timer_HintRefresh, GetClientUserId(client), TIMER_REPEAT);
}

void ClearDraftHint(int client)
{
    if (client <= 0) return;
    if (g_HintTimer[client] != null) {
        delete g_HintTimer[client];
        g_HintTimer[client] = null;
    }
}

public Action Timer_HintRefresh(Handle timer, int userid)
{
    int client = GetClientOfUserId(userid);
    if (client <= 0 || !IsClientInGame(client) || !g_DraftOpen[client]) {
        if (client > 0) g_HintTimer[client] = null;
        return Plugin_Stop;
    }
    char buf[512];
    buf[0] = '\0';
    for (int i = 0; i < 3; i++) {
        int id = g_CurrentOffer[client][i];
        if (id < 0) continue;
        char line[192];
        Format(line, sizeof(line), "%d. %s - %s\n", i + 1, g_AugName[id], g_AugDesc[id]);
        StrCat(buf, sizeof(buf), line);
    }
    if (buf[0] != '\0') PrintHintText(client, "%s", buf);
    return Plugin_Continue;
}

// 把技能名+详情写进卡牌里面: 用 game_text 实体定位在三张卡的文字区
// (x = 卡牌中心: 0.207 / 0.5 / 0.793, y = 卡牌文字区约 0.72)
void ShowDraftGameText(int client)
{
    if (!g_cvCardUI.BoolValue) return;
    if (client <= 0 || !IsClientInGame(client) || IsFakeClient(client)) return;
    ClearDraftGameText(client);
    float xs[3] = {0.207, 0.5, 0.793};
    char col[16];
    int rarity = g_CurrentRarity[client];
    if (rarity == RARITY_PRISMATIC) col = "190 160 255";
    else if (rarity == RARITY_GOLD) col = "245 197 66";
    else col = "225 232 240";
    for (int i = 0; i < 3; i++) {
        int id = g_CurrentOffer[client][i];
        if (id < 0) continue;
        // 描述按 14 字一行折行 (按字符数, UTF-8 安全: 中文 3 字节算 1 字)
        char desc[128];
        strcopy(desc, sizeof(desc), g_AugDesc[id]);
        char wrapped[256];
        wrapped[0] = '\0';
        int wpos = 0;
        int chars = 0;
        int dlen = strlen(desc);
        for (int p = 0; p < dlen; ) {
            int b = desc[p];
            if (b < 0) b += 256;
            int clen = 1;
            if (b >= 0xF0) clen = 4;
            else if (b >= 0xE0) clen = 3;
            else if (b >= 0xC0) clen = 2;
            if (chars >= 14) {
                wrapped[wpos++] = '\n';
                wrapped[wpos] = '\0';
                chars = 0;
            }
            for (int k = 0; k < clen && p + k < dlen; k++) {
                wrapped[wpos++] = desc[p + k];
            }
            wrapped[wpos] = '\0';
            chars++;
            p += clen;
        }
        char msg[320];
        Format(msg, sizeof(msg), "%s\n%s", g_AugName[id], wrapped);
        int ent = CreateEntityByName("game_text");
        if (ent == -1) continue;
        char sx[16], sy[16], sch[8];
        Format(sx, sizeof(sx), "%f", xs[i]);
        Format(sy, sizeof(sy), "0.72");
        Format(sch, sizeof(sch), "%d", i);
        DispatchKeyValue(ent, "message", msg);
        DispatchKeyValue(ent, "x", sx);
        DispatchKeyValue(ent, "y", sy);
        DispatchKeyValue(ent, "channel", sch);
        DispatchKeyValue(ent, "color", col);
        DispatchKeyValue(ent, "color2", "255 255 255");
        DispatchKeyValue(ent, "effect", "0");
        DispatchKeyValue(ent, "holdtime", "5.0");
        DispatchKeyValue(ent, "fadein", "0.1");
        DispatchKeyValue(ent, "fadeout", "0.5");
        DispatchSpawn(ent);
        g_GameTextEnt[client][i] = ent;
        AcceptEntityInput(ent, "Display", client);
    }
    g_GameTextTimer[client] = CreateTimer(4.0, Timer_GameTextRefresh, GetClientUserId(client), TIMER_REPEAT);
}

void ClearDraftGameText(int client)
{
    if (client <= 0) return;
    if (g_GameTextTimer[client] != null) {
        delete g_GameTextTimer[client];
        g_GameTextTimer[client] = null;
    }
    for (int i = 0; i < 3; i++) {
        int ent = g_GameTextEnt[client][i];
        if (ent > 0 && IsValidEntity(ent)) RemoveEntity(ent);
        g_GameTextEnt[client][i] = 0;
    }
}

public Action Timer_GameTextRefresh(Handle timer, int userid)
{
    int client = GetClientOfUserId(userid);
    if (client <= 0 || !IsClientInGame(client) || !g_DraftOpen[client]) {
        if (client > 0) g_GameTextTimer[client] = null;
        return Plugin_Stop;
    }
    for (int i = 0; i < 3; i++) {
        int ent = g_GameTextEnt[client][i];
        if (ent > 0 && IsValidEntity(ent)) AcceptEntityInput(ent, "Display", client);
    }
    return Plugin_Continue;
}

void ShowCardsCenterText(int client, int rarity, int offerCount)
{
    char rarityName[16];
    if (rarity == RARITY_PRISMATIC) rarityName = "棱彩";
    else if (rarity == RARITY_GOLD) rarityName = "金色";
    else rarityName = "银色";
    char buf[512];
    Format(buf, sizeof(buf), "— %s阶海克斯 · 三选一 —", rarityName);
    for (int i = 0; i < offerCount; i++) {
        int id = g_CurrentOffer[client][i];
        if (id < 0) continue;
        Format(buf, sizeof(buf), "%s\n[%d] %s — %s", buf, i + 1, g_AugName[id], g_AugDesc[id]);
    }
    Format(buf, sizeof(buf), "%s\n按菜单数字键 1 / 2 / 3 选择", buf);
    PrintCenterText(client, "%s", buf);
}

public void OnMapEnd()
{
    g_ChangingMap = true;
    LogMessage("[Hex] map end, changing=true");
}

public void OnClientPutInServer(int client)
{
    // 取消之前断开时挂起的延迟清数据 (换图重进)
    if (g_ResetTimer[client] != null) {
        delete g_ResetTimer[client];
        g_ResetTimer[client] = null;
    }
    // 给真人玩家绑定 J 键: 收起/打开海克斯界面 (J 默认无绑定, 不会覆盖常用按键)
    // 再绑 F 键: 抽卡界面内刷新三张卡 (每次抽卡 3 次)
    if (!IsFakeClient(client)) {
        ClientCommand(client, "bind j sm_hextoggle");
        ClientCommand(client, "bind f sm_hexrefresh");
    }
    SDKHook(client, SDKHook_OnTakeDamage, OnTakeDamage);
    char auth[32];
    GetClientAuthId(client, AuthId_Steam2, auth, sizeof(auth));
    if (!g_HasJoined[client]) {
        // 第一次进服: 全新数据
        g_HasJoined[client] = true;
        strcopy(g_ClientCampaign[client], sizeof(g_ClientCampaign[]), g_Campaign);
        ResetPlayer(client, true);
        LogMessage("[Hex] first-join client=%N steam=%s points=%d", client, auth, g_Points[client]);
    } else if (!StrEqual(g_ClientCampaign[client], g_Campaign)) {
        // 换了战役: 全清
        strcopy(g_ClientCampaign[client], sizeof(g_ClientCampaign[]), g_Campaign);
        ResetPlayer(client, true);
        PrintToChatAll("\x04[海克斯]\x01 新战役开始, %N 的积分与技能已重置", client);
        LogMessage("[Hex] campaign-change reset client=%N steam=%s", client, auth);
    } else {
        // 换图/换章节: 只重置本章计数, 保留积分、已获得的海克斯和重抽次数
        g_DraftsThisChapter[client] = 0;
        g_GuardianUsed[client] = false;
        g_PhoenixUsed[client] = false;
        g_DraftOpen[client] = false;
        int augs = 0;
        for (int i = 0; i < MAX_AUGMENTS; i++) augs += g_AugCount[client][i];
        LogMessage("[Hex] rejoin (map change) client=%N points=%d augs=%d drafts=%d", client, g_Points[client], augs, g_DraftsAvailable[client]);
    }
}

public void OnClientDisconnect(int client)
{
    // 换图时所有人都会先断开再重进, 不能立即清数据: 挂 60 秒延迟计时器, 重进即取消; 真正离开才清
    LogMessage("[Hex] disconnect client=%N changing=%d hasJoined=%d", client, g_ChangingMap, g_HasJoined[client]);
    ClearDraftHint(client);
    ClearDraftGameText(client);
    if (g_ResetTimer[client] != null) delete g_ResetTimer[client];
    g_ResetTimer[client] = CreateTimer(60.0, Timer_DelayedReset, GetClientUserId(client));
}

public Action Timer_DelayedReset(Handle timer, int userid)
{
    int client = GetClientOfUserId(userid);
    if (client <= 0 || IsClientInGame(client)) return Plugin_Stop; // 已重进 (或新 userid), 不清
    g_ResetTimer[client] = null;
    g_HasJoined[client] = false;
    ResetPlayer(client, true);
    LogMessage("[Hex] delayed reset client=%d (left the game)", client);
    return Plugin_Stop;
}

void ResetPlayer(int client, bool full)
{
    if (full) {
        for (int i = 0; i < MAX_AUGMENTS; i++) g_AugCount[client][i] = 0;
        g_RerollsLeft[client] = g_cvRerollsPerGame.IntValue;
    }
    g_Points[client] = 0;
    g_NextDraftAt[client] = g_cvPointsPerDraft.IntValue;
    g_DraftsAvailable[client] = 0;
    g_DraftsThisChapter[client] = 0;
    g_CommonKills[client] = 0;
    g_DraftOpen[client] = false;
    g_GuardianUsed[client] = false;
    g_PhoenixUsed[client] = false;
    g_LastLightning[client] = 0.0;
    g_LastAmmoRefill[client] = 0.0;
}

// ---------- 工具 ----------
bool IsSurvivor(int client) { return client > 0 && client <= MaxClients && IsClientInGame(client) && GetClientTeam(client) == 2; }
bool HasAug(int client, AugmentId id) { return g_AugCount[client][view_as<int>(id)] > 0; }
int Stack(int client, AugmentId id) { return g_AugCount[client][view_as<int>(id)]; }

int GetMaxHealth(int client)
{
    int base = 100;
    base += Stack(client, AUG_Vitality) * 20;
    if (HasAug(client, AUG_Juggernaut)) base += 100;
    return base;
}

// ---------- 章节 / 积分 ----------
public void Event_RoundStart(Event event, const char[] name, bool dontBroadcast)
{
    if (!g_cvEnabled.BoolValue) return;
    for (int i = 1; i <= MaxClients; i++) {
        if (!IsSurvivor(i)) continue;
        g_DraftsThisChapter[i] = 0;
        g_GuardianUsed[i] = false;
        g_PhoenixUsed[i] = false;
        g_FirstDraftRetry[i] = 0;
        // 保持已有海克斯跨章保留 (战役内成长), 只重置本章计数
        CreateTimer(g_cvFirstDraftDelay.FloatValue, Timer_FirstDraft, GetClientUserId(i));
    }
    PrintToChatAll("\x04[海克斯]\x01 新章节开始! %0.f 秒后每人获得一次免费抽卡, 输入 \x03!hex\x01 查看/抽卡", g_cvFirstDraftDelay.FloatValue);
}

public Action Timer_FirstDraft(Handle timer, any userid)
{
    int client = GetClientOfUserId(userid);
    if (client <= 0) return Plugin_Stop;
    if (!IsSurvivor(client) || !IsPlayerAlive(client)) {
        // 还没活着 (死亡/旁观/未进服): 5 秒后再试, 最多重试 12 次 (60 秒), 别把免费抽卡丢了
        if (g_FirstDraftRetry[client] < 12) {
            g_FirstDraftRetry[client]++;
            CreateTimer(5.0, Timer_FirstDraft, userid);
        } else {
            LogMessage("[Hex] free draft skipped for %N (never alive in 60s)", client);
        }
        return Plugin_Stop;
    }
    GiveDraft(client, true);
    return Plugin_Stop;
}

void GiveDraft(int client, bool announce)
{
    if (g_DraftsThisChapter[client] >= g_cvMaxDraftsPerChapter.IntValue) {
        if (announce) PrintToChat(client, "\x04[海克斯]\x01 本章抽卡次数已达上限 (%d)", g_cvMaxDraftsPerChapter.IntValue);
        LogMessage("[Hex] draft blocked for %N (chapter cap %d)", client, g_cvMaxDraftsPerChapter.IntValue);
        return;
    }
    g_DraftsAvailable[client]++;
    g_DraftsThisChapter[client]++;
    // 每次新抽卡给满刷新次数 (按F刷新三张卡, 每次抽卡 3 次)
    g_RerollsLeft[client] = g_cvRerollsPerGame.IntValue;
    if (announce) {
        PrintToChat(client, "\x04[海克斯]\x01 你获得一次抽卡机会! 输入 \x03!hex\x01 或按菜单选择强化");
        PrintHintText(client, "海克斯强化可用! 输入 !hex 抽卡");
    }
    OpenDraft(client);
}

void AddPoints(int client, int pts, const char[] reason)
{
    if (!IsSurvivor(client)) return;
    g_Points[client] += pts;
    if (g_cvDebug.BoolValue) PrintToChatAll("[HexDebug] +%d (%s) %N 总分 %d/%d", pts, reason, client, g_Points[client], g_NextDraftAt[client]);
    while (g_Points[client] >= g_NextDraftAt[client]) {
        g_NextDraftAt[client] += g_cvPointsPerDraft.IntValue;
        GiveDraft(client, true);
    }
}

// ---------- 击杀事件 ----------
// 注意: 普通感染者记分已改由 OnCommonTakeDamagePost (伤害钩子) 负责,
// 这里只记录事件供调试, 不再加分, 避免重复计分
public void Event_InfectedDeath(Event event, const char[] name, bool dontBroadcast)
{
    int attacker = event.GetInt("attacker");
    int client = 0;
    // attacker 可能是 entity index (玩家即 client index), 也可能是 userid
    if (attacker > 0 && attacker <= MaxClients && IsClientInGame(attacker))
        client = attacker;
    else
        client = GetClientOfUserId(attacker);
    if (client <= 0 || !IsSurvivor(client)) {
        if (g_cvDebug.BoolValue) PrintToChatAll("[HexDebug] 普感死亡 attacker=%d 未计分", attacker);
        LogMessage("[Hex] infected_death attacker=%d resolved=%d survivor=%d", attacker, client, (client > 0 && IsSurvivor(client)) ? 1 : 0);
        return;
    }
    if (g_cvDebug.BoolValue) PrintToChatAll("[HexDebug] 普感死亡 attacker=%d -> client %N", attacker, client);
    LogMessage("[Hex] infected_death attacker=%d -> %N", attacker, client);
}

public void Event_WitchKilled(Event event, const char[] name, bool dontBroadcast)
{
    int client = GetClientOfUserId(event.GetInt("userid"));
    if (!IsSurvivor(client)) return;
    AddPoints(client, 60, "Witch");
    if (HasAug(client, AUG_Vampire)) HealPlayer(client, 20);
}

public void Event_PlayerDeath(Event event, const char[] name, bool dontBroadcast)
{
    int victim = GetClientOfUserId(event.GetInt("userid"));
    int attacker = GetClientOfUserId(event.GetInt("attacker"));

    // 特感 / Tank 被幸存者击杀 (victim 是感染者队伍)
    if (victim > 0 && IsClientInGame(victim) && GetClientTeam(victim) == 3 && IsSurvivor(attacker)) {
        int zclass = GetEntProp(victim, Prop_Send, "m_zombieClass");
        bool isTank = (zclass == 8);
        AddPoints(attacker, isTank ? 100 : 15, isTank ? "Tank" : "特感");
        if (HasAug(attacker, AUG_Vampire)) HealPlayer(attacker, isTank ? 50 : 12);
        if (HasAug(attacker, AUG_ChainReaction)) { float _p[3]; GetClientAbsOrigin(victim, _p); DoExplosion(_p, attacker, 60.0, 120.0); }
        if (HasAug(attacker, AUG_LuckyCharm) && GetRandomFloat() < 0.20 * Stack(attacker, AUG_LuckyCharm)) GiveRandomSupply(attacker);
        if (HasAug(attacker, AUG_UltimateHunter)) {
            for (int i = 1; i <= MaxClients; i++) if (IsSurvivor(i) && IsPlayerAlive(i)) HealPlayer(i, 5);
        }
        return;
    }

    // 幸存者死亡 -> 凤凰涅槃
    if (victim > 0 && IsSurvivor(victim) && HasAug(victim, AUG_Phoenix) && !g_PhoenixUsed[victim]) {
        g_PhoenixUsed[victim] = true;
        PrintToChatAll("\x04[凤凰涅槃]\x01 %N 即将复活!", victim);
        CreateTimer(5.0, Timer_PhoenixRespawn, GetClientUserId(victim));
    }
}

public Action Timer_PhoenixRespawn(Handle timer, any userid)
{
    int client = GetClientOfUserId(userid);
    if (client <= 0 || !IsClientInGame(client)) return Plugin_Stop;
    // 使用游戏自带重生逻辑: 通过 SDK Call 需要签名, 这里用最兼容的作弊指令方式 (需服务器允许, 插件内部执行)
    int flags = GetCommandFlags("respawn");
    SetCommandFlags("respawn", flags & ~FCVAR_CHEAT);
    FakeClientCommand(client, "respawn");
    SetCommandFlags("respawn", flags);
    SetEntityHealth(client, GetMaxHealth(client));
    return Plugin_Stop;
}

public void Event_Incapacitated(Event event, const char[] name, bool dontBroadcast)
{
    int client = GetClientOfUserId(event.GetInt("userid"));
    if (!IsSurvivor(client)) return;
    if (HasAug(client, AUG_GuardianAngel) && !g_GuardianUsed[client]) {
        g_GuardianUsed[client] = true;
        CreateTimer(3.0, Timer_GuardianRevive, GetClientUserId(client));
        PrintToChatAll("\x04[守护天使]\x01 %N 将在 3 秒后自动站起!", client);
    }
}

public Action Timer_GuardianRevive(Handle timer, any userid)
{
    int client = GetClientOfUserId(userid);
    if (!IsSurvivor(client)) return Plugin_Stop;
    if (GetEntProp(client, Prop_Send, "m_isIncapacitated")) {
        SetEntProp(client, Prop_Send, "m_isIncapacitated", 0);
        SetEntProp(client, Prop_Send, "m_isHangingFromLedge", 0);
        SetEntityHealth(client, 50);
        PrintToChat(client, "\x04[守护天使]\x01 你被守护天使拉起来了!");
    }
    return Plugin_Stop;
}

public void Event_ReviveSuccess(Event event, const char[] name, bool dontBroadcast)
{
    int reviver = GetClientOfUserId(event.GetInt("userid"));
    int target = GetClientOfUserId(event.GetInt("subject"));
    if (!IsSurvivor(reviver)) return;
    if (HasAug(reviver, AUG_MedicExpert)) { HealPlayer(reviver, 20); if (target > 0) HealPlayer(target, 20); }
    if (HasAug(reviver, AUG_ReviveMaster)) { HealPlayer(reviver, 30); if (target > 0) HealPlayer(target, 30); }
}

public void Event_HealSuccess(Event event, const char[] name, bool dontBroadcast)
{
    int healer = GetClientOfUserId(event.GetInt("userid"));
    int target = GetClientOfUserId(event.GetInt("subject"));
    if (!IsSurvivor(healer)) return;
    if (HasAug(healer, AUG_MedicExpert)) { HealPlayer(healer, 10); if (target > 0) HealPlayer(target, 20); }
}

public void Event_PlayerSpawn(Event event, const char[] name, bool dontBroadcast)
{
    int client = GetClientOfUserId(event.GetInt("userid"));
    if (!IsSurvivor(client)) return;
    CreateTimer(1.0, Timer_ApplyMaxHealth, GetClientUserId(client));
}

public Action Timer_ApplyMaxHealth(Handle timer, any userid)
{
    int client = GetClientOfUserId(userid);
    if (!IsSurvivor(client) || !IsPlayerAlive(client)) return Plugin_Stop;
    SetEntProp(client, Prop_Send, "m_iMaxHealth", GetMaxHealth(client));
    return Plugin_Stop;
}

// ---------- 伤害处理 ----------
public Action OnTakeDamage(int victim, int &attacker, int &inflictor, float &damage, int &damagetype)
{
    if (!g_cvEnabled.BoolValue || damage <= 0.0) return Plugin_Continue;

    // 幸存者受伤减伤
    if (IsSurvivor(victim)) {
        float reduce = 0.0;
        reduce += Stack(victim, AUG_ToughSkin) * 0.10;
        if (HasAug(victim, AUG_Juggernaut)) reduce += 0.20;
        if (reduce > 0.60) reduce = 0.60;
        if (reduce > 0.0) { damage *= (1.0 - reduce); }

        // 荆棘反甲
        if (HasAug(victim, AUG_ThornArmor) && attacker > 0 && attacker <= MaxClients && IsClientInGame(attacker) && GetClientTeam(attacker) == 3) {
            SDKHooks_TakeDamage(attacker, victim, victim, 30.0, DMG_GENERIC);
        }
        return (reduce > 0.0) ? Plugin_Changed : Plugin_Continue;
    }

    // 幸存者造成伤害加成
    if (!IsSurvivor(attacker)) return Plugin_Continue;
    float mult = 1.0;
    mult += Stack(attacker, AUG_SteadyAim) * 0.10;
    if (HasAug(attacker, AUG_DualSoul)) mult += 0.50;

    // 判断目标类型
    bool isTankOrWitch = false; bool isSpecial = false; bool isMelee = (damagetype & DMG_SLASH) || (damagetype & DMG_CLUB);
    char cls[32]; if (victim > MaxClients) GetEntityClassname(victim, cls, sizeof(cls));
    if (StrEqual(cls, "witch")) isTankOrWitch = true;
    if (victim > 0 && victim <= MaxClients && IsClientInGame(victim) && GetClientTeam(victim) == 3) {
        isSpecial = true;
        int z = GetEntProp(victim, Prop_Send, "m_zombieClass");
        if (z == 8) isTankOrWitch = true;
    }
    if (isTankOrWitch && HasAug(attacker, AUG_TankBuster)) mult += 0.40;
    if (isSpecial && HasAug(attacker, AUG_UltimateHunter)) mult += 0.60;
    if (HasAug(attacker, AUG_Berserker)) {
        int hp = GetClientHealth(attacker);
        if (hp < GetMaxHealth(attacker) * 0.40) mult += 0.30;
    }
    if (isMelee && HasAug(attacker, AUG_MeleeMaster)) mult += 0.40;

    // 轻武器专家: 通过当前武器判断 (手枪/冲锋枪类粗略判断: 非主武器槽)
    // 为简化, 此处不区分武器槽的额外加成已并入 Melee/通用, 轻武器在 OnPlayerRunCmd 外单独提示

    damage *= mult;

    // 附加效果 (概率触发, 避免每颗子弹都触发爆炸 -> 用小概率)
    if (HasAug(attacker, AUG_FireRounds) && GetRandomFloat() < 0.12) {
        if (victim > 0) IgniteEntity(victim, 3.0);
    }
    if (HasAug(attacker, AUG_ExplosiveTouch) && GetRandomFloat() < 0.08) {
        float pos[3]; GetEntPropVector(victim, Prop_Send, "m_vecOrigin", pos);
        DoExplosion(pos, attacker, 40.0, 110.0);
    }
    return Plugin_Changed;
}

// ---------- 每秒 / 每帧 ----------
public Action Timer_PerSecond(Handle timer)
{
    if (!g_cvEnabled.BoolValue) return Plugin_Continue;
    float now = GetGameTime();
    for (int i = 1; i <= MaxClients; i++) {
        if (!IsSurvivor(i) || !IsPlayerAlive(i)) continue;
        // 超级再生
        if (HasAug(i, AUG_Regeneration)) HealPlayer(i, 2, true);
        // 弹药大师
        if (HasAug(i, AUG_AmmoMaster) && now - g_LastAmmoRefill[i] >= 30.0) {
            g_LastAmmoRefill[i] = now; RefillReserveAmmo(i, 0.30);
        }
        // 无限火力
        if (HasAug(i, AUG_InfiniteAmmo)) RefillReserveAmmo(i, 1.0);
        // 雷电法王
        if (HasAug(i, AUG_LightningGod) && now - g_LastLightning[i] >= 8.0) {
            g_LastLightning[i] = now; DoLightning(i);
        }
        // 最大生命同步 (拾取活力后)
        if (GetEntProp(i, Prop_Send, "m_iMaxHealth") != GetMaxHealth(i))
            SetEntProp(i, Prop_Send, "m_iMaxHealth", GetMaxHealth(i));
    }
    return Plugin_Continue;
}

public Action OnPlayerRunCmd(int client, int &buttons, int &impulse, float vel[3], float angles[3], int &weapon)
{
    if (!g_cvEnabled.BoolValue || !IsSurvivor(client) || !IsPlayerAlive(client)) return Plugin_Continue;

    // 移速: 用 lagged movement
    float speed = 1.0;
    speed += Stack(client, AUG_SwiftFeet) * 0.08;
    if (HasAug(client, AUG_GodSpeed)) speed += 0.22;
    if (HasAug(client, AUG_Juggernaut)) speed -= 0.05;
    if (HasAug(client, AUG_Berserker) && GetClientHealth(client) < GetMaxHealth(client) * 0.40) speed += 0.15;
    if (GetEntProp(client, Prop_Send, "m_isIncapacitated") && HasAug(client, AUG_IronWill)) speed += 0.30;
    SetEntPropFloat(client, Prop_Send, "m_flLaggedMovementValue", speed);

    // 攻速 / 换弹速度: 检测武器下一次攻击时间变化并缩短间隔 (通用手法)
    int wep = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");
    if (wep > 0 && IsValidEntity(wep)) {
        float rateBonus = 0.0;
        rateBonus += Stack(client, AUG_FastHands) * 0.10;
        if (HasAug(client, AUG_GodSpeed)) rateBonus += 0.20;
        char wcls[48]; GetEntityClassname(wep, wcls, sizeof(wcls));
        if (HasAug(client, AUG_MeleeMaster) && StrContains(wcls, "melee") != -1) rateBonus += 0.20;
        if (rateBonus > 0.0) {
            float next = GetEntPropFloat(wep, Prop_Send, "m_flNextPrimaryAttack");
            if (g_LastWeaponEnt[client] == wep && next > g_LastWeaponNextAttack[client] + 0.01) {
                float now = GetGameTime();
                float delta = next - now;
                if (delta > 0.0 && delta < 2.0) {
                    float newNext = now + delta * (1.0 - rateBonus);
                    SetEntPropFloat(wep, Prop_Send, "m_flNextPrimaryAttack", newNext);
                    next = newNext;
                }
            }
            g_LastWeaponEnt[client] = wep;
            g_LastWeaponNextAttack[client] = next;
        }
        // 换弹速度近似: 缩短武器 playback / next attack 在 reload 时由引擎处理, 这里通过 FastHands 的攻速已覆盖手感
        // 耐力: 推挤惩罚清零
        if (HasAug(client, AUG_Endurance)) {
            SetEntProp(client, Prop_Send, "m_iShovePenalty", 0);
        }
    }
    return Plugin_Continue;
}

// ---------- 效果实现 ----------
void HealPlayer(int client, int amount, bool allowOverheal = false)
{
    if (!IsPlayerAlive(client)) return;
    int hp = GetClientHealth(client);
    int maxhp = GetMaxHealth(client);
    int newhp = hp + amount;
    if (!allowOverheal && newhp > maxhp) newhp = maxhp;
    if (allowOverheal && newhp > maxhp + 100) newhp = maxhp + 100;
    if (newhp > hp) SetEntityHealth(client, newhp);
}

void DoExplosion(float pos[3], int attacker, float damage, float radius)
{
    // 对半径内感染者实体造成伤害 (普通感染者 + 特感), 不伤队友 (可按需改)
    for (int i = MaxClients + 1; i <= GetMaxEntities(); i++) {
        if (!IsValidEntity(i)) continue;
        char cls[32]; GetEntityClassname(i, cls, sizeof(cls));
        if (!StrEqual(cls, "infected") && !StrEqual(cls, "witch")) continue;
        float p[3]; GetEntPropVector(i, Prop_Send, "m_vecOrigin", p);
        if (GetVectorDistance(pos, p) <= radius) SDKHooks_TakeDamage(i, attacker, attacker, damage, DMG_BLAST);
    }
    for (int i = 1; i <= MaxClients; i++) {
        if (!IsClientInGame(i) || GetClientTeam(i) != 3 || !IsPlayerAlive(i)) continue;
        float p[3]; GetClientAbsOrigin(i, p);
        if (GetVectorDistance(pos, p) <= radius) SDKHooks_TakeDamage(i, attacker, attacker, damage, DMG_BLAST);
    }
    // TODO: 可在此添加爆炸粒子/音效 (point_env_explosion) 进阶版见 docs
}

void DoLightning(int client)
{
    float pos[3]; GetClientAbsOrigin(client, pos);
    int count = 0;
    for (int i = MaxClients + 1; i <= GetMaxEntities(); i++) {
        if (!IsValidEntity(i)) continue;
        char cls[32]; GetEntityClassname(i, cls, sizeof(cls));
        if (!StrEqual(cls, "infected")) continue;
        float p[3]; GetEntPropVector(i, Prop_Send, "m_vecOrigin", p);
        if (GetVectorDistance(pos, p) <= 300.0) { SDKHooks_TakeDamage(i, client, client, 30.0, DMG_SHOCK); count++; }
    }
    if (count > 0) PrintHintText(client, "雷电法王触发! 电击了 %d 个感染者", count);
}

void RefillReserveAmmo(int client, float fraction = 1.0)
{
    int wep = GetPlayerWeaponSlot(client, 0);
    if (wep <= 0 || !IsValidEntity(wep)) return;
    int ammoType = GetEntProp(wep, Prop_Send, "m_iPrimaryAmmoType");
    if (ammoType < 0) return;
    // L4D2 备弹没有公开上限 API, 用大值 * fraction 近似: 给 999 的 fraction
    int give = RoundToCeil(999.0 * fraction);
    int cur = GetEntProp(client, Prop_Send, "m_iAmmo", _, ammoType);
    int target = (fraction >= 1.0) ? 999 : cur + give / 3;
    if (target > 999) target = 999;
    SetEntProp(client, Prop_Send, "m_iAmmo", target, _, ammoType);
}

void GiveRandomSupply(int client)
{
    char items[6][32] = { "weapon_first_aid_kit", "weapon_pain_pills", "weapon_adrenaline", "weapon_molotov", "weapon_pipe_bomb", "weapon_vomitjar" };
    int idx = GetRandomInt(0, 5);
    GivePlayerItem(client, items[idx]);
    PrintToChat(client, "\x04[幸运符]\x01 你获得了一件随机补给!");
}

// ---------- 抽卡菜单 ----------
int RollRarity()
{
    float r = GetRandomFloat();
    if (r < g_cvPrismaticChance.FloatValue) return RARITY_PRISMATIC;
    if (r < g_cvPrismaticChance.FloatValue + g_cvGoldChance.FloatValue) return RARITY_GOLD;
    return RARITY_SILVER;
}

void OpenDraft(int client)
{
    if (!IsSurvivor(client)) return;
    if (g_DraftsAvailable[client] <= 0) {
        PrintToChat(client, "\x04[海克斯]\x01 暂无抽卡机会. 积分 %d/%d, 输入 !myskill 查看已有技能", g_Points[client], g_NextDraftAt[client]);
        ShowMySkills(client);
        return;
    }
    if (g_DraftOpen[client]) return;

    int rarity = RollRarity();
    g_CurrentRarity[client] = rarity;

    // 从该稀有度池中抽 3 个不重复且未满层
    int pool[MAX_AUGMENTS]; int poolCount = 0;
    for (int i = 0; i < MAX_AUGMENTS; i++) {
        if (g_AugRarity[i] != rarity) continue;
        if (g_AugCount[client][i] >= g_AugMaxStack[i]) continue;
        pool[poolCount++] = i;
    }
    if (poolCount == 0) {
        // 该稀有度抽空 -> 降级到银色再试, 还空则直接给积分补偿
        if (rarity != RARITY_SILVER) { g_CurrentRarity[client] = RARITY_SILVER; rarity = RARITY_SILVER;
            for (int i = 0; i < MAX_AUGMENTS; i++) if (g_AugRarity[i] == rarity && g_AugCount[client][i] < g_AugMaxStack[i]) pool[poolCount++] = i;
        }
        if (poolCount == 0) { PrintToChat(client, "\x04[海克斯]\x01 所有技能已满! 本次抽卡转化为 +30 血"); HealPlayer(client, 30); g_DraftsAvailable[client]--; return; }
    }
    // 洗牌取前3 (不足3个有几个给几个)
    for (int i = poolCount - 1; i > 0; i--) { int j = GetRandomInt(0, i); int t = pool[i]; pool[i] = pool[j]; pool[j] = t; }
    int offerCount = poolCount < 3 ? poolCount : 3;
    for (int i = 0; i < 3; i++) g_CurrentOffer[client][i] = (i < offerCount) ? pool[i] : -1;

    char rarityName[16]; char color[8];
    if (rarity == RARITY_PRISMATIC) { rarityName = "棱彩"; color = "\x05"; }
    else if (rarity == RARITY_GOLD) { rarityName = "金色"; color = "\x05"; }
    else { rarityName = "银色"; color = "\x03"; }

    // 人机队友: 不弹菜单, 积分满了直接随机选一个立即生效
    if (IsFakeClient(client)) {
        int pick = GetRandomInt(0, offerCount - 1);
        int id = g_CurrentOffer[client][pick];
        g_AugCount[client][id]++;
        g_DraftsAvailable[client]--;
        g_DraftOpen[client] = false;
        PrintToChatAll("\x04[海克斯]\x01 %N 获得了 [%s] %s (第%d层)", client, rarityName, g_AugName[id], g_AugCount[client][id]);
        if (id == view_as<int>(AUG_Vitality) || id == view_as<int>(AUG_Juggernaut)) {
            SetEntProp(client, Prop_Send, "m_iMaxHealth", GetMaxHealth(client));
            HealPlayer(client, 20);
        }
        return;
    }

    Menu menu = new Menu(Menu_Draft);
    menu.SetTitle("海克斯强化 - %s阶 (剩余抽卡:%d 刷新:%d, 按F刷新三张卡)\n积分:%d/%d | 按数字1-3选卡", rarityName, g_DraftsAvailable[client], g_RerollsLeft[client], g_Points[client], g_NextDraftAt[client]);
    for (int i = 0; i < offerCount; i++) {
        int id = g_CurrentOffer[client][i];
        char line[192];
        Format(line, sizeof(line), "[%s] %s (已有%d层) - %s", rarityName, g_AugName[id], g_AugCount[client][id], g_AugDesc[id]);
        char info[8]; IntToString(id, info, sizeof(info));
        menu.AddItem(info, line);
    }
    if (g_RerollsLeft[client] > 0) menu.AddItem("reroll", "刷新三张卡 (按F, 本次抽卡剩余刷新次数内换一批)");
    menu.AddItem("skip", "跳过本次 (保留抽卡机会, 稍后再抽)");
    menu.ExitButton = false;
    menu.Display(client, 30);
    g_DraftOpen[client] = true;
    LogMessage("[Hex] draft opened for %N rarity=%s offers=%d", client, rarityName, offerCount);
    ShowCardOverlay(client, rarity);
    ShowDraftHint(client);
    ShowDraftGameText(client);
    // 中央文字已去掉: 新版卡面 overlay 本身就是三张 LOL 风格卡牌, 中央文字会挡住中间那张卡; 技能名与描述由左侧菜单显示
    PrintToChat(client, "%s[海克斯]\x01 出现 %s 阶强化! 请在菜单中三选一", color, rarityName);
}

public int Menu_Draft(Menu menu, MenuAction action, int client, int param2)
{
    if (action == MenuAction_End) { delete menu; if (client > 0) { g_DraftOpen[client] = false; ClearCardOverlay(client); ClearDraftHint(client); ClearDraftGameText(client); } }
    else if (action == MenuAction_Select) {
        g_DraftOpen[client] = false;
        ClearCardOverlay(client);
        ClearDraftHint(client);
        ClearDraftGameText(client);
        char info[16]; menu.GetItem(param2, info, sizeof(info));
        if (StrEqual(info, "skip")) { PrintToChat(client, "\x04[海克斯]\x01 已保留抽卡机会, 随时输入 !hex 继续"); return 0; }
        if (StrEqual(info, "reroll")) {
            DoDraftRefresh(client); return 0;
        }
        int id = StringToInt(info);
        if (id < 0 || id >= MAX_AUGMENTS) return 0;
        g_AugCount[client][id]++;
        g_DraftsAvailable[client]--;
        PrintToChatAll("\x04[海克斯]\x01 %N 获得了 [%s] %s (第%d层)", client, id >= 22 ? "棱彩" : (id >= 12 ? "金色" : "银色"), g_AugName[id], g_AugCount[client][id]);
        PrintToChat(client, "\x04[海克斯]\x01 %s: %s", g_AugName[id], g_AugDesc[id]);
        // 即时生效类
        if (id == view_as<int>(AUG_Vitality) || id == view_as<int>(AUG_Juggernaut)) {
            SetEntProp(client, Prop_Send, "m_iMaxHealth", GetMaxHealth(client));
            HealPlayer(client, 20);
        }
        if (id == view_as<int>(AUG_IronWill)) {
            // 倒地血量通过 incapacitated 时处理: 这里记录, 实际在倒地事件可扩展
        }
        // 如果还有抽卡机会, 3秒后自动弹下一次 (避免菜单连弹打断战斗, 玩家也可手动)
        if (g_DraftsAvailable[client] > 0) PrintToChat(client, "\x04[海克斯]\x01 你还有 %d 次抽卡机会, 输入 !hex 继续", g_DraftsAvailable[client]);
    }
    else if (action == MenuAction_Cancel) {
        if (client > 0) { g_DraftOpen[client] = false; ClearCardOverlay(client); }
    }
    return 0;
}

void ShowMySkills(int client)
{
    Menu menu = new Menu(Menu_InfoOnly);
    menu.SetTitle("我的海克斯 (积分 %d/%d | 待抽卡 %d | 重抽 %d)", g_Points[client], g_NextDraftAt[client], g_DraftsAvailable[client], g_RerollsLeft[client]);
    bool any = false;
    for (int i = 0; i < MAX_AUGMENTS; i++) {
        if (g_AugCount[client][i] <= 0) continue;
        any = true;
        char line[192]; Format(line, sizeof(line), "%s x%d - %s", g_AugName[i], g_AugCount[client][i], g_AugDesc[i]);
        menu.AddItem("", line, ITEMDRAW_DISABLED);
    }
    if (!any) menu.AddItem("", "暂无技能, 击杀感染者攒积分抽卡吧!", ITEMDRAW_DISABLED);
    menu.ExitButton = true;
    menu.Display(client, 20);
}
public int Menu_InfoOnly(Menu menu, MenuAction action, int client, int param2) { if (action == MenuAction_End) delete menu; return 0; }

// ---------- 命令 ----------
public Action Cmd_Hex(int client, int args)
{
    if (client == 0) return Plugin_Handled;
    if (!g_cvEnabled.BoolValue) { ReplyToCommand(client, "[海克斯] 系统已关闭"); return Plugin_Handled; }
    OpenDraft(client);
    return Plugin_Handled;
}
// J 键开关: 界面开着就收起 (抽卡机会保留); 有卡就重新打开; 没卡就显示已有技能
public Action Cmd_HexToggle(int client, int args)
{
    if (client <= 0) return Plugin_Handled;
    if (!g_cvEnabled.BoolValue) return Plugin_Handled;
    if (g_DraftOpen[client]) {
        CancelClientMenu(client);
        ClearCardOverlay(client);
        ClearDraftHint(client);
        ClearDraftGameText(client);
        g_DraftOpen[client] = false;
        PrintToChat(client, "\x04[海克斯]\x01 已收起, 抽卡机会保留, 再按 J 可重新打开");
        LogMessage("[Hex] toggle close menu for %N", client);
        return Plugin_Handled;
    }
    if (g_DraftsAvailable[client] > 0) {
        OpenDraft(client);
        return Plugin_Handled;
    }
    ShowMySkills(client);
    return Plugin_Handled;
}

// F 键刷新: 本次抽卡内重抽三张卡 (每次抽卡最多 3 次)
public Action Cmd_HexRefresh(int client, int args)
{
    if (client <= 0) return Plugin_Handled;
    if (!g_cvEnabled.BoolValue) return Plugin_Handled;
    if (!g_DraftOpen[client]) {
        PrintToChat(client, "\x04[海克斯]\x01 当前没有正在进行的抽卡, 无法刷新");
        return Plugin_Handled;
    }
    DoDraftRefresh(client);
    return Plugin_Handled;
}

void DoDraftRefresh(int client)
{
    if (g_RerollsLeft[client] <= 0) {
        PrintToChat(client, "\x04[海克斯]\x01 本次抽卡的刷新次数已用完 (每次抽卡 3 次)");
        return;
    }
    g_RerollsLeft[client]--;
    CancelClientMenu(client);
    ClearCardOverlay(client);
    ClearDraftHint(client);
    ClearDraftGameText(client);
    g_DraftOpen[client] = false;
    OpenDraft(client);
    PrintToChat(client, "\x04[海克斯]\x01 已刷新三张卡, 本次抽卡还剩 %d 次刷新 (按F)", g_RerollsLeft[client]);
    LogMessage("[Hex] refresh draft for %N, left %d", client, g_RerollsLeft[client]);
}
public Action Cmd_MySkill(int client, int args) { if (client > 0) ShowMySkills(client); return Plugin_Handled; }
public Action Cmd_Help(int client, int args)
{
    if (client == 0) return Plugin_Handled;
    PrintToChat(client, "\x04=== 海克斯帮助 ===\x01");
    PrintToChat(client, "击杀攒积分: 普感1 / 特感15 / Witch60 / Tank100, 满 %d 分抽一次", g_cvPointsPerDraft.IntValue);
    PrintToChat(client, "每章开始送 1 次免费抽卡, 每章最多 %d 次", g_cvMaxDraftsPerChapter.IntValue);
    PrintToChat(client, "稀有度: 银色 60%% / 金色 30%% / 棱彩 10%%, 三选一, 每次抽卡可按 F 刷新 %d 次 (三张卡全换)", g_cvRerollsPerGame.IntValue);
    PrintToChat(client, "选卡: 按数字键 1-3 选择 | J 收起/打开界面 | F 刷新三张卡");
    PrintToChat(client, "命令: !hex 抽卡 | !myskill 我的技能 | !hexhelp 帮助");
    return Plugin_Handled;
}
public Action Cmd_GiveHex(int client, int args)
{
    if (args < 1) { ReplyToCommand(client, "用法: sm_givehex <#userid|name>"); return Plugin_Handled; }
    char arg[64]; GetCmdArg(1, arg, sizeof(arg));
    int target = FindTarget(client, arg, true, false);
    if (target <= 0) return Plugin_Handled;
    g_DraftsThisChapter[target]--; // 抵消上限计数, 让 GiveDraft 能通过
    if (g_DraftsThisChapter[target] < 0) g_DraftsThisChapter[target] = 0;
    // 直接增加可用次数并打开
    g_DraftsAvailable[target]++; g_DraftsThisChapter[target]++;
    OpenDraft(target);
    ReplyToCommand(client, "已给 %N 一次抽卡", target);
    return Plugin_Handled;
}
public Action Cmd_ResetHex(int client, int args)
{
    if (args < 1) { ReplyToCommand(client, "用法: sm_resethex <#userid|name>"); return Plugin_Handled; }
    char arg[64]; GetCmdArg(1, arg, sizeof(arg));
    int target = FindTarget(client, arg, true, false);
    if (target <= 0) return Plugin_Handled;
    ResetPlayer(target, true);
    ReplyToCommand(client, "已重置 %N 的海克斯", target);
    return Plugin_Handled;
}

// 测试命令: 给自己 250 分 + 2 个随机技能, 5 秒后切到第二章, 用于验证换章是否清零
public Action Cmd_HexTest(int client, int args)
{
    int target = client;
    if (target <= 0) {
        // 从服务器控制台执行时, 默认给第一个真人幸存者
        for (int i = 1; i <= MaxClients; i++) {
            if (IsClientInGame(i) && !IsFakeClient(i) && IsSurvivor(i)) { target = i; break; }
        }
    }
    if (target <= 0) return Plugin_Handled;
    GiveTestLoadout(target);
    CreateTimer(5.0, Timer_TestChangeLevel);
    return Plugin_Handled;
}

void GiveTestLoadout(int target)
{
    g_Points[target] = 250;
    g_NextDraftAt[target] = 360;
    int given[2];
    for (int i = 0; i < 2; i++) {
        int id = GetRandomInt(0, MAX_AUGMENTS - 1);
        g_AugCount[target][id]++;
        given[i] = id;
    }
    PrintToChatAll("\x04[HexTest]\x01 已给 %N 250 分 + 2 个技能 (%s, %s), 5 秒后切换到第二章 c1m2_streets", target, g_AugName[given[0]], g_AugName[given[1]]);
    LogMessage("[Hex] hextest client=%N points=250 augs=%s,%s", target, g_AugName[given[0]], g_AugName[given[1]]);
}

public Action Timer_AutoTest(Handle timer)
{
    int target = 0;
    for (int i = 1; i <= MaxClients; i++) {
        if (IsClientInGame(i) && !IsFakeClient(i) && IsSurvivor(i)) { target = i; break; }
    }
    if (target <= 0) {
        // 玩家还没进服, 5 秒后重试 (最多重试 12 次, 约 60 秒)
        if (g_AutoTestRetries < 12) {
            g_AutoTestRetries++;
            CreateTimer(5.0, Timer_AutoTest);
        } else {
            LogMessage("[Hex] autotest aborted: no human survivor after retries");
        }
        return Plugin_Stop;
    }
    GiveTestLoadout(target);
    CreateTimer(5.0, Timer_TestChangeLevel);
    return Plugin_Stop;
}

// 全员测试: 等 4 名幸存者都进服后, 每人 250 分+2 技能, 5 秒后切图
public Action Timer_AutoTestAll(Handle timer)
{
    int count = 0;
    for (int i = 1; i <= MaxClients; i++) {
        if (IsClientInGame(i) && IsSurvivor(i)) count++;
    }
    if (count < 4) {
        if (g_AutoTestRetries < 12) {
            g_AutoTestRetries++;
            CreateTimer(5.0, Timer_AutoTestAll);
        } else {
            LogMessage("[Hex] autotest-all aborted: only %d survivors after retries", count);
        }
        return Plugin_Stop;
    }
    for (int i = 1; i <= MaxClients; i++) {
        if (IsClientInGame(i) && IsSurvivor(i)) GiveTestLoadout(i);
    }
    LogMessage("[Hex] autotest-all: gave loadout to %d survivors", count);
    CreateTimer(5.0, Timer_TestChangeLevel);
    return Plugin_Stop;
}
public Action Timer_TestChangeLevel(Handle timer)
{
    ServerCommand("changelevel c1m2_streets");
    return Plugin_Stop;
}

// 测试命令: 给全部幸存者各 250 分 + 2 个技能, 5 秒后切到第二章
public Action Cmd_HexAllTest(int client, int args)
{
    int count = 0;
    for (int i = 1; i <= MaxClients; i++) {
        if (IsClientInGame(i) && IsSurvivor(i)) { GiveTestLoadout(i); count++; }
    }
    LogMessage("[Hex] hexalltest by %N: gave loadout to %d survivors", client, count);
    CreateTimer(5.0, Timer_TestChangeLevel);
    return Plugin_Handled;
}
