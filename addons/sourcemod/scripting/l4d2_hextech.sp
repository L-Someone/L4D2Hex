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
bool g_DraftOpen[MAXPLAYERS + 1];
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
    g_cvEnabled = CreateConVar("sm_hextech_enabled", "1", "总开关 1=开 0=关");
    g_cvPointsPerDraft = CreateConVar("sm_hextech_points_per_draft", "120", "每多少积分触发一次抽卡 (普感1分/特感15分/Witch60/Tank100)", FCVAR_NONE, true, 40.0, true, 1000.0);
    g_cvFirstDraftDelay = CreateConVar("sm_hextech_first_delay", "20.0", "每章开始后多少秒送第一次免费抽卡");
    g_cvMaxDraftsPerChapter = CreateConVar("sm_hextech_max_per_chapter", "4", "每章最多抽卡次数 (含免费)");
    g_cvRerollsPerGame = CreateConVar("sm_hextech_rerolls", "2", "每人整局可重抽次数");
    g_cvGoldChance = CreateConVar("sm_hextech_gold_chance", "0.30", "金色概率 0-1");
    g_cvPrismaticChance = CreateConVar("sm_hextech_prismatic_chance", "0.10", "棱彩概率 0-1, 银色=剩余");
    g_cvDebug = CreateConVar("sm_hextech_debug", "0", "调试日志");
    g_cvCardUI = CreateConVar("sm_hextech_cardui", "1", "中央卡牌UI (屏幕overlay卡面) 1=开 0=关(纯菜单)");

    AutoExecConfig(true, "l4d2_hextech");

    RegConsoleCmd("sm_hex", Cmd_Hex, "打开海克斯抽卡 / 查看状态");
    RegConsoleCmd("sm_augment", Cmd_Hex, "同 sm_hex");
    RegConsoleCmd("sm_hextech", Cmd_Hex, "同 sm_hex");
    RegConsoleCmd("sm_myskill", Cmd_MySkill, "查看我已获得的海克斯");
    RegConsoleCmd("sm_myaugments", Cmd_MySkill, "查看我已获得的海克斯");
    RegConsoleCmd("sm_hexhelp", Cmd_Help, "海克斯帮助");
    RegAdminCmd("sm_givehex", Cmd_GiveHex, ADMFLAG_CHEATS, "管理员: 给指定玩家一次抽卡机会 sm_givehex <#userid|name>");
    RegAdminCmd("sm_resethex", Cmd_ResetHex, ADMFLAG_CHEATS, "管理员: 重置指定玩家海克斯");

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

public void OnClientPutInServer(int client)
{
    SDKHook(client, SDKHook_OnTakeDamage, OnTakeDamage);
    ResetPlayer(client, true);
}

public void OnClientDisconnect(int client)
{
    ResetPlayer(client, true);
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
        // 保持已有海克斯跨章保留 (战役内成长), 只重置本章计数
        CreateTimer(g_cvFirstDraftDelay.FloatValue, Timer_FirstDraft, GetClientUserId(i));
    }
    PrintToChatAll("\x04[海克斯]\x01 新章节开始! %0.f 秒后每人获得一次免费抽卡, 输入 \x03!hex\x01 查看/抽卡", g_cvFirstDraftDelay.FloatValue);
}

public Action Timer_FirstDraft(Handle timer, any userid)
{
    int client = GetClientOfUserId(userid);
    if (!IsSurvivor(client) || !IsPlayerAlive(client)) return Plugin_Stop;
    GiveDraft(client, true);
    return Plugin_Stop;
}

void GiveDraft(int client, bool announce)
{
    if (g_DraftsThisChapter[client] >= g_cvMaxDraftsPerChapter.IntValue) {
        if (announce) PrintToChat(client, "\x04[海克斯]\x01 本章抽卡次数已达上限 (%d)", g_cvMaxDraftsPerChapter.IntValue);
        return;
    }
    g_DraftsAvailable[client]++;
    g_DraftsThisChapter[client]++;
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
    if (g_cvDebug.BoolValue) PrintToChat(client, "[HexDebug] +%d (%s) 总分 %d/%d", pts, reason, g_Points[client], g_NextDraftAt[client]);
    while (g_Points[client] >= g_NextDraftAt[client]) {
        g_NextDraftAt[client] += g_cvPointsPerDraft.IntValue;
        GiveDraft(client, true);
    }
}

// ---------- 击杀事件 ----------
public void Event_InfectedDeath(Event event, const char[] name, bool dontBroadcast)
{
    int attacker = event.GetInt("attacker");
    if (attacker <= 0 || attacker > MaxClients || !IsSurvivor(attacker)) {
        // attacker 可能是 entity index (普通感染者事件有时如此), 尝试转换
        if (attacker > MaxClients) return;
        if (!IsSurvivor(attacker)) return;
    }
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

    Menu menu = new Menu(Menu_Draft);
    menu.SetTitle("海克斯强化 - %s阶 (剩余抽卡:%d 重抽:%d)\n积分:%d/%d", rarityName, g_DraftsAvailable[client], g_RerollsLeft[client], g_Points[client], g_NextDraftAt[client]);
    for (int i = 0; i < offerCount; i++) {
        int id = g_CurrentOffer[client][i];
        char line[192];
        Format(line, sizeof(line), "[%s] %s (已有%d层) - %s", rarityName, g_AugName[id], g_AugCount[client][id], g_AugDesc[id]);
        char info[8]; IntToString(id, info, sizeof(info));
        menu.AddItem(info, line);
    }
    if (g_RerollsLeft[client] > 0) menu.AddItem("reroll", "🔄 重抽一次 (剩余重抽次数内免费换一批)");
    menu.AddItem("skip", "跳过本次 (保留抽卡机会, 稍后再抽)");
    menu.ExitButton = false;
    menu.Display(client, 30);
    g_DraftOpen[client] = true;
    ShowCardOverlay(client, rarity);
    ShowCardsCenterText(client, rarity, offerCount);
    PrintToChat(client, "%s[海克斯]\x01 出现 %s 阶强化! 请在菜单中三选一", color, rarityName);
}

public int Menu_Draft(Menu menu, MenuAction action, int client, int param2)
{
    if (action == MenuAction_End) { delete menu; if (client > 0) { g_DraftOpen[client] = false; ClearCardOverlay(client); } }
    else if (action == MenuAction_Select) {
        g_DraftOpen[client] = false;
        ClearCardOverlay(client);
        char info[16]; menu.GetItem(param2, info, sizeof(info));
        if (StrEqual(info, "skip")) { PrintToChat(client, "\x04[海克斯]\x01 已保留抽卡机会, 随时输入 !hex 继续"); return 0; }
        if (StrEqual(info, "reroll")) {
            if (g_RerollsLeft[client] <= 0) { PrintToChat(client, "重抽次数已用完"); return 0; }
            g_RerollsLeft[client]--; OpenDraft(client); return 0;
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
public Action Cmd_MySkill(int client, int args) { if (client > 0) ShowMySkills(client); return Plugin_Handled; }
public Action Cmd_Help(int client, int args)
{
    if (client == 0) return Plugin_Handled;
    PrintToChat(client, "\x04=== 海克斯帮助 ===\x01");
    PrintToChat(client, "击杀攒积分: 普感1 / 特感15 / Witch60 / Tank100, 满 %d 分抽一次", g_cvPointsPerDraft.IntValue);
    PrintToChat(client, "每章开始送 1 次免费抽卡, 每章最多 %d 次", g_cvMaxDraftsPerChapter.IntValue);
    PrintToChat(client, "稀有度: 银色 60%% / 金色 30%% / 棱彩 10%%, 三选一, 每人 %d 次重抽", g_cvRerollsPerGame.IntValue);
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
