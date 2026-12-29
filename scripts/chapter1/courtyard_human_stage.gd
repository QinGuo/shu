extends "res://scripts/formation_skirmish/courtyard_companion_stage.gd"

## Pine Courtyard 3D stage with 《侠客风云传》(Tale of Wuxia) Tactical Hex Grid + Coupled 2D Martial Action:
##  - Always-visible diegetic 3D inner-glow hex tiles on the stone courtyard:
##      * Emerald-Green Inner-Glow Hex under the acting fighter (follows footwork hex-by-hex!)
##      * Dark-Crimson Honeycomb Hexes showing each martial skill's exact AoE geometry
##        (单体近身六邻 / 直线三格贯通 / 前方扇形三格 / 周身六格旋风 / 梅花七格溅射)
##      * Golden-Yellow Inner-Glow Hex on hovered courtyard tiles, dash-in cells, through-cut landing
##        cells, and knockback destination cells (plus click-on-hex walking in Showcase!)
##  - Clean 《侠客风云传》-style grounded under-foot HP bars & top-right round/range plaque.

signal showcase_move_triggered(move_id: String)
signal auto_showcase_changed(enabled: bool)
signal live_combat_move_cast(actor_index: int, form_id: String, form_label: String)
signal weather_changed(preset_id: String, weather_label: String)
signal camera_view_changed(yaw_deg: float, pitch_deg: float, zoom_ratio: float, is_custom: bool)

const BridgeBandit := preload("res://scripts/formation_skirmish/bridge_bandit.gd")
const Hd2dStandee := preload("res://scripts/chapter1/hd2d_standee_fighter.gd")
const WuxiaVfx := preload("res://scripts/chapter1/hd2d_wuxia_vfx.gd")
const WuxiaHexGrid := preload("res://scripts/chapter1/wuxia_tactical_hex_grid.gd")
const CourtyardRealism := preload("res://scripts/chapter1/courtyard_realism_enhancer.gd")
const WuxiaAudio := preload("res://scripts/chapter1/wuxia_combat_audio.gd")
const SettingsStore := preload("res://scripts/chapter1/wuxia_settings_store.gd")
const SHADER_CINEMATIC_POST := preload("res://scripts/chapter1/hd2d_cinematic_post.gdshader")
const ForegroundOcc := preload("res://scripts/chapter1/wuxia_foreground_occluder.gd")

const TEX_JIANG_STAND := preload("res://assets/art/chapter1_cast/jiang_standing.webp")
const TEX_JIANG_STAND_NORM := preload("res://assets/art/chapter1_cast/jiang_standing_normal.webp")
const TEX_JIANG_IDLE_UNIFIED := preload("res://assets/art/chapter1_cast/jiang_idle_unified.webp")
const TEX_JIANG_IDLE_UNIFIED_NORM := preload("res://assets/art/chapter1_cast/jiang_idle_unified_normal.webp")
const TEX_JIANG_LOCOMOTION := preload("res://assets/art/chapter1_cast/jiang_locomotion.webp")
const TEX_JIANG_LOCOMOTION_NORM := preload("res://assets/art/chapter1_cast/jiang_locomotion_normal.webp")
const TEX_JIANG_DORSAL_IDLE := preload("res://assets/art/chapter1_cast/jiang_dorsal_idle.webp")
const TEX_JIANG_DORSAL_IDLE_NORM := preload("res://assets/art/chapter1_cast/jiang_dorsal_idle_normal.webp")
const TEX_JIANG_DORSAL_LOCOMOTION := preload("res://assets/art/chapter1_cast/jiang_dorsal_locomotion.webp")
const TEX_JIANG_DORSAL_LOCOMOTION_NORM := preload("res://assets/art/chapter1_cast/jiang_dorsal_locomotion_normal.webp")
const TEX_TINGLAN_LOCOMOTION := preload("res://assets/art/chapter1_cast/tinglan_locomotion.webp")
const TEX_TINGLAN_LOCOMOTION_NORM := preload("res://assets/art/chapter1_cast/tinglan_locomotion_normal.webp")
const TEX_XIAOTANG_LOCOMOTION := preload("res://assets/art/chapter1_cast/xiaotang_locomotion.webp")
const TEX_XIAOTANG_LOCOMOTION_NORM := preload("res://assets/art/chapter1_cast/xiaotang_locomotion_normal.webp")
const TEX_YUNZHOU_LOCOMOTION := preload("res://assets/art/chapter1_cast/yunzhou_locomotion.webp")
const TEX_YUNZHOU_LOCOMOTION_NORM := preload("res://assets/art/chapter1_cast/yunzhou_locomotion_normal.webp")
const TEX_CHUXI_LOCOMOTION := preload("res://assets/art/chapter1_cast/chuxi_locomotion.webp")
const TEX_CHUXI_LOCOMOTION_NORM := preload("res://assets/art/chapter1_cast/chuxi_locomotion_normal.webp")
const TEX_HONGYING_LOCOMOTION := preload("res://assets/art/chapter1_cast/hongying_locomotion.webp")
const TEX_HONGYING_LOCOMOTION_NORM := preload("res://assets/art/chapter1_cast/hongying_locomotion_normal.webp")
const TEX_MOXIAOSHENG_LOCOMOTION := preload("res://assets/art/chapter1_cast/moxiaosheng_locomotion.webp")
const TEX_MOXIAOSHENG_LOCOMOTION_NORM := preload("res://assets/art/chapter1_cast/moxiaosheng_locomotion_normal.webp")
const TEX_XIAOZHIGE_LOCOMOTION := preload("res://assets/art/chapter1_cast/xiaozhige_locomotion.webp")
const TEX_XIAOZHIGE_LOCOMOTION_NORM := preload("res://assets/art/chapter1_cast/xiaozhige_locomotion_normal.webp")
const TEX_YE_ZHIXIAN_LOCOMOTION := preload("res://assets/art/chapter1_cast/ye_zhixian_locomotion.webp")
const TEX_YE_ZHIXIAN_LOCOMOTION_NORM := preload("res://assets/art/chapter1_cast/ye_zhixian_locomotion_normal.webp")
const TEX_POSES_JIANG := preload("res://assets/art/chapter1_cast/hd2d_poses_jiang.webp")
const TEX_POSES_JIANG_NORM := preload("res://assets/art/chapter1_cast/hd2d_poses_jiang_normal.webp")
const TEX_TINGLAN := preload("res://assets/art/tinglan/back-mountain.webp")
const TEX_TINGLAN_NORM := preload("res://assets/art/tinglan/back-mountain_normal.webp")
const TEX_XIAOTANG := preload("res://assets/art/chapter1_cast/disciple_xiaotang.webp")
const TEX_XIAOTANG_NORM := preload("res://assets/art/chapter1_cast/disciple_xiaotang_normal.webp")
const TEX_YUNZHOU := preload("res://assets/art/chapter1_cast/disciple_yunzhou.webp")
const TEX_YUNZHOU_NORM := preload("res://assets/art/chapter1_cast/disciple_yunzhou_normal.webp")
const TEX_ARCHER := preload("res://assets/art/chapter1_cast/enemy_jinjiang_archer.webp")
const TEX_ARCHER_NORM := preload("res://assets/art/chapter1_cast/enemy_jinjiang_archer_normal.webp")
const TEX_XIHU_SWORD := preload("res://assets/art/chapter1_cast/enemy_xihu_swordsman.webp")
const TEX_XIHU_SWORD_NORM := preload("res://assets/art/chapter1_cast/enemy_xihu_swordsman_normal.webp")
const TEX_LU_CHENZHOU := preload("res://assets/art/chapter1_cast/enemy_lu_chenzhou.webp")
const TEX_LU_CHENZHOU_NORM := preload("res://assets/art/chapter1_cast/enemy_lu_chenzhou_normal.webp")
const TEX_XIE_QINGQIU := preload("res://assets/art/chapter1_cast/enemy_xie_qingqiu.webp")
const TEX_XIE_QINGQIU_NORM := preload("res://assets/art/chapter1_cast/enemy_xie_qingqiu_normal.webp")
const TEX_GUANTAO := preload("res://assets/art/chapter1_cast/uncle_guantao.webp")
const TEX_GUANTAO_NORM := preload("res://assets/art/chapter1_cast/uncle_guantao_normal.webp")
const TEX_SHUSHAN_RIVAL := preload("res://assets/art/chapter1_cast/enemy_shushan_rival.webp")
const TEX_SHUSHAN_RIVAL_NORM := preload("res://assets/art/chapter1_cast/enemy_shushan_rival_normal.webp")
const TEX_WENTIAN_GUARDIAN := preload("res://assets/art/chapter1_cast/enemy_wentian_guardian.webp")
const TEX_WENTIAN_GUARDIAN_NORM := preload("res://assets/art/chapter1_cast/enemy_wentian_guardian_normal.webp")
const TEX_CHENGDU_ARTIFICER := preload("res://assets/art/chapter1_cast/enemy_chengdu_artificer.webp")
const TEX_CHENGDU_ARTIFICER_NORM := preload("res://assets/art/chapter1_cast/enemy_chengdu_artificer_normal.webp")
const TEX_HANGZHOU_MUSICIAN := preload("res://assets/art/chapter1_cast/enemy_hangzhou_musician.webp")
const TEX_HANGZHOU_MUSICIAN_NORM := preload("res://assets/art/chapter1_cast/enemy_hangzhou_musician_normal.webp")
const TEX_CANGXUAN_GUARD := preload("res://assets/art/chapter1_cast/enemy_cangxuan_guard.webp")
const TEX_CANGXUAN_GUARD_NORM := preload("res://assets/art/chapter1_cast/enemy_cangxuan_guard_normal.webp")
const TEX_RIVALS := preload("res://assets/art/shanxia_stone_bridge/token-sample.png")
const TEX_RIVALS_NORM := preload("res://assets/art/shanxia_stone_bridge/token-sample_normal.webp")
const TEX_COMBAT_POSES := preload("res://assets/art/chapter1_cast/hd2d_combat_poses.webp")
const TEX_COMBAT_POSES_NORM := preload("res://assets/art/chapter1_cast/hd2d_combat_poses_normal.webp")
const TEX_POSES_ALLIES := preload("res://assets/art/chapter1_cast/hd2d_poses_allies.webp")
const TEX_POSES_ALLIES_NORM := preload("res://assets/art/chapter1_cast/hd2d_poses_allies_normal.webp")
const TEX_POSES_RIVALS := preload("res://assets/art/chapter1_cast/hd2d_poses_rivals.webp")
const TEX_POSES_RIVALS_NORM := preload("res://assets/art/chapter1_cast/hd2d_poses_rivals_normal.webp")
const TEX_POSES_BOSSES := preload("res://assets/art/chapter1_cast/hd2d_poses_bosses.webp")
const TEX_POSES_BOSSES_NORM := preload("res://assets/art/chapter1_cast/hd2d_poses_bosses_normal.webp")
const TEX_POSES_HEROINES := preload("res://assets/art/chapter1_cast/hd2d_poses_heroines.webp")
const TEX_POSES_HEROINES_NORM := preload("res://assets/art/chapter1_cast/hd2d_poses_heroines_normal.webp")
const TEX_POSES_VILLAINS := preload("res://assets/art/chapter1_cast/hd2d_poses_villains.webp")
const TEX_POSES_VILLAINS_NORM := preload("res://assets/art/chapter1_cast/hd2d_poses_villains_normal.webp")
const TEX_POSES_PARK_BEASTS := preload("res://assets/art/chapter1_cast/hd2d_poses_park_beasts.webp")
const TEX_POSES_PARK_BEASTS_NORM := preload("res://assets/art/chapter1_cast/hd2d_poses_park_beasts_normal.webp")
const TEX_MO_MASK_PHASES := preload("res://assets/art/chapter1_cast/mo_mask_phases.webp")
const TEX_YE_ZHIXIAN := preload("res://assets/art/v2/ye-zhixian-v2.png")
const TEX_YE_ZHIXIAN_NORM := preload("res://assets/art/v2/ye-zhixian-v2_normal.webp")
const TEX_BOSS_XUANXIAO := preload("res://assets/art/chapter1_cast/boss_xuanxiao.webp")
const TEX_BOSS_XUANXIAO_NORM := preload("res://assets/art/chapter1_cast/boss_xuanxiao_normal.webp")
const TEX_BOSS_CANGYUAN := preload("res://assets/art/chapter1_cast/boss_cangyuan.webp")
const TEX_BOSS_CANGYUAN_NORM := preload("res://assets/art/chapter1_cast/boss_cangyuan_normal.webp")
const TEX_PARK_UNIFIED_6 := preload("res://assets/art/chapter1_cast/park_unified_cast_6.webp")
const TEX_PARK_UNIFIED_6_NORM := preload("res://assets/art/chapter1_cast/park_unified_cast_6_normal.webp")

const UPPERCUT_INK := Color("#ffe58f")
const LUNGE_INK := Color("#ffcf7d")
const FLURRY_ALLY_INK := Color("#a8f0ff")
const FLURRY_ENEMY_INK := Color("#ff4d6d")
const HEAL_INK := Color("#8cf2b8")
const THUNDER_INK := Color("#d4a6ff")
const MYRIAD_INK := Color("#ffe27a")
const FROST_INK := Color("#8ef6ff")
const TAIJI_INK := Color("#7effd4")
const STAFF_INK := Color("#ffa438")
const BLADE_INK := Color("#ff2e55")
const LOTUS_CYAN_INK := Color("#58d8c2")
const LOTUS_PINK_INK := Color("#f6a8c0")
const CRIMSON_RED_INK := Color("#e8422e")
const GINKGO_GOLD_INK := Color("#f4be42")
const OPERA_RED_INK := Color("#d83b2d")
const OPERA_DARK_INK := Color("#42202d")
const HEAVY_IRON_GOLD := Color("#c99c4a")
const HEAVY_IRON_DARK := Color("#36302a")
const COMBAT_STANDEE_HEIGHT_SCALE := 0.94

const SHOWCASE_PLAYLIST: Array[String] = [
	"swift_swallow_sweep",
	"blade_shadow_lunge",
	"staff_sky_crack",
	"listening_rain_pierce",
	"tinglan_flurry",
	"staff_whirl_sweep",
	"rising_peak_uppercut",
	"returning_tide_push",
	"myriad_swords_return",
	"blade_whirl_flurry",
	"tinglan_frost_blossom",
	"startled_swan_lunge",
	"azure_lotus_flurry",
	"staff_mountain_push",
	"tinglan_interrupt",
	"blade_sever_pulse",
	"nine_heavens_thunder",
	"dual_taiji_array",
]

const SHOWCASE_META := {
	"strike": {"actor": 0, "range_tag": "近身 · 单体一格", "badge": "【蜀山基础剑式】", "title": "江砚秋 · 基础剑式", "sub": "踏格近身 · 提剑下劈接平刺", "effect": "strike", "damage": 4, "aoe": false, "ranged": false, "color": Color("#9ef0d8")},
	"pine_wind_strike": {"actor": 0, "range_tag": "近身 · 单体护盾", "badge": "【守势剑诀】", "title": "江砚秋 · 松风剑", "sub": "踏格蓄势下劈 · 回带平刺凝盾", "effect": "guard_strike", "damage": 4, "aoe": false, "ranged": false, "color": Color("#8ceec4")},
	"listening_rain_pierce": {"actor": 0, "range_tag": "直线 · 三格贯通", "badge": "【远刺剑诀】", "title": "江砚秋 · 穿云剑", "sub": "直线三格朱红剑路 · 二段破空贯刺", "effect": "pierce", "damage": 5, "aoe": false, "ranged": true, "color": Color("#7de8ff")},
	"returning_tide_push": {"actor": 0, "range_tag": "扇形 · 震退一格", "badge": "【震退剑诀】", "title": "江砚秋 · 回澜剑", "sub": "前方扇形三格 · 硬震敌手退入后格", "effect": "push", "damage": 4, "aoe": false, "ranged": false, "color": Color("#6ef2d0")},
	"rising_peak_uppercut": {"actor": 0, "range_tag": "近身 · 破防击飞", "badge": "【破防剑诀】", "title": "江砚秋 · 挑月剑", "sub": "贴格低扫 · 旱地拔葱升龙击飞", "effect": "uppercut", "damage": 5, "aoe": false, "ranged": false, "color": Color("#ffe282")},
	"swift_swallow_sweep": {"actor": 0, "range_tag": "扇形 · 前方三格", "badge": "【横扫剑诀】", "title": "江砚秋 · 斜影剑", "sub": "踏阵展扇形三格 · 旋身水墨气旋扫双敌", "effect": "sweep", "damage": 4, "aoe": true, "ranged": false, "color": Color("#d89eff")},
	"startled_swan_lunge": {"actor": 0, "range_tag": "直线 · 穿身落背格", "badge": "【身法剑诀】", "title": "江砚秋 · 惊鸿步剑", "sub": "直线三格掠影 · 穿身落入敌后明黄格", "effect": "lunge", "damage": 5, "aoe": false, "ranged": false, "color": Color("#ffd470")},
	"azure_lotus_flurry": {"actor": 0, "range_tag": "身法 · 正背双格", "badge": "【连环剑诀】", "title": "江砚秋 · 青莲剑歌", "sub": "前格斜劈抢攻 · 闪入敌后格反撩连斩", "effect": "flurry", "damage": 6, "aoe": false, "ranged": false, "color": Color("#8ef2ff")},
	"returning_origin_heal": {"actor": 0, "range_tag": "近身 · 剑意回气", "badge": "【养气剑诀】", "title": "江砚秋 · 归元剑意", "sub": "剑随呼吸吐纳 · 归位本格调息回气", "effect": "heal", "damage": 4, "aoe": false, "ranged": false, "color": Color("#7ef5b4")},
	"nine_heavens_thunder": {"actor": 0, "range_tag": "远程 · 梅花七格", "badge": "【雷劫绝学】", "title": "江砚秋 · 九霄惊雷剑", "sub": "锁定敌阵七格梅花域 · 剑指压落紫电", "effect": "thunder_fall", "damage": 6, "aoe": false, "ranged": true, "color": Color("#cc99ff")},
	"myriad_swords_return": {"actor": 0, "range_tag": "远程 · 全场梅花阵", "badge": "【蜀山镇派绝学】", "title": "江砚秋 · 万剑归宗", "sub": "腾空掐诀列阵 · 挥剑敕令覆盖敌阵全格", "effect": "myriad_swords", "damage": 5, "aoe": true, "ranged": true, "color": Color("#ffe074")},
	"dual_taiji_array": {"actor": 0, "co_actor": 1, "range_tag": "合璧 · 双绿格敕阵", "badge": "【双剑合璧奥义】", "title": "砚秋 × 听岚 · 太虚两仪剑阵", "sub": "双人脚踏翡翠双格 · 同挥剑指轰平敌阵", "effect": "dual_taiji", "damage": 7, "aoe": true, "ranged": true, "color": Color("#7effd4")},
	"tinglan_strike": {"actor": 1, "range_tag": "近身 · 单体一格", "badge": "【寒霜剑诀】", "title": "沈听岚 · 青锋直刺", "sub": "踏格凝霜 · 弓步平刺破风", "effect": "strike", "damage": 4, "aoe": false, "ranged": false, "color": Color("#6eeeff")},
	"tinglan_guard_counter": {"actor": 1, "range_tag": "近身 · 单体护盾", "badge": "【寒霜剑诀】", "title": "沈听岚 · 听岚护剑", "sub": "近格刺挑二变 · 退守本格凝霜护身", "effect": "guard_strike", "damage": 4, "aoe": false, "ranged": false, "color": Color("#72f0e6")},
	"tinglan_interrupt": {"actor": 1, "range_tag": "近身 · 破防击飞", "badge": "【寒霜剑诀】", "title": "沈听岚 · 截风点穴", "sub": "欺入前格破防 · 跃空挑雪击飞对手", "effect": "uppercut", "damage": 4, "aoe": false, "ranged": false, "color": Color("#5ce8ff")},
	"tinglan_flurry": {"actor": 1, "range_tag": "身法 · 正背双格", "badge": "【寒霜剑诀】", "title": "沈听岚 · 流云连携", "sub": "前格平刺 · 踏入敌后格反撩双连击", "effect": "flurry", "damage": 5, "aoe": false, "ranged": false, "color": Color("#82f2ff")},
	"tinglan_mend": {"actor": 1, "range_tag": "近身 · 护佑同门", "badge": "【寒霜剑诀】", "title": "沈听岚 · 回春拂袖", "sub": "挑剑化气 · 灵泉滋养同门战格", "effect": "heal", "damage": 3, "aoe": false, "ranged": false, "color": Color("#7ef5ce")},
	"tinglan_frost_blossom": {"actor": 1, "range_tag": "远程 · 梅花七格", "badge": "【冰魄绝学】", "title": "沈听岚 · 寒江映雪剑", "sub": "本格擎剑引雪 · 寒魄飞剑笼罩七格梅花阵", "effect": "frost_blossom", "damage": 5, "aoe": true, "ranged": true, "color": Color("#8ef6ff")},
	"staff_mountain_push": {"actor": 2, "range_tag": "扇形 · 震退一格", "badge": "【青崖重棍】", "title": "青崖棍客 · 崩山横棍", "sub": "踏格展扇形三格 · 马步平砸震退敌手", "effect": "push", "damage": 4, "aoe": false, "ranged": false, "color": Color("#ffa438")},
	"staff_whirl_sweep": {"actor": 2, "range_tag": "周身 · 一圈六格", "badge": "【青崖重棍】", "title": "青崖棍客 · 盘龙扫堂棍", "sub": "跃入阵心格旋身三转 · 周身六格暗红环扫", "effect": "sweep", "damage": 4, "aoe": true, "ranged": false, "color": Color("#ffb848")},
	"staff_sky_crack": {"actor": 2, "range_tag": "跃击 · 梅花七格", "badge": "【青崖镇山绝技】", "title": "青崖棍客 · 千钧劈山棍", "sub": "高跃跨格悬停举棍 · 坠砸七格梅花震域", "effect": "uppercut", "damage": 5, "aoe": false, "ranged": false, "color": Color("#ff8c28")},
	"blade_shadow_lunge": {"actor": 3, "range_tag": "直线 · 穿身落背格", "badge": "【松门快刀】", "title": "松门刀客 · 疾风掠影刀", "sub": "直线三格瞬闪 · 穿身落入敌后格延迟裂斩", "effect": "lunge", "damage": 4, "aoe": false, "ranged": false, "color": Color("#ff385c")},
	"blade_whirl_flurry": {"actor": 3, "range_tag": "身法 · 正背双格", "badge": "【松门绝命快刀】", "title": "松门刀客 · 松影回旋刀", "sub": "前格横劈抢攻 · 闪入敌后格逆刃十字斩", "effect": "flurry", "damage": 5, "aoe": false, "ranged": false, "color": Color("#ff244c")},
	"blade_sever_pulse": {"actor": 3, "range_tag": "近身 · 破防击飞", "badge": "【松门快刀】", "title": "松门刀客 · 断水截脉刀", "sub": "潜入前格近身 · 逆刃上挑击飞断脉", "effect": "uppercut", "damage": 4, "aoe": false, "ranged": false, "color": Color("#ff526e")},
	"xiaotang_strike": {"actor": 1, "range_tag": "远程 · 二格银针", "badge": "【百草药师】", "title": "唐小棠 · 银针渡穴", "sub": "纤指弹针二格点刺 · 远距牵制敌势", "effect": "strike", "damage": 4, "aoe": false, "ranged": true, "color": Color("#8ef5c8")},
	"xiaotang_needle_pierce": {"actor": 1, "range_tag": "远程 · 三格贯刺", "badge": "【百草药师】", "title": "唐小棠 · 飞针辨脉", "sub": "三格飞针穿脉 · 克制弓手与火器", "effect": "pierce", "damage": 5, "aoe": false, "ranged": true, "color": Color("#7ef2d4")},
	"xiaotang_herb_mend": {"actor": 1, "range_tag": "同门 · 青囊回春", "badge": "【百草药师】", "title": "唐小棠 · 青囊回春", "sub": "挥洒百草灵露 · 滋养全队回血护身", "effect": "heal", "damage": 3, "aoe": false, "ranged": false, "color": Color("#7ef5b4")},
	"xiaotang_mist_blossom": {"actor": 1, "range_tag": "群攻 · 百草雾阵", "badge": "【百草药师】", "title": "唐小棠 · 百草雾阵", "sub": "漫天药雾四散 · 全场压制敌手", "effect": "frost_blossom", "damage": 4, "aoe": true, "ranged": true, "color": Color("#9af5c4")},
	"yunzhou_strike": {"actor": 1, "range_tag": "远程 · 二格判笔", "badge": "【玄机书生】", "title": "顾云舟 · 判笔点穴", "sub": "判笔点穴二格破风 · 稳固阵线", "effect": "strike", "damage": 4, "aoe": false, "ranged": true, "color": Color("#9ec8ff")},
	"yunzhou_brush_pierce": {"actor": 1, "range_tag": "破招 · 直线点穴", "badge": "【玄机书生】", "title": "顾云舟 · 竹简破势", "sub": "看破敌招破绽 · 一笔直截打断蓄势", "effect": "pierce", "damage": 5, "aoe": false, "ranged": true, "color": Color("#82dcff")},
	"yunzhou_shatter_push": {"actor": 1, "range_tag": "近身 · 震退破势", "badge": "【玄机书生】", "title": "顾云舟 · 推演生门", "sub": "震退敌手一格并震碎剑盾与蓄势", "effect": "push", "damage": 5, "aoe": false, "ranged": false, "color": Color("#b4dcff")},
	"yunzhou_ink_array": {"actor": 1, "range_tag": "远程 · 墨阵破招", "badge": "【玄机书生】", "title": "顾云舟 · 墨阵封门", "sub": "三格玄机墨阵压落 · 远距破除火器蓄势", "effect": "thunder_fall", "damage": 6, "aoe": false, "ranged": true, "color": Color("#a8c4ff")},
	"archer_volley": {"actor": 2, "range_tag": "远程 · 三格放箭", "badge": "【锦江弓手】", "title": "锦江弓手 · 连珠穿云箭", "sub": "凭河岸拉弓放冷箭 · 步步后撤避近战", "effect": "pierce", "damage": 4, "aoe": false, "ranged": true, "color": Color("#ffb86c")},
	"artificer_bomb": {"actor": 3, "range_tag": "蓄势 · 二格火雷", "badge": "【火器机关师】", "title": "火器机关师 · 轰天火雷", "sub": "隔拍引火蓄势 · 请速用破招或背袭打断！", "effect": "thunder_fall", "damage": 6, "aoe": true, "ranged": true, "color": Color("#ff6e48")},
	"duelist_snow_cut": {"actor": 2, "range_tag": "突进 · 断桥快剑", "badge": "【江南快剑客】", "title": "江南快剑客 · 断桥残雪剑", "sub": "身轻掠过石栏 · 穿身急斩剑风", "effect": "lunge", "damage": 5, "aoe": false, "ranged": false, "color": Color("#ff708c")},
	"scholar_flute_wave": {"actor": 3, "range_tag": "远程 · 三格琴音", "badge": "【西湖琴剑客】", "title": "西湖琴剑客 · 平湖秋月引", "sub": "远距声波破风牵制 · 配合快剑合击", "effect": "pierce", "damage": 4, "aoe": false, "ranged": true, "color": Color("#b89aff")},
}

var use_hd2d_standees := true

var _human_rivals: Dictionary[int, BridgeBandit] = {}
var _standees: Dictionary[int, Hd2dStandee] = {}
var _mesh_3d_roots: Dictionary[int, Array] = {}
var _tag_heights_3d: Dictionary[int, float] = {}
var _tag_heights_2d: Dictionary[int, float] = {}
var _unit_status_badges: Dictionary = {}
var _unit_mask_phases: Dictionary = {}
var _mask_phase_nodes: Dictionary = {}
var _damage_preview_map: Dictionary = {}
var _damage_preview_labels: Dictionary = {}
var _vfx: WuxiaVfx
var _tactical_grid: WuxiaHexGrid
var _realism: CourtyardRealism
var _wuxia_audio: WuxiaAudio
var _post_mat: ShaderMaterial
var _painted_plate_rect: TextureRect
var _painted_plate_fg_rect: TextureRect
var _painted_plate_fg_mat: ShaderMaterial
var _painted_plate_mode: bool = false
var _painted_plate_path: String = ""
var _painted_plate_base_size: float = 6.20
var _painted_plate_orbited_fallback: bool = false
var _barricade_prop_style: String = "pine_palisade"
static var _barricade_shadow_shader: Shader
var _barricade_shadow_inst: MeshInstance3D = null
var _barricade_shadow_mat: ShaderMaterial = null
var _cur_shadow_dir := Vector2(0.66, 0.42)
var _cur_shadow_len := 0.86
var _cur_shadow_opacity := 0.68
var _cur_shadow_softness := 1.0
var _cur_shadow_mul_tint := Color(0.38, 0.45, 0.56)
var _cur_plate_mood_tint := Vector3.ONE

var _showcase_tween: Tween
var _camera_zoom_tween: Tween
var _showcase_active := false
var _auto_showcase := false
var _playlist_cursor := 0
var _moves_since_crate_restore := 0
var _showcase_pops: Array[Dictionary] = []
var _showcase_cells: Dictionary[int, Vector2i] = {}
var _showcase_hp_loss: Dictionary[int, float] = {}
var _hp_trail_ratio: Dictionary[int, float] = {}
var _hp_trail_hold: Dictionary[int, float] = {}
var _hp_bar_shake: Dictionary[int, float] = {}
var _active_range_label := "套路战棋 · 六角格演武"
var _hovered_board_cell := NO_CELL
var _hitstop_remaining := 0.0
var _slowmo_remaining := 0.0
var _slowmo_scale := 1.0
var _vignette_alpha := 0.0
var _base_showcase_cam_size := 5.80

# Interactive 3D Keyboard + Mouse Orbital / Pan / Zoom Camera Rig
const CAM_MIN_PITCH_RAD := deg_to_rad(18.0)
const CAM_MAX_PITCH_RAD := deg_to_rad(66.0)
const CAM_MIN_SIZE := 2.15
const CAM_MAX_SIZE := 13.60
const CAM_PAN_MIN := Vector2(-5.80, -4.60)
const CAM_PAN_MAX := Vector2(5.80, 4.40)

var _cam_rig_initialized := false
var _default_cam_target := Vector3(0.15, 0.44, 0.15)
var _default_cam_yaw := 0.34
var _default_cam_pitch := 0.67
var _default_cam_dist := 16.5
var _default_cam_size := 5.80

var _cam_target_goal := Vector3(0.15, 0.44, 0.15)
var _cam_cur_target := Vector3(0.15, 0.44, 0.15)
var _cam_yaw_goal := 0.34
var _cam_cur_yaw := 0.34
var _cam_pitch_goal := 0.67
var _cam_cur_pitch := 0.67
var _cam_size_goal := 5.80
var _cam_cur_size := 5.80

var _cam_cinematic_zoom_mult := 1.0
var _cam_cinematic_focus_offset := Vector3.ZERO
var _cam_punch_offset := Vector3.ZERO
var _cam_punch_zoom := 0.0
var _cam_punch_tween: Tween

var _cam_orbit_dragging := false
var _cam_pan_dragging := false
var _cam_mouse_press_pos := Vector2.ZERO
var _cam_mouse_button_down := 0
var _cam_hud_toast_timer := 0.0
var _cam_was_custom := false
var _touch_points: Dictionary = {}
var _touch_dragging := false
var _touch_press_pos := Vector2.ZERO
var _touch_prev_pinch := 0.0
var _touch_prev_mid := Vector2.ZERO


func _realism_arena_mode() -> String:
	return "courtyard"


func _ready() -> void:
	super._ready()
	if _grid != null:
		_grid.visible = false
	if _viewport != null:
		_viewport.msaa_3d = Viewport.MSAA_4X
		_viewport.positional_shadow_atlas_size = 4096
		var vp_tex := _viewport.get_texture()
		for ch in get_children():
			if ch is TextureRect and (ch as TextureRect).texture == vp_tex:
				_post_mat = ShaderMaterial.new()
				_post_mat.shader = SHADER_CINEMATIC_POST
				(ch as TextureRect).material = _post_mat
				break
	if _camera != null:
		# Wide enough far clip so low-pitch 3D camera orbits see the distant Shu peaks & cloud sea without clipping!
		_camera.near = 0.45
		_camera.far = 52.0
		_ensure_camera_rig_initialized()
	RenderingServer.directional_shadow_atlas_set_size(4096, true)

	_realism = CourtyardRealism.new()
	_realism.name = "CourtyardRealismEnhancer"
	_world.add_child(_realism)
	_realism.setup_arena(_world, _battle, Callable(self, "_world_position"), _realism_arena_mode())

	_tactical_grid = WuxiaHexGrid.new()
	_tactical_grid.name = "WuxiaTacticalHexGrid"
	_world.add_child(_tactical_grid)
	_tactical_grid.setup(_battle.board_size, _battle.obstacles)

	_vfx = WuxiaVfx.new()
	_vfx.name = "Hd2dWuxiaVfx"
	_world.add_child(_vfx)
	_vfx.setup(_world, _camera, self)

	_wuxia_audio = WuxiaAudio.new()
	_wuxia_audio.name = "WuxiaCombatAudio"
	add_child(_wuxia_audio)

	for idx: int in _standees:
		_standees[idx].set_vfx_director(_vfx)
	set_courtyard_weather("morning_clear")
	_sync_resting_hex_grid()
	if _should_use_default_courtyard_plate():
		if _tactical_grid != null and _tactical_grid.has_method("set_environment_theme"):
			_tactical_grid.set_environment_theme("stage_pine_cliff", true)
		install_painted_stage_plate("res://assets/art/battle_plates/plate_shushan_courtyard.webp", {
			"target": Vector3(-0.62, 0.20, -0.78),
			"yaw": 0.50,
			"pitch": 0.56,
			"size": 10.25,
		})


func _exit_tree() -> void:
	_hitstop_remaining = 0.0
	_slowmo_remaining = 0.0
	_slowmo_scale = 1.0
	if _showcase_tween != null and _showcase_tween.is_valid():
		_showcase_tween.set_speed_scale(1.0)


func _should_use_default_courtyard_plate() -> bool:
	return true


func set_default_courtyard_meshes_visible(show_meshes: bool) -> void:
	if _world == null:
		return
	var keep_nodes: Array[Node] = [_camera, _realism, _tactical_grid, _vfx]
	for ac in _actors:
		if ac is Node:
			keep_nodes.append(ac as Node)
	for fg in _figures:
		if fg is Node:
			keep_nodes.append(fg as Node)
			if (fg as Node).get_parent() != null:
				keep_nodes.append((fg as Node).get_parent())
	for child in _world.get_children():
		if child in keep_nodes:
			continue
		if child is DirectionalLight3D or child is WorldEnvironment or child is OmniLight3D:
			continue
		if child.name in ["CourtyardRealismEnhancer", "WuxiaTacticalHexGrid", "Hd2dWuxiaVfx", "VolumetricSunbeams", "CourtyardRainCurtain", "BattleScarsRoot", "BlenderScenicCraft", "CenturyParkBattleDecals"]:
			continue
		if child.name.begins_with("Dynamic") or child.name.begins_with("Ambient"):
			continue
		if child is Node3D:
			(child as Node3D).visible = show_meshes


func _ensure_painted_sky_transparent() -> void:
	if _viewport != null:
		_viewport.transparent_bg = true
	if _world == null:
		return
	for ch in _world.get_children():
		if ch is WorldEnvironment and (ch as WorldEnvironment).environment != null:
			var env := (ch as WorldEnvironment).environment
			env.background_mode = Environment.BG_COLOR
			env.background_color = Color(0.0, 0.0, 0.0, 0.0)


func _is_painted_plate_locked() -> bool:
	if not _painted_plate_mode or not is_instance_valid(_painted_plate_rect):
		return false
	var dyaw := absf(angle_difference(_cam_cur_yaw, _default_cam_yaw))
	var dpitch := absf(_cam_cur_pitch - _default_cam_pitch)
	return dyaw <= 0.04 and dpitch <= 0.04


func _set_painted_plate_orbited_fallback(orbited: bool) -> void:
	if _painted_plate_orbited_fallback == orbited:
		return
	_painted_plate_orbited_fallback = orbited
	if is_instance_valid(_painted_plate_rect):
		_painted_plate_rect.visible = not orbited
	_sync_painted_plate_fg_visibility(not orbited)
	set_default_courtyard_meshes_visible(orbited)
	if _world != null:
		for ch in _world.get_children():
			if ch is WorldEnvironment and (ch as WorldEnvironment).environment != null:
				var env := (ch as WorldEnvironment).environment
				if orbited:
					env.background_mode = Environment.BG_SKY
				else:
					env.background_mode = Environment.BG_COLOR
					env.background_color = Color(0.0, 0.0, 0.0, 0.0)
	_sync_shadow_plate_context_all()


func _clamp_painted_plate_target(target_pt: Vector3, cam_size_val: float) -> Vector3:
	var base_sz := maxf(1.0, _painted_plate_base_size)
	var slack_half_y := maxf(0.0, (base_sz - minf(base_sz, cam_size_val)) * 0.5)
	var stage_sz := size
	var aspect := stage_sz.x / maxf(1.0, stage_sz.y) if (stage_sz.x >= 1.0 and stage_sz.y >= 1.0) else (16.0 / 9.0)
	var sx := sin(_default_cam_yaw)
	var cz := cos(_default_cam_yaw)
	var cam_r := Vector3(cz, 0.0, -sx)
	var cam_fwd := Vector3(-sx, 0.0, -cz)
	var sin_p := maxf(0.28, sin(_default_cam_pitch))
	var max_u := slack_half_y * aspect
	var max_v := slack_half_y / sin_p
	var delta_xz := Vector3(target_pt.x - _default_cam_target.x, 0.0, target_pt.z - _default_cam_target.z)
	var u := clampf(delta_xz.dot(cam_r), -max_u, max_u)
	var v := clampf(delta_xz.dot(cam_fwd), -max_v, max_v)
	var clamped := _default_cam_target + cam_r * u + cam_fwd * v
	clamped.y = _default_cam_target.y
	return clamped


func install_painted_stage_plate(plate_path: String, cam_cfg: Dictionary = {}) -> void:
	if plate_path.is_empty() or not ResourceLoader.exists(plate_path):
		clear_painted_stage_plate()
		return
	var tex := ResourceLoader.load(plate_path) as Texture2D
	if tex == null:
		clear_painted_stage_plate()
		return
	_painted_plate_path = plate_path
	_painted_plate_mode = true
	_painted_plate_orbited_fallback = false
	if not is_instance_valid(_painted_plate_rect):
		_painted_plate_rect = TextureRect.new()
		_painted_plate_rect.name = "PaintedStagePlate"
		_painted_plate_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_painted_plate_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_painted_plate_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_painted_plate_rect)
	# Keep top-left anchors fixed so runtime pan/zoom translates position & scale without stretching.
	_painted_plate_rect.anchor_left = 0.0
	_painted_plate_rect.anchor_top = 0.0
	_painted_plate_rect.anchor_right = 0.0
	_painted_plate_rect.anchor_bottom = 0.0
	_painted_plate_rect.offset_left = 0.0
	_painted_plate_rect.offset_top = 0.0
	_painted_plate_rect.position = Vector2.ZERO
	_painted_plate_rect.size = Vector2(maxf(1.0, size.x), maxf(1.0, size.y))
	_painted_plate_rect.texture = tex
	_painted_plate_rect.visible = true

	var occ_path := ForegroundOcc.mask_path_for_plate(plate_path)
	var occ_tex: Texture2D = (ResourceLoader.load(occ_path) as Texture2D) if (not occ_path.is_empty() and ResourceLoader.exists(occ_path)) else null
	if not is_instance_valid(_painted_plate_fg_rect):
		_painted_plate_fg_rect = TextureRect.new()
		_painted_plate_fg_rect.name = "PaintedStageForegroundOccluder"
		_painted_plate_fg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_painted_plate_fg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_painted_plate_fg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_painted_plate_fg_mat = ShaderMaterial.new()
		_painted_plate_fg_mat.shader = ForegroundOcc.SHADER_OCCLUDER
		_painted_plate_fg_mat.set_shader_parameter("occ_mode", 1)
		_painted_plate_fg_mat.set_shader_parameter("actor_count", 0)
		_painted_plate_fg_rect.material = _painted_plate_fg_mat
		add_child(_painted_plate_fg_rect)
	_painted_plate_fg_rect.anchor_left = 0.0
	_painted_plate_fg_rect.anchor_top = 0.0
	_painted_plate_fg_rect.anchor_right = 0.0
	_painted_plate_fg_rect.anchor_bottom = 0.0
	_painted_plate_fg_rect.offset_left = 0.0
	_painted_plate_fg_rect.offset_top = 0.0
	_painted_plate_fg_rect.position = Vector2.ZERO
	_painted_plate_fg_rect.size = Vector2(maxf(1.0, size.x), maxf(1.0, size.y))
	_painted_plate_fg_rect.texture = tex
	if _painted_plate_fg_mat != null:
		_painted_plate_fg_mat.set_shader_parameter("occ_mask", occ_tex)
	_painted_plate_fg_rect.visible = (occ_tex != null)

	var vp_tex := _viewport.get_texture() if _viewport != null else null
	var vp_frame: TextureRect = null
	for ch in get_children():
		if ch is TextureRect and ch != _painted_plate_rect and ch != _painted_plate_fg_rect:
			var tr := ch as TextureRect
			if vp_tex != null and tr.texture == vp_tex:
				vp_frame = tr
			else:
				tr.visible = false
	if vp_frame != null:
		if _painted_plate_rect.get_index() > vp_frame.get_index():
			move_child(_painted_plate_rect, vp_frame.get_index())
		var desired_fg_idx := vp_frame.get_index() + 1
		if _painted_plate_fg_rect.get_index() != desired_fg_idx:
			move_child(_painted_plate_fg_rect, mini(desired_fg_idx, get_child_count() - 1))
	else:
		move_child(_painted_plate_rect, 0)
		move_child(_painted_plate_fg_rect, 1)
	set_default_courtyard_meshes_visible(false)
	_ensure_painted_sky_transparent()
	if _post_mat != null:
		_post_mat.set_shader_parameter("transparent_plate_clarity", 1.0)
	if not cam_cfg.is_empty():
		_default_cam_target = cam_cfg.get("target", _default_cam_target) as Vector3
		_default_cam_yaw = float(cam_cfg.get("yaw", _default_cam_yaw))
		_default_cam_pitch = float(cam_cfg.get("pitch", _default_cam_pitch))
		_default_cam_size = float(cam_cfg.get("size", _default_cam_size))
		_painted_plate_base_size = _default_cam_size
		_cam_rig_initialized = true
		reset_camera_view(true)
	_sync_painted_plate_transform()
	_ensure_current_barricade_shadow()
	_sync_shadow_plate_context_all()


func clear_painted_stage_plate() -> void:
	_painted_plate_mode = false
	_painted_plate_path = ""
	_painted_plate_orbited_fallback = false
	if _post_mat != null:
		_post_mat.set_shader_parameter("transparent_plate_clarity", 0.0)
	if is_instance_valid(_painted_plate_rect):
		_painted_plate_rect.visible = false
	if is_instance_valid(_painted_plate_fg_rect):
		_painted_plate_fg_rect.visible = false
	for ch in get_children():
		if ch is TextureRect and ch != _painted_plate_rect and ch != _painted_plate_fg_rect:
			(ch as TextureRect).visible = true
	if _world != null:
		for ch in _world.get_children():
			if ch is WorldEnvironment and (ch as WorldEnvironment).environment != null:
				(ch as WorldEnvironment).environment.background_mode = Environment.BG_SKY
	_sync_shadow_plate_context_all()


func _sync_painted_plate_transform() -> void:
	if not _painted_plate_mode or not is_instance_valid(_painted_plate_rect) or _camera == null:
		return
	if not _is_painted_plate_locked():
		_set_painted_plate_orbited_fallback(true)
		return
	_set_painted_plate_orbited_fallback(false)
	var stage_sz := size
	if stage_sz.x < 1.0 or stage_sz.y < 1.0:
		return
	var target_vp_sz := _desired_viewport_size()
	if _viewport != null and _viewport.size != target_vp_sz:
		_viewport.size = target_vp_sz
	var vp_sz := Vector2(_viewport.size) if _viewport != null else stage_sz
	if vp_sz.x < 1.0 or vp_sz.y < 1.0:
		vp_sz = stage_sz
	var anchor_vp := _camera.unproject_position(_default_cam_target)
	var anchor_ctrl := Vector2(anchor_vp.x * (stage_sz.x / vp_sz.x), anchor_vp.y * (stage_sz.y / vp_sz.y))
	var zoom_sc := maxf(1.0, _painted_plate_base_size / maxf(0.5, _camera.size))
	var half_extra := stage_sz * 0.5 * (zoom_sc - 1.0)
	var pos := anchor_ctrl - stage_sz * 0.5
	pos.x = clampf(pos.x, -half_extra.x, half_extra.x)
	pos.y = clampf(pos.y, -half_extra.y, half_extra.y)
	_painted_plate_rect.size = stage_sz
	_painted_plate_rect.pivot_offset = stage_sz * 0.5
	_painted_plate_rect.scale = Vector2(zoom_sc, zoom_sc)
	_painted_plate_rect.position = pos
	if is_instance_valid(_painted_plate_fg_rect):
		var punch_px := Vector2.ZERO
		if _cam_punch_offset.length_squared() > 0.000001:
			var p0 := _unproject_to_stage(_default_cam_target)
			var p1 := _unproject_to_stage(_default_cam_target + _cam_punch_offset)
			punch_px = (p1 - p0) * 0.14
		var punch_pad := (punch_px.length() / maxf(stage_sz.x, 1.0)) * 2.2
		var fg_zoom := maxf(1.0 + (zoom_sc - 1.0) * 1.12, 1.0 + punch_pad)
		var fg_half_extra := stage_sz * 0.5 * (fg_zoom - 1.0)
		var fg_pos := pos * 1.12 + punch_px
		fg_pos.x = clampf(fg_pos.x, -fg_half_extra.x, fg_half_extra.x)
		fg_pos.y = clampf(fg_pos.y, -fg_half_extra.y, fg_half_extra.y)
		_painted_plate_fg_rect.size = stage_sz
		_painted_plate_fg_rect.pivot_offset = stage_sz * 0.5
		_painted_plate_fg_rect.scale = Vector2(fg_zoom, fg_zoom)
		_painted_plate_fg_rect.position = fg_pos
		_sync_foreground_occluder_actors()
	_sync_shadow_plate_context_all()


func _compute_painted_plate_uv_rect() -> Vector4:
	if not _painted_plate_mode or not is_instance_valid(_painted_plate_rect) or _painted_plate_rect.texture == null:
		return Vector4(0.0, 0.0, 1.0, 1.0)
	var stage_sz := size
	if stage_sz.x < 1.0 or stage_sz.y < 1.0:
		return Vector4(0.0, 0.0, 1.0, 1.0)
	var tex_sz := _painted_plate_rect.texture.get_size()
	var uv0 := ForegroundOcc.control_pt_to_covered_uv(
		Vector2.ZERO,
		_painted_plate_rect.position,
		_painted_plate_rect.size,
		_painted_plate_rect.pivot_offset,
		_painted_plate_rect.scale,
		tex_sz,
		_painted_plate_rect.stretch_mode
	)
	var uv1 := ForegroundOcc.control_pt_to_covered_uv(
		stage_sz,
		_painted_plate_rect.position,
		_painted_plate_rect.size,
		_painted_plate_rect.pivot_offset,
		_painted_plate_rect.scale,
		tex_sz,
		_painted_plate_rect.stretch_mode
	)
	return Vector4(uv0.x, uv0.y, uv1.x - uv0.x, uv1.y - uv0.y)


func _camera_upright_basis() -> Basis:
	if _camera == null:
		return Basis.IDENTITY
	var cam_z := _camera.global_basis.z
	var flat_fwd := Vector3(cam_z.x, 0.0, cam_z.z)
	if flat_fwd.length_squared() < 0.0001:
		return Basis.IDENTITY
	flat_fwd = flat_fwd.normalized()
	var right := Vector3.UP.cross(flat_fwd).normalized()
	return Basis(right, Vector3.UP, flat_fwd)


func _sync_shadow_plate_context_all() -> void:
	var shadows_on := _painted_plate_mode and not _painted_plate_orbited_fallback
	var plate_tex: Texture2D = _painted_plate_rect.texture if (shadows_on and is_instance_valid(_painted_plate_rect)) else null
	var uv_rect := _compute_painted_plate_uv_rect() if plate_tex != null else Vector4(0.0, 0.0, 1.0, 1.0)
	for idx: int in _standees:
		var st := _standees[idx]
		if not is_instance_valid(st):
			continue
		if st.has_method("set_painted_ground_shadow_enabled"):
			st.call("set_painted_ground_shadow_enabled", shadows_on)
		if st.has_method("set_shadow_plate_context"):
			st.call("set_shadow_plate_context", plate_tex, uv_rect, _cur_plate_mood_tint)
	if is_instance_valid(_barricade_shadow_inst) and _barricade_shadow_mat != null:
		var fig := _barricade_shadow_inst.get_parent() as Node3D
		_barricade_shadow_inst.visible = shadows_on and fig != null and fig.visible
		if fig != null:
			var fig_inv_y := 1.0 / maxf(0.1, fig.global_basis.y.length())
			_barricade_shadow_inst.position = Vector3(0.0, (0.014 - fig.global_position.y) * fig_inv_y, 0.0)
			if _camera != null and is_inside_tree():
				_barricade_shadow_inst.global_basis = _camera_upright_basis()
		_barricade_shadow_mat.set_shader_parameter("has_plate_tex", plate_tex != null)
		if plate_tex != null:
			_barricade_shadow_mat.set_shader_parameter("plate_tex", plate_tex)
		_barricade_shadow_mat.set_shader_parameter("plate_uv_rect", uv_rect)
		_barricade_shadow_mat.set_shader_parameter("plate_mood_tint", _cur_plate_mood_tint)
		_barricade_shadow_mat.set_shader_parameter("shadow_dir", _cur_shadow_dir)
		_barricade_shadow_mat.set_shader_parameter("shadow_len", _cur_shadow_len)
		_barricade_shadow_mat.set_shader_parameter("opacity", clampf(_cur_shadow_opacity * 0.92, 0.14, 0.78))
		_barricade_shadow_mat.set_shader_parameter("penumbra_softness", _cur_shadow_softness)
		_barricade_shadow_mat.set_shader_parameter("shadow_mul_tint", Vector3(_cur_shadow_mul_tint.r, _cur_shadow_mul_tint.g, _cur_shadow_mul_tint.b))


func _ensure_current_barricade_shadow() -> void:
	if _battle == null:
		return
	for i in _battle.units.size():
		if bool(_battle.units[i].get("cargo", false)) and i < _figures.size():
			var fig := _figures[i] as Node3D
			if fig != null:
				_ensure_barricade_ground_shadow(fig, _barricade_prop_style)
			break


func _ensure_barricade_ground_shadow(fig: Node3D, style: String) -> void:
	if fig == null:
		return
	if _barricade_shadow_shader == null:
		_barricade_shadow_shader = Shader.new()
		_barricade_shadow_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

uniform sampler2D plate_tex : source_color, hint_default_white, filter_linear, repeat_disable;
uniform bool has_plate_tex = false;
uniform vec4 plate_uv_rect = vec4(0.0, 0.0, 1.0, 1.0);
uniform vec3 plate_mood_tint = vec3(1.0, 1.0, 1.0);
uniform vec3 shadow_mul_tint = vec3(0.38, 0.45, 0.56);
uniform vec2 shadow_dir = vec2(0.66, 0.42);
uniform float shadow_len : hint_range(0.25, 1.80) = 0.86;
uniform float penumbra_softness : hint_range(0.4, 2.6) = 1.0;
uniform float opacity : hint_range(0.0, 0.90) = 0.62;
uniform int style_mode = 0;

varying vec2 v_plate_uv;
varying vec2 v_local_xz;

void vertex() {
	v_local_xz = VERTEX.xz;
	vec4 clip_p = PROJECTION_MATRIX * VIEW_MATRIX * MODEL_MATRIX * vec4(VERTEX, 1.0);
	vec2 vp_uv = vec2(clip_p.x * 0.5 + 0.5, 0.5 - clip_p.y * 0.5);
	v_plate_uv = plate_uv_rect.xy + vp_uv * plate_uv_rect.zw;
}

float sd_box(vec2 p, vec2 b) {
	vec2 d = abs(p) - b;
	return length(max(d, vec2(0.0))) + min(max(d.x, d.y), 0.0);
}

float prop_sdf(vec2 p, float h_norm) {
	if (style_mode == 0) {
		// cargo_crates: stacked 3-crate cluster (lower duo + top silk crate)
		float d1 = sd_box(p - vec2(-0.04, -0.10), vec2(0.21, 0.22));
		float d2 = sd_box(p - vec2(0.06, 0.16), vec2(0.19, 0.20));
		float d = min(d1, d2);
		if (h_norm > 0.42) {
			float d3 = sd_box(p - vec2(-0.01, -0.02), vec2(0.16, 0.17));
			float d4 = sd_box(p - vec2(0.05, 0.16), vec2(0.15, 0.16));
			d = min(d3, d4);
		}
		return d;
	} else if (style_mode == 1) {
		// marble_balustrade: elongated rail + twin lotus end pillars
		vec2 q = vec2(p.x * 0.94 + p.y * 0.34, -p.x * 0.34 + p.y * 0.94);
		float d_rail = sd_box(q, vec2(0.13, 0.48));
		float d_p1 = length(q - vec2(0.0, -0.38)) - 0.12;
		float d_p2 = length(q - vec2(0.0, 0.38)) - 0.12;
		return (h_norm > 0.72) ? min(d_p1, d_p2) : min(d_rail, min(d_p1, d_p2));
	} else if (style_mode == 2) {
		// sword_pedestal: stepped stone altar + tall central sword spire
		if (h_norm < 0.45) {
			return sd_box(p, vec2(0.32, 0.40));
		}
		return sd_box(p, vec2(0.06, 0.16));
	} else if (style_mode == 3) {
		// ruined_arch_rubble: base slab + twin pillars + lintel
		float p1 = sd_box(p - vec2(0.0, -0.30), vec2(0.13, 0.13));
		float p2 = sd_box(p - vec2(0.02, 0.30), vec2(0.13, 0.13));
		float base_d = sd_box(p, vec2(0.30, 0.44));
		return (h_norm < 0.22) ? base_d : ((h_norm > 0.62) ? sd_box(p, vec2(0.14, 0.42)) : min(p1, p2));
	} else if (style_mode == 4) {
		// bamboo_fence: narrow 5-post slatted screen
		return sd_box(p, vec2(0.09, 0.44));
	}
	// pine_palisade: timber barricade
	float p_l = sd_box(p - vec2(0.0, -0.24), vec2(0.11, 0.14));
	float p_r = sd_box(p - vec2(0.0, 0.24), vec2(0.11, 0.14));
	float p_mid = sd_box(p, vec2(0.09, 0.44));
	return (h_norm > 0.65) ? min(p_l, p_r) : p_mid;
}

void fragment() {
	float style_h = 0.74;
	if (style_mode == 1) { style_h = 0.92; }
	else if (style_mode == 2) { style_h = 1.02; }
	else if (style_mode == 3) { style_h = 0.84; }
	else if (style_mode == 4) { style_h = 0.80; }
	else if (style_mode == 5) { style_h = 0.86; }

	vec2 p = v_local_xz;
	// Tight base contact AO right around the grounded footprint
	float d_base = prop_sdf(p, 0.05);
	float base_ao = smoothstep(0.24, -0.04, d_base);
	float base_core = smoothstep(0.08, -0.05, d_base);

	// 6-slice analytic 2.5D height-extruded directional cast shadow with contact-hardening penumbra
	float cast_occ = 0.0;
	float cast_core = 0.0;
	float cast_dist_k = 1.0;
	vec2 dir_len_v = shadow_dir * (style_h * shadow_len * 1.12);
	for (int i = 1; i <= 6; i++) {
		float h_t = float(i) / 6.0;
		float d_s = prop_sdf(p - dir_len_v * h_t, h_t);
		float soft_r = 0.03 + h_t * 0.14 * penumbra_softness;
		float s_m = smoothstep(soft_r, -0.04, d_s) * mix(1.0, 0.70, h_t);
		if (s_m > cast_occ) {
			cast_occ = s_m;
			cast_dist_k = mix(1.0, 0.74, h_t);
		}
		cast_core = max(cast_core, smoothstep(0.03 + h_t * 0.04, -0.05, d_s) * (1.0 - h_t * 0.35));
	}
	float shape = max(base_ao * 0.96, cast_occ * 0.94 * cast_dist_k);
	float core = max(base_core, cast_core * 0.80);
	float alpha_out = clamp(shape * clamp(opacity * 1.24, 0.18, 0.86), 0.0, 0.86);
	if (alpha_out < 0.008) {
		discard;
	}
	if (has_plate_tex) {
		vec3 plate_c = texture(plate_tex, clamp(v_plate_uv, vec2(0.001), vec2(0.999))).rgb * plate_mood_tint;
		vec3 lin_mul = pow(clamp(shadow_mul_tint, vec3(0.08), vec3(0.92)), vec3(2.2));
		vec3 pen_tint = clamp(lin_mul * vec3(1.12, 1.24, 1.48), vec3(0.04), vec3(0.75));
		vec3 umb_tint = lin_mul * 0.62;
		ALBEDO = plate_c * mix(pen_tint, umb_tint, core);
	} else {
		ALBEDO = pow(clamp(shadow_mul_tint, vec3(0.08), vec3(0.92)), vec3(2.2)) * 0.30;
	}
	ALPHA = alpha_out;
}
"""
	var existing := fig.get_node_or_null("BarricadeGroundShadow") as MeshInstance3D
	if existing != null:
		_barricade_shadow_inst = existing
		_barricade_shadow_mat = existing.material_override as ShaderMaterial
	else:
		var pm := PlaneMesh.new()
		pm.size = Vector2(2.8, 2.8)
		pm.subdivide_width = 4
		pm.subdivide_depth = 4
		_barricade_shadow_mat = ShaderMaterial.new()
		_barricade_shadow_mat.shader = _barricade_shadow_shader
		_barricade_shadow_mat.render_priority = -2
		_barricade_shadow_inst = MeshInstance3D.new()
		_barricade_shadow_inst.name = "BarricadeGroundShadow"
		_barricade_shadow_inst.mesh = pm
		_barricade_shadow_inst.material_override = _barricade_shadow_mat
		_barricade_shadow_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_barricade_shadow_inst.custom_aabb = AABB(Vector3(-2.5, -0.4, -2.5), Vector3(5.0, 1.0, 5.0))
		_barricade_shadow_inst.extra_cull_margin = 2.0
		fig.add_child(_barricade_shadow_inst)

	var style_mode := 5
	match style:
		"cargo_crates":
			style_mode = 0
		"marble_balustrade":
			style_mode = 1
		"sword_pedestal":
			style_mode = 2
		"ruined_arch_rubble":
			style_mode = 3
		"bamboo_fence":
			style_mode = 4
	if _barricade_shadow_mat != null:
		_barricade_shadow_mat.set_shader_parameter("style_mode", style_mode)
	_sync_shadow_plate_context_all()


func _sync_painted_plate_fg_visibility(should_show: bool) -> void:
	if is_instance_valid(_painted_plate_fg_rect):
		var has_occ := _painted_plate_fg_mat != null and _painted_plate_fg_mat.get_shader_parameter("occ_mask") != null
		_painted_plate_fg_rect.visible = should_show and has_occ


func is_foreground_occluder_active() -> bool:
	return is_instance_valid(_painted_plate_fg_rect) and _painted_plate_fg_rect.visible and _painted_plate_fg_mat != null


func _sync_foreground_occluder_actors() -> void:
	if not is_foreground_occluder_active() or _camera == null:
		return
	var stage_sz := size
	var vp_sz := Vector2(_viewport.size) if _viewport != null else stage_sz
	if stage_sz.x < 1.0 or stage_sz.y < 1.0 or vp_sz.x < 1.0 or vp_sz.y < 1.0:
		return
	var tex := _painted_plate_fg_rect.texture
	if tex == null:
		return
	var tex_sz := tex.get_size()
	var rect_pos := _painted_plate_fg_rect.position
	var rect_sz := _painted_plate_fg_rect.size
	var rect_piv := _painted_plate_fg_rect.pivot_offset
	var rect_sc := _painted_plate_fg_rect.scale
	var smode := _painted_plate_fg_rect.stretch_mode
	var sx := stage_sz.x / vp_sz.x
	var sy := stage_sz.y / vp_sz.y
	var cam_r := _camera.global_basis.x

	var caps: Array[Vector4] = []
	for i in _actors.size():
		if caps.size() >= 12:
			break
		var ac := _actors[i]
		if not is_instance_valid(ac) or not ac.visible:
			continue
		var w_pos := ac.global_position
		var h_3d := 1.60
		if _standees.has(i) and is_instance_valid(_standees[i]):
			h_3d = float(_standees[i].get("_world_height")) if _standees[i].get("_world_height") != null else 1.60
		elif _battle != null and i < _battle.units.size() and str(_battle.units[i].get("kind", "")) == "wooden":
			h_3d = 1.15
		var foot_vp := _camera.unproject_position(w_pos)
		var top_vp := _camera.unproject_position(w_pos + Vector3(0.0, h_3d, 0.0))
		var side_vp := _camera.unproject_position(w_pos + cam_r * 0.42)
		var foot_uv := ForegroundOcc.control_pt_to_covered_uv(Vector2(foot_vp.x * sx, foot_vp.y * sy), rect_pos, rect_sz, rect_piv, rect_sc, tex_sz, smode)
		var top_uv := ForegroundOcc.control_pt_to_covered_uv(Vector2(top_vp.x * sx, top_vp.y * sy), rect_pos, rect_sz, rect_piv, rect_sc, tex_sz, smode)
		var side_uv := ForegroundOcc.control_pt_to_covered_uv(Vector2(side_vp.x * sx, side_vp.y * sy), rect_pos, rect_sz, rect_piv, rect_sc, tex_sz, smode)
		var hw_uv := maxf(0.012, absf(side_uv.x - foot_uv.x))
		caps.append(Vector4(foot_uv.x, foot_uv.y, hw_uv, top_uv.y))

	var cnt := caps.size()
	while caps.size() < 12:
		caps.append(Vector4.ZERO)
	_painted_plate_fg_mat.set_shader_parameter("actor_count", cnt)
	_painted_plate_fg_mat.set_shader_parameter("actor_capsules", caps)


func get_barricade_prop_style() -> String:
	return _barricade_prop_style


func _resolve_barricade_style(bname: String, stage_id: String) -> String:
	if "货箱" in bname or "木匣" in bname or stage_id in ["stage_chengdu_wanli", "stage_market_street", "stage_shushan_alchemy", "stage_chengdu_brocade", "stage_hangzhou_lotus_yard"]:
		return "cargo_crates"
	if "白石栏" in bname or "石栏" in bname or stage_id in ["stage_hangzhou_westlake", "stage_century_music_square", "stage_north_pass_snow", "stage_shushan_snow_peak", "stage_hangzhou_autumn_moon", "stage_hangzhou_huagang", "stage_hangzhou_three_pools"]:
		return "marble_balustrade"
	if "镇剑石台" in bname or "石台" in bname or stage_id in ["stage_wentian_altar", "stage_tianheng_summit", "stage_shushan_cangjing", "stage_chengdu_wuhou", "stage_chengdu_qingyang", "stage_hangzhou_leifeng"]:
		return "sword_pedestal"
	if "石牌坊" in bname or "牌坊" in bname or stage_id in ["stage_cangxuan_altar", "stage_shushan_jianzhong"]:
		return "ruined_arch_rubble"
	if "青竹" in bname or "竹" in bname or stage_id in ["stage_bamboo_pavilion", "stage_herb_valley", "stage_shushan_waterfall", "stage_chengdu_caotang", "stage_chengdu_xuetao"]:
		return "bamboo_fence"
	return "pine_palisade"


func style_barricade_prop_for_stage(stage_id: String = "") -> void:
	if _battle == null:
		return
	var cargo_idx := -1
	var bname := ""
	var cargo_cell := Vector2i.ZERO
	for i in _battle.units.size():
		var u: Dictionary = _battle.units[i]
		if bool(u.get("cargo", false)):
			cargo_idx = i
			bname = str(u.get("name", ""))
			cargo_cell = u.get("cell", Vector2i.ZERO)
			break
	var style := _resolve_barricade_style(bname, stage_id)
	_barricade_prop_style = style
	if cargo_idx >= 0:
		_rebuild_styled_gate_debris(style, cargo_cell)
	if cargo_idx < 0 or cargo_idx >= _figures.size():
		return
	var fig := _figures[cargo_idx] as Node3D
	if fig == null:
		return
	var prev_prop := fig.get_node_or_null("EnvBarricadeProp")
	if prev_prop != null:
		fig.remove_child(prev_prop)
		prev_prop.free()
	var blender_pal := fig.get_node_or_null("Blender_Prop_MartialPalisade") as Node3D
	var pine_gate := fig.get_node_or_null("PineGate") as Node3D
	if style == "pine_palisade":
		if blender_pal != null:
			blender_pal.visible = true
		elif pine_gate != null:
			pine_gate.visible = true
		_ensure_barricade_ground_shadow(fig, style)
		return
	if blender_pal != null:
		blender_pal.visible = false
	if pine_gate != null:
		pine_gate.visible = false
	var prop := Node3D.new()
	prop.name = "EnvBarricadeProp"
	fig.add_child(prop)
	_populate_barricade_prop(prop, style, stage_id)
	_ensure_barricade_ground_shadow(fig, style)


func _rebuild_styled_gate_debris(style: String, cell: Vector2i) -> void:
	if _gate_debris == null or not is_instance_valid(_gate_debris):
		return
	for ch in _gate_debris.get_children():
		_gate_debris.remove_child(ch)
		ch.free()
	_gate_panels.clear()
	_gate_debris.position = _world_position(cell)
	_gate_debris.set_meta("debris_style", style)
	match style:
		"marble_balustrade":
			var marble_mat := StandardMaterial3D.new()
			marble_mat.albedo_color = Color("#f2eee4")
			marble_mat.roughness = 0.48
			if ResourceLoader.exists("res://assets/art/battle_stages_3d/pbr_white_marble_albedo.webp"):
				marble_mat.albedo_texture = load("res://assets/art/battle_stages_3d/pbr_white_marble_albedo.webp") as Texture2D
			var jade_mat := StandardMaterial3D.new()
			jade_mat.albedo_color = Color("#a8cec0")
			jade_mat.roughness = 0.40
			for side: float in [-1.0, 1.0]:
				var panel := Node3D.new()
				_gate_debris.add_child(panel)
				_gate_panels.append(panel)
				var post := _box(panel, Vector3(0.18, 0.56, 0.18), Vector3(0.0, 0.02, side * 0.16), Color("#f2eee4"))
				post.material_override = marble_mat
				var rail := _box(panel, Vector3(0.16, 0.11, 0.42), Vector3(-0.04, 0.22, -side * 0.04), Color("#ebe6dc"))
				rail.material_override = marble_mat
				var break_chip := _box(panel, Vector3(0.14, 0.09, 0.08), Vector3(-0.05, 0.22, -side * 0.25), Color("#cbd4d0"))
				break_chip.material_override = jade_mat
				var lotus := _box(panel, Vector3(0.14, 0.14, 0.14), Vector3(0.04, 0.34, side * 0.18), Color("#f8faf6"))
				lotus.material_override = marble_mat
				var base_stone := _box(_gate_debris, Vector3(0.24, 0.09, 0.24), Vector3(side * 0.08, 0.045, side * 0.36), Color("#dcd7cc"))
				base_stone.material_override = marble_mat
			_pose_gate_debris(1.0 if _gate_debris.visible else 0.0)
		"cargo_crates":
			for side: float in [-1.0, 1.0]:
				var panel := Node3D.new()
				_gate_debris.add_child(panel)
				_gate_panels.append(panel)
				_box(panel, Vector3(0.36, 0.12, 0.34), Vector3(0.0, -0.02, side * 0.08), Color("#7a5130"))
				var plank := _box(panel, Vector3(0.14, 0.42, 0.18), Vector3(side * 0.06, 0.12, -side * 0.04), Color("#8c5e38"))
				plank.rotation.x = side * 0.24
				var iron := _box(panel, Vector3(0.38, 0.04, 0.06), Vector3(0.0, 0.08, side * 0.08), Color("#2d3136"))
				_set_prop_metallic(iron, 0.65, 0.40)
			var spilled_silk := _box(_gate_debris, Vector3(0.30, 0.11, 0.32), Vector3(-0.14, 0.055, 0.14), Color("#9e3432"))
			spilled_silk.rotation.y = 0.42
			var silk_band := _box(_gate_debris, Vector3(0.32, 0.04, 0.08), Vector3(-0.14, 0.09, 0.14), Color("#d8b25c"))
			silk_band.rotation.y = 0.42
			_set_prop_metallic(silk_band, 0.55, 0.38)
			_pose_gate_debris(1.0 if _gate_debris.visible else 0.0)
		"sword_pedestal":
			for side: float in [-1.0, 1.0]:
				var panel := Node3D.new()
				_gate_debris.add_child(panel)
				_gate_panels.append(panel)
				_box(panel, Vector3(0.32, 0.22, 0.32), Vector3(0.0, 0.02, side * 0.10), Color("#8c7a65"))
				var trim := _box(panel, Vector3(0.34, 0.06, 0.34), Vector3(0.0, 0.10, side * 0.10), Color("#c29246"))
				_set_prop_metallic(trim, 0.65, 0.36)
			var fallen_blade := _box(_gate_debris, Vector3(0.05, 0.08, 0.48), Vector3(0.12, 0.06, -0.06), Color("#63727d"))
			fallen_blade.rotation.y = 0.52
			_set_prop_metallic(fallen_blade, 0.78, 0.28)
			_pose_gate_debris(1.0 if _gate_debris.visible else 0.0)
		"ruined_arch_rubble":
			for side: float in [-1.0, 1.0]:
				var panel := Node3D.new()
				_gate_debris.add_child(panel)
				_gate_panels.append(panel)
				_box(panel, Vector3(0.24, 0.38, 0.24), Vector3(0.0, 0.05, side * 0.14), Color("#9aa4ac"))
				_box(panel, Vector3(0.26, 0.14, 0.36), Vector3(0.02, 0.22, -side * 0.05), Color("#838e96"))
			_pose_gate_debris(1.0 if _gate_debris.visible else 0.0)
		"bamboo_fence":
			for side: float in [-1.0, 1.0]:
				var panel := Node3D.new()
				_gate_debris.add_child(panel)
				_gate_panels.append(panel)
				for z_o: float in [-0.10, 0.08]:
					_box(panel, Vector3(0.10, 0.58, 0.10), Vector3(0.0, 0.05, z_o), Color("#5b8d4d"))
				_box(panel, Vector3(0.11, 0.06, 0.34), Vector3(0.0, 0.12, 0.0), Color("#8cb86a"))
			_pose_gate_debris(1.0 if _gate_debris.visible else 0.0)
		_:
			for side: float in [-1.0, 1.0]:
				var panel := Node3D.new()
				_gate_debris.add_child(panel)
				_gate_panels.append(panel)
				_box(panel, Vector3(0.16, 0.78, 0.18), Vector3(0, 0.04, side * 0.18), PINE_GATE.darkened(0.12))
				_box(panel, Vector3(0.12, 0.65, 0.13), Vector3(0, -0.045, side * 0.02), PINE_GATE)
				for y: float in [-0.19, 0.16]:
					_box(panel, Vector3(0.13, 0.083, 0.40), Vector3(-0.053, y, -side * 0.045), PINE_GATE.lightened(0.20))
					var break_face := _box(panel, Vector3(0.12, 0.067, 0.025), Vector3(-0.055, y, -side * 0.243), Color("#b38b60"))
					break_face.rotation.x = side * 0.18
				_box(_gate_debris, Vector3(0.17, 0.075, 0.17), Vector3(0, 0.0375, side * 0.42), STONE)
			_pose_gate_debris(1.0 if _gate_debris.visible else 0.0)


func _populate_barricade_prop(prop: Node3D, style: String, stage_id: String = "") -> void:
	match style:
		"cargo_crates":
			prop.scale = Vector3.ONE * 0.84
			var crate_specs := [
				[Vector3(0.46, 0.36, 0.48), Vector3(-0.04, 0.18, -0.15), Color("#7a5130"), 0.16],
				[Vector3(0.42, 0.32, 0.44), Vector3(0.06, 0.16, 0.22), Color("#8c5e38"), -0.12],
				[Vector3(0.36, 0.28, 0.38), Vector3(-0.02, 0.48, -0.02), Color("#674226"), 0.08],
			]
			for spec: Array in crate_specs:
				var c_sz := spec[0] as Vector3
				var c_pos := spec[1] as Vector3
				var c_col := spec[2] as Color
				var c_rot := float(spec[3])
				var crate := _box(prop, c_sz, c_pos, c_col)
				crate.rotation.y = c_rot
				var c_mat := StandardMaterial3D.new()
				c_mat.albedo_color = c_col
				c_mat.roughness = 0.78
				if ResourceLoader.exists("res://assets/art/courtyard_3d/bluestone_normal.png"):
					c_mat.normal_enabled = true
					c_mat.normal_texture = load("res://assets/art/courtyard_3d/bluestone_normal.png") as Texture2D
					c_mat.normal_scale = 0.28
				crate.material_override = c_mat
				var iron_str := _box(prop, Vector3(c_sz.x + 0.02, 0.04, c_sz.z + 0.02), Vector3(c_pos.x, c_pos.y + c_sz.y * 0.32, c_pos.z), Color("#2d3136"))
				iron_str.rotation.y = c_rot
				_set_prop_metallic(iron_str, 0.65, 0.40)
			var silk := _box(prop, Vector3(0.34, 0.20, 0.36), Vector3(0.05, 0.42, 0.22), Color("#9e3432"))
			silk.rotation.y = -0.14
			var band := _box(prop, Vector3(0.36, 0.05, 0.38), Vector3(0.05, 0.43, 0.22), Color("#d8b25c"))
			band.rotation.y = -0.14
			_set_prop_metallic(band, 0.55, 0.38)
		"marble_balustrade":
			prop.rotation.y = 0.34

			var marble_mat := StandardMaterial3D.new()
			marble_mat.albedo_color = Color("#f5f2ea")
			marble_mat.roughness = 0.44
			marble_mat.emission_enabled = true
			marble_mat.emission = Color("#dbd5c8")
			marble_mat.emission_energy_multiplier = 0.34
			if ResourceLoader.exists("res://assets/art/battle_stages_3d/pbr_white_marble_albedo.webp"):
				marble_mat.albedo_texture = load("res://assets/art/battle_stages_3d/pbr_white_marble_albedo.webp") as Texture2D
			if ResourceLoader.exists("res://assets/art/battle_stages_3d/pbr_white_marble_normal.png"):
				marble_mat.normal_enabled = true
				marble_mat.normal_texture = load("res://assets/art/battle_stages_3d/pbr_white_marble_normal.png") as Texture2D
				marble_mat.normal_scale = 0.65

			var jade_mat := StandardMaterial3D.new()
			jade_mat.albedo_color = Color("#b8d8cc")
			jade_mat.roughness = 0.38
			jade_mat.emission_enabled = true
			jade_mat.emission = Color("#8eb8aa")
			jade_mat.emission_energy_multiplier = 0.24

			for mb_spec: Array in [
				[Vector3(0.42, 0.10, 1.02), Vector3(0.0, 0.05, 0.0), marble_mat],
				[Vector3(0.34, 0.08, 0.96), Vector3(0.0, 0.13, 0.0), marble_mat],
				[Vector3(0.24, 0.08, 0.96), Vector3(0.0, 0.72, 0.0), marble_mat],
				[Vector3(0.26, 0.04, 0.92), Vector3(0.0, 0.66, 0.0), jade_mat],
			]:
				var bn := _box(prop, mb_spec[0], mb_spec[1], Color("#f5f2ea"))
				bn.material_override = mb_spec[2] as Material

			for z_p: float in [-0.40, 0.40]:
				var pil_c := CylinderMesh.new()
				pil_c.top_radius = 0.095
				pil_c.bottom_radius = 0.108
				pil_c.height = 0.72
				pil_c.radial_segments = 14
				var pil := _part(prop, pil_c, Vector3(0.0, 0.46, z_p), Color("#f5f2ea"))
				pil.material_override = marble_mat
				var collar := _box(prop, Vector3(0.21, 0.05, 0.21), Vector3(0.0, 0.78, z_p), Color("#d8b25c"))
				_set_prop_metallic(collar, 0.65, 0.34)
				var lotus_s := SphereMesh.new()
				lotus_s.radius = 0.085
				lotus_s.height = 0.18
				var lotus := _part(prop, lotus_s, Vector3(0.0, 0.89, z_p), Color("#f8faf6"))
				lotus.material_override = marble_mat

			for z_s: float in [-0.20, 0.0, 0.20]:
				var bal_c := CylinderMesh.new()
				bal_c.top_radius = 0.042
				bal_c.bottom_radius = 0.052
				bal_c.height = 0.50
				bal_c.radial_segments = 12
				var bal := _part(prop, bal_c, Vector3(0.0, 0.41, z_s), Color("#edf3ef"))
				bal.material_override = marble_mat
				var vase_s := SphereMesh.new()
				vase_s.radius = 0.068
				vase_s.height = 0.13
				var vase := _part(prop, vase_s, Vector3(0.0, 0.38, z_s), Color("#e6f0ec"))
				vase.material_override = jade_mat

			if stage_id == "stage_century_music_square":
				var curb := _box(prop, Vector3(0.56, 0.12, 1.12), Vector3(0.14, 0.06, 0.0), Color("#d8d5cc"))
				curb.material_override = marble_mat
				var shrub_mat_a := StandardMaterial3D.new()
				shrub_mat_a.albedo_color = Color("#46885c")
				shrub_mat_a.roughness = 0.72
				shrub_mat_a.emission_enabled = true
				shrub_mat_a.emission = Color("#346b46")
				shrub_mat_a.emission_energy_multiplier = 0.22
				var shrub_mat_b := StandardMaterial3D.new()
				shrub_mat_b.albedo_color = Color("#62ab72")
				shrub_mat_b.roughness = 0.68
				shrub_mat_b.emission_enabled = true
				shrub_mat_b.emission = Color("#4a8a58")
				shrub_mat_b.emission_energy_multiplier = 0.24
				for bi in 5:
					var bz := -0.38 + float(bi) * 0.19
					var bm := SphereMesh.new()
					bm.radius = 0.13 + float(bi % 2) * 0.025
					bm.height = 0.22
					var bush := _part(prop, bm, Vector3(0.24 + float(bi % 2) * 0.04, 0.16, bz), Color("#46885c"))
					bush.material_override = shrub_mat_a if (bi % 2 == 0) else shrub_mat_b
				for fi in 6:
					var fz := -0.34 + float(fi) * 0.135
					var fm := SphereMesh.new()
					fm.radius = 0.042
					fm.height = 0.08
					var fl_col := Color("#ff9cb4") if (fi % 2 == 0) else Color("#ffd968")
					var fl := _part(prop, fm, Vector3(0.28 + float(fi % 2) * 0.04, 0.25 + float(fi % 3) * 0.02, fz), fl_col)
					_set_prop_emissive(fl, fl_col, 0.45)
		"sword_pedestal":
			_box(prop, Vector3(0.70, 0.14, 0.86), Vector3(0, 0.07, 0), Color("#7d6c59"))
			_box(prop, Vector3(0.56, 0.24, 0.70), Vector3(0, 0.26, 0), Color("#9e8870"))
			_box(prop, Vector3(0.60, 0.09, 0.74), Vector3(0, 0.42, 0), Color("#c9a578"))
			var rune_band := _box(prop, Vector3(0.58, 0.07, 0.72), Vector3(0, 0.26, 0), Color("#c29246"))
			_set_prop_metallic(rune_band, 0.65, 0.36)
			var blade := _box(prop, Vector3(0.05, 0.58, 0.12), Vector3(0, 0.72, 0), Color("#63727d"))
			blade.rotation.x = 0.06
			_set_prop_metallic(blade, 0.78, 0.28)
			var guard := _box(prop, Vector3(0.09, 0.06, 0.28), Vector3(0, 0.88, 0.01), Color("#d8af56"))
			_set_prop_metallic(guard, 0.72, 0.32)
			_box(prop, Vector3(0.06, 0.14, 0.06), Vector3(0, 0.98, 0.02), Color("#3c261b"))
		"ruined_arch_rubble":
			_box(prop, Vector3(0.62, 0.13, 0.90), Vector3(0, 0.065, 0), Color("#7e8992"))
			for spec: Array in [
				[Vector3(0.24, 0.72, 0.24), Vector3(0, 0.46, -0.32), Color("#9aa4ac"), Vector3(0.05, 0.0, -0.04)],
				[Vector3(0.24, 0.54, 0.24), Vector3(0.02, 0.37, 0.32), Color("#8c969f"), Vector3(-0.08, 0.0, 0.05)],
				[Vector3(0.26, 0.18, 0.84), Vector3(0.03, 0.58, -0.02), Color("#b0bac2"), Vector3(0.24, 0.0, 0.0)],
			]:
				var stone := _box(prop, spec[0], spec[1], spec[2])
				stone.rotation = spec[3]
			var glow_rune := _box(prop, Vector3(0.26, 0.18, 0.09), Vector3(0, 0.46, -0.32), Color("#b8ecff"))
			_set_prop_emissive(glow_rune, Color("#b8ecff"), 1.05)
		"bamboo_fence":
			for y_bar: float in [0.24, 0.58]:
				_box(prop, Vector3(0.11, 0.07, 0.88), Vector3(0, y_bar, 0), Color("#78a85e"))
			for z_p: float in [-0.34, -0.17, 0.0, 0.17, 0.34]:
				var cyl := CylinderMesh.new()
				cyl.top_radius = 0.055
				cyl.bottom_radius = 0.062
				cyl.height = 0.84
				var post := _part(prop, cyl, Vector3(0, 0.42, z_p), Color("#4c7e48"))
				post.rotation.x = z_p * 0.08
				_box(prop, Vector3(0.13, 0.04, 0.13), Vector3(0, 0.24, z_p), Color("#caa968"))


func _set_prop_metallic(mesh_inst: MeshInstance3D, metal: float, rough: float) -> void:
	if mesh_inst.material_override is StandardMaterial3D:
		var m := mesh_inst.material_override as StandardMaterial3D
		m.metallic = metal
		m.roughness = rough


func _set_prop_emissive(mesh_inst: MeshInstance3D, col: Color, energy: float) -> void:
	if mesh_inst.material_override is StandardMaterial3D:
		var m := mesh_inst.material_override as StandardMaterial3D
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = energy


func set_battle_audio_enabled(enabled: bool) -> void:
	super.set_battle_audio_enabled(enabled)
	if _wuxia_audio != null:
		_wuxia_audio.set_audio_enabled(enabled)


func cycle_courtyard_weather() -> String:
	if _realism == null:
		return "辰时·晨光"
	var info := _realism.cycle_weather_preset()
	_apply_weather_info(info)
	return str(info.get("label", "辰时·晨光"))


func set_courtyard_weather(preset_id: String) -> String:
	if _realism == null:
		return "辰时·晨光"
	var info := _realism.set_weather_preset(preset_id)
	_apply_weather_info(info)
	return str(info.get("label", "辰时·晨光"))


func current_weather_preset() -> String:
	return _realism.current_weather_preset() if _realism != null else "morning_clear"


func _apply_weather_info(info: Dictionary) -> void:
	var pid := str(info.get("preset", "morning_clear"))
	var lbl := str(info.get("label", "辰时·晨光"))
	var env_t: Color = info.get("env_tint", Color.WHITE)
	var rim_c: Color = info.get("rim_col", Color(1.0, 0.9, 0.7, 0.16))
	var wet := float(info.get("wet_sheen", 0.0))
	var svec: Vector2 = info.get("sun_shadow_vec", Vector2(0.56, -0.48))
	var salpha := float(info.get("sun_shadow_alpha", 0.34))
	for idx: int in _standees:
		_standees[idx].set_weather_lighting(env_t, rim_c, wet, svec, salpha)
	if _vfx != null:
		_vfx.set_lighting_baseline(
			float(info.get("sun_energy", 1.15)),
			float(info.get("amb_energy", 0.43)),
			info.get("amb_color", Color("#9db0c2"))
		)
	if _wuxia_audio != null:
		_wuxia_audio.set_wet_rain_mode(wet > 0.5)
	if _painted_plate_mode:
		_ensure_painted_sky_transparent()
	if _post_mat != null:
		_post_mat.set_shader_parameter("cas_sharp", _effective_post_cas_sharp())
		match pid:
			"sunset_glow":
				_post_mat.set_shader_parameter("bloom_strength", 0.10)
				_post_mat.set_shader_parameter("bloom_threshold", 0.89)
				_post_mat.set_shader_parameter("shadow_grade", Vector3(0.93, 0.92, 1.05))
				_post_mat.set_shader_parameter("highlight_grade", Vector3(1.09, 0.97, 0.88))
				_post_mat.set_shader_parameter("saturation_boost", 1.12)
				_post_mat.set_shader_parameter("contrast_boost", 1.05)
			"night_rain":
				_post_mat.set_shader_parameter("bloom_strength", 0.11)
				_post_mat.set_shader_parameter("bloom_threshold", 0.88)
				_post_mat.set_shader_parameter("shadow_grade", Vector3(0.90, 0.95, 1.08))
				_post_mat.set_shader_parameter("highlight_grade", Vector3(1.08, 0.99, 0.88))
				_post_mat.set_shader_parameter("saturation_boost", 1.06)
				_post_mat.set_shader_parameter("contrast_boost", 1.05)
			_:
				_post_mat.set_shader_parameter("bloom_strength", 0.07)
				_post_mat.set_shader_parameter("bloom_threshold", 0.92)
				_post_mat.set_shader_parameter("shadow_grade", Vector3(0.95, 0.99, 1.04))
				_post_mat.set_shader_parameter("highlight_grade", Vector3(1.05, 1.01, 0.95))
				_post_mat.set_shader_parameter("saturation_boost", 1.08)
				_post_mat.set_shader_parameter("contrast_boost", 1.04)
	weather_changed.emit(pid, lbl)


func set_unit_statuses(status_map: Dictionary) -> void:
	_unit_status_badges = status_map.duplicate(true)
	_update_tags()


func set_unit_mask_phases(phase_map: Dictionary) -> void:
	_unit_mask_phases = phase_map.duplicate(true)
	_update_tags()


func set_damage_previews(preview_map: Dictionary) -> void:
	_damage_preview_map = preview_map.duplicate(true)
	_update_tags()


func _effective_post_cas_sharp() -> float:
	var taps := int(SettingsStore.graphics_profile().get("shadow_taps", 12))
	if taps >= 12:
		return 0.26
	if taps >= 6:
		return 0.12
	return 0.0


func _emit_century_park_clash_fx(atk_pos: Vector3, tgt_pos: Vector3, primary_col: Color, secondary_col: Color, decal_kind: String, tilt_deg := 24.0, is_heavy := false) -> void:
	var cp_flag: Variant = get("century_park_cd_enabled")
	if not (cp_flag is bool and (cp_flag as bool)):
		return
	if _vfx != null and is_inside_tree() and _vfx.has_method("spawn_century_park_ribbon_slash_3d"):
		_vfx.call("spawn_century_park_ribbon_slash_3d", tgt_pos + Vector3(0.0, 0.88, 0.0), atk_pos, primary_col, secondary_col, tilt_deg, 1.28 if is_heavy else 1.08, is_heavy)
	if has_method("spawn_century_park_battle_decal"):
		call("spawn_century_park_battle_decal", tgt_pos, decal_kind, primary_col, Vector2(tgt_pos.x - atk_pos.x, tgt_pos.z - atk_pos.z))
	if has_method("pulse_world_qi_impulse"):
		var imp_dir := Vector2(tgt_pos.x - atk_pos.x, tgt_pos.z - atk_pos.z)
		call("pulse_world_qi_impulse", tgt_pos, imp_dir, 1.15 if is_heavy else 0.72)
	if is_heavy and has_method("trigger_boost_spotlight"):
		call("trigger_boost_spotlight", tgt_pos, primary_col, 0.44, 0.90)
	if is_heavy and has_method("trigger_wuxia_impact_frame"):
		call("trigger_wuxia_impact_frame", tgt_pos, primary_col, 0.85)


func trigger_impact_juice(attacker_idx: int, defender_indices: Array[int], heavy := false, callout := "", accent_hex := "") -> void:
	var defs: Array[int] = []
	var impact_vec := Vector3.ZERO
	var atk_pos: Vector3 = _world_position(_battle.units[attacker_idx].cell) if (_battle != null and attacker_idx >= 0 and attacker_idx < _battle.units.size()) else Vector3.ZERO
	for di: int in defender_indices:
		if di >= 0 and di < _battle.units.size():
			defs.append(di)
			impact_vec += (_world_position(_battle.units[di].cell) - atk_pos)
	var atk_uid := str(_battle.units[attacker_idx].get("id", "")) if (_battle != null and attacker_idx >= 0 and attacker_idx < _battle.units.size()) else ""
	var atk_st_style := "lotus" if atk_uid in ["chuxi", "fellow_chuxi"] else ("crimson_flame" if atk_uid in ["hongying", "fellow_hongying"] else ("mask_opera" if atk_uid in ["boss_moxiaosheng", "ally_moxiaosheng"] else ("heavy_iron" if atk_uid in ["boss_xiaozhige", "ally_xiaozhige"] else "")))
	if not defs.is_empty():
		var hs_dur := 0.088 if heavy else 0.052
		if atk_st_style == "lotus":
			# 1-2 graceful light frames for Lin Chuxi
			hs_dur = 0.034 if heavy else 0.022
		elif atk_st_style in ["crimson_flame", "heavy_iron"]:
			# 3-4 crisp heavy frames for Zhu Hongying / Xiao Zhige
			hs_dur = 0.072 if heavy else 0.058
		_apply_asymmetric_hitstop(attacker_idx, defs, hs_dur, heavy or atk_st_style in ["crimson_flame", "heavy_iron"])
	if heavy or not defs.is_empty():
		trigger_camera_punch(impact_vec, 0.14 if heavy else 0.075, -0.22 if heavy else -0.10, 0.34 if heavy else 0.24)
	var default_col := LOTUS_CYAN_INK if atk_st_style == "lotus" else (CRIMSON_RED_INK if atk_st_style == "crimson_flame" else (OPERA_RED_INK if atk_st_style == "mask_opera" else (HEAVY_IRON_GOLD if atk_st_style == "heavy_iron" else (Color("#ffe488") if heavy else Color("#8cf2d8")))))
	var use_col := Color(accent_hex) if not accent_hex.is_empty() else default_col
	if not callout.is_empty() and _vfx != null and _standees.has(attacker_idx):
		_standees[attacker_idx].pulse_rim_light(use_col, 0.85 if heavy else 0.55, 0.38)
	if _vfx != null:
		for di_hit: int in defs:
			if _standees.has(di_hit):
				_standees[di_hit].pulse_rim_light(Color("#ff9b82"), 0.78 if heavy else 0.48, 0.24)
	if heavy and not callout.is_empty() and not defs.is_empty():
		spawn_unit_callout(defs[0], "★ " + callout + "！", use_col.to_html(), true)
	if _vfx != null and not defs.is_empty() and is_inside_tree():
		var ep := _world_position(_battle.units[defs[0]].cell) + Vector3(0.0, 0.88, 0.0)
		var vfx_col := use_col
		var sub_fx := LOTUS_PINK_INK if atk_st_style == "lotus" else (GINKGO_GOLD_INK if atk_st_style == "crimson_flame" else (OPERA_DARK_INK if atk_st_style == "mask_opera" else (HEAVY_IRON_DARK if atk_st_style == "heavy_iron" else Color.TRANSPARENT)))
		_vfx.spawn_3d_slash_arc(ep, 1.0, vfx_col, -18.0 if heavy else 22.0, 1.15 if heavy else 0.92, 0.78, 0.24)
		_vfx.spawn_clash_sparks(ep, vfx_col, 0.95 if heavy else 0.75, impact_vec.normalized() if impact_vec.length_squared() > 0.01 else Vector3.RIGHT)
		if sub_fx != Color.TRANSPARENT:
			_vfx.spawn_clash_sparks(ep + Vector3(0.0, 0.14, 0.0), sub_fx, 0.92 if heavy else 0.78, Vector3.UP)
	if not defs.is_empty():
		var hit_wp := _world_position(_battle.units[defs[0]].cell)
		var sub_c := LOTUS_PINK_INK if atk_st_style == "lotus" else (GINKGO_GOLD_INK if atk_st_style == "crimson_flame" else use_col.lightened(0.25))
		var d_kind := "lotus_frost" if atk_st_style == "lotus" else ("scorch_ember" if atk_st_style == "crimson_flame" else ("impact_crater" if heavy else "sword_slash"))
		_emit_century_park_clash_fx(atk_pos, hit_wp, use_col, sub_c, d_kind, -18.0 if heavy else 22.0, heavy)
	elif heavy and not defs.is_empty() and has_method("trigger_boost_spotlight"):
		call("trigger_boost_spotlight", _world_position(_battle.units[defs[0]].cell), use_col, 0.42, 0.88)


func play_unit_martial_hit_fx(attacker_idx: int, defender_indices: Array[int], weapon_style: String, effect_kind := "strike", is_heavy := false) -> void:
	if _battle == null or defender_indices.is_empty():
		return
	var defs: Array[int] = []
	for di: int in defender_indices:
		if di >= 0 and di < _battle.units.size():
			defs.append(di)
	if defs.is_empty():
		return
	var tgt_pos: Vector3 = _world_position(_battle.units[defs[0]].cell)
	var ep := tgt_pos + Vector3(0.0, 0.88, 0.0)
	var atk_pos: Vector3 = _world_position(_battle.units[attacker_idx].cell) if (attacker_idx >= 0 and attacker_idx < _battle.units.size()) else tgt_pos + Vector3(-1.0, 0.0, 0.0)
	var hit_dir := (tgt_pos - atk_pos).normalized() if (tgt_pos - atk_pos).length_squared() > 0.01 else Vector3.RIGHT
	var hit_cue := _signature_weapon_cue(weapon_style)
	if not hit_cue.is_empty() and _wuxia_audio != null:
		_wuxia_audio.play_cue(hit_cue, 0.5 if is_heavy else -1.0)
	match weapon_style:
		"lotus":
			_apply_asymmetric_hitstop(attacker_idx, defs, 0.032, false)
			if _vfx != null and is_inside_tree():
				_vfx.spawn_3d_slash_arc(ep, 1.0, Color("#58d8c2"), 26.0, 1.12 if is_heavy else 0.94, 0.80, 0.22)
				_vfx.spawn_3d_slash_arc(ep + Vector3(0.0, 0.12, 0.0), 1.0, Color("#f6a8c0"), -22.0, 1.04, 0.75, 0.24)
				_vfx.spawn_clash_sparks(ep, Color("#f6a8c0"), 0.88, Vector3.UP)
		"crimson_flame":
			_apply_asymmetric_hitstop(attacker_idx, defs, 0.062, true)
			trigger_camera_punch(tgt_pos - atk_pos, 0.15 if is_heavy else 0.10, -0.22 if is_heavy else -0.14, 0.34)
			if _vfx != null and is_inside_tree():
				_vfx.spawn_3d_slash_arc(ep, 1.0, Color("#e8422e"), -34.0, 1.24 if is_heavy else 1.06, 0.92, 0.24)
				_vfx.spawn_qi_shockwave_ring(tgt_pos, Color("#f5c142"), 1.85 if is_heavy else 1.45, 0.42)
				_vfx.spawn_clash_sparks(ep, Color("#f5c142"), 1.12, hit_dir)
		"mask_opera":
			_apply_asymmetric_hitstop(attacker_idx, defs, 0.075 if is_heavy else 0.052, is_heavy)
			if _vfx != null and is_inside_tree():
				_vfx.spawn_3d_slash_arc(ep, 1.0, OPERA_RED_INK, 38.0, 1.16, 0.88, 0.22)
				_vfx.spawn_3d_slash_arc(ep, 1.0, Color("#6b3b58"), -38.0, 1.10, 0.84, 0.22)
				_vfx.spawn_clash_sparks(ep, OPERA_RED_INK, 0.96, Vector3.UP)
		"heavy_iron":
			_apply_asymmetric_hitstop(attacker_idx, defs, 0.078, true)
			trigger_camera_punch(tgt_pos - atk_pos, 0.17, -0.26, 0.38)
			if _vfx != null and is_inside_tree():
				_vfx.spawn_qi_shockwave_ring(tgt_pos, HEAVY_IRON_GOLD, 2.15 if is_heavy else 1.65, 0.46)
				_vfx.spawn_3d_slash_arc(ep, 1.0, HEAVY_IRON_GOLD, -44.0, 1.28, 0.94, 0.28)
			if _realism != null and is_inside_tree():
				_realism.spawn_battle_scar(tgt_pos, "crater")
		_:
			var hs := 0.078 if is_heavy else 0.045
			_apply_asymmetric_hitstop(attacker_idx, defs, hs, is_heavy)
			if _vfx != null and is_inside_tree():
				var c_fx := FROST_INK if weapon_style == "frost" else Color("#7ce8ff")
				_vfx.spawn_3d_slash_arc(ep, 1.0, c_fx, -24.0 if effect_kind == "uppercut" else 20.0, 1.08, 0.84, 0.22)
				_vfx.spawn_clash_sparks(ep, c_fx, 0.88, hit_dir)
	var cw_col := LOTUS_CYAN_INK if weapon_style == "lotus" else (CRIMSON_RED_INK if weapon_style == "crimson_flame" else (OPERA_RED_INK if weapon_style == "mask_opera" else (HEAVY_IRON_GOLD if weapon_style == "heavy_iron" else (FROST_INK if weapon_style == "frost" else Color("#7ce8ff")))))
	var cw_sub := LOTUS_PINK_INK if weapon_style == "lotus" else (GINKGO_GOLD_INK if weapon_style == "crimson_flame" else cw_col.lightened(0.25))
	var cw_decal := "lotus_frost" if weapon_style in ["lotus", "frost"] else ("scorch_ember" if weapon_style == "crimson_flame" else ("impact_crater" if weapon_style == "heavy_iron" or is_heavy else "sword_slash"))
	_emit_century_park_clash_fx(atk_pos, tgt_pos, cw_col, cw_sub, cw_decal, -24.0 if is_heavy else 22.0, is_heavy)


func play_style_signature_fx(attacker_idx: int, defender_indices: Array[int], style_id: String, is_sig := false) -> void:
	var atk_pos: Vector3 = _world_position(_battle.units[attacker_idx].cell) if (_battle != null and attacker_idx >= 0 and attacker_idx < _battle.units.size()) else Vector3.ZERO
	var tgt_pos: Vector3 = atk_pos + Vector3(1.1, 0.0, 0.0)
	if _battle != null and not defender_indices.is_empty():
		var d0 := int(defender_indices[0])
		if d0 >= 0 and d0 < _battle.units.size():
			tgt_pos = _world_position(_battle.units[d0].cell)
	var slash_dir := (tgt_pos - atk_pos).normalized() if (tgt_pos - atk_pos).length_squared() > 0.01 else Vector3.RIGHT
	match style_id:
		"style_songfeng":
			var c_sf := Color("#66e2b4")
			if _standees.has(attacker_idx) and is_instance_valid(_standees[attacker_idx]):
				_standees[attacker_idx].pulse_rim_light(c_sf, 0.90 if is_sig else 0.65, 0.50)
				_standees[attacker_idx].play_heal_aura(_presentation_tween())
			if _vfx != null and is_inside_tree():
				_vfx.spawn_qi_shockwave_ring(atk_pos, c_sf, 2.25 if is_sig else 1.55, 0.52)
			if _realism != null and is_inside_tree():
				_realism.trigger_qi_gust(atk_pos, 2.6, 0.95 if is_sig else 0.70, Vector3.RIGHT, is_sig)
		"style_tingyu":
			var c_ty := Color("#68d8ff")
			if _standees.has(attacker_idx) and is_instance_valid(_standees[attacker_idx]):
				_standees[attacker_idx].pulse_rim_light(c_ty, 0.92 if is_sig else 0.70, 0.42)
				_standees[attacker_idx].start_afterimage_trail(5 if is_sig else 3, 0.036, c_ty)
			if _vfx != null and is_inside_tree():
				var ep := tgt_pos + Vector3(0.0, 0.92, 0.0)
				_vfx.spawn_3d_slash_arc(ep, 1.0, c_ty, 28.0, 1.18 if is_sig else 0.95, 0.85, 0.22)
				_vfx.spawn_3d_slash_arc(ep, 1.0, c_ty.lightened(0.20), -26.0, 1.10 if is_sig else 0.88, 0.82, 0.24)
				_vfx.spawn_clash_sparks(ep, c_ty, 1.0 if is_sig else 0.78, slash_dir)
			trigger_camera_punch(tgt_pos - atk_pos, 0.10 if is_sig else 0.06, -0.15 if is_sig else -0.09, 0.26)
		"style_cangya":
			var c_cy := Color("#ffb258")
			if _standees.has(attacker_idx) and is_instance_valid(_standees[attacker_idx]):
				_standees[attacker_idx].pulse_rim_light(c_cy, 0.96 if is_sig else 0.72, 0.48)
			if _vfx != null and is_inside_tree():
				var ep2 := tgt_pos + Vector3(0.0, 0.86, 0.0)
				_vfx.spawn_qi_shockwave_ring(tgt_pos, c_cy, 2.05 if is_sig else 1.40, 0.44)
				_vfx.spawn_3d_slash_arc(ep2, 1.0, c_cy, -42.0, 1.32 if is_sig else 1.05, 0.90, 0.28)
				_vfx.spawn_clash_sparks(ep2, c_cy, 1.15 if is_sig else 0.85, Vector3.UP)
			if _realism != null and is_inside_tree():
				_realism.spawn_battle_scar(tgt_pos, "crater")
			if not defender_indices.is_empty():
				_apply_asymmetric_hitstop(attacker_idx, defender_indices, 0.105 if is_sig else 0.072, true)
			trigger_camera_punch(tgt_pos - atk_pos, 0.16 if is_sig else 0.11, -0.24 if is_sig else -0.15, 0.36)
	if has_method("trigger_boost_spotlight"):
		var s_col := Color("#66e2b4") if style_id == "style_songfeng" else (Color("#68d8ff") if style_id == "style_tingyu" else Color("#ffb258"))
		call("trigger_boost_spotlight", tgt_pos, s_col, 0.48, 1.0 if is_sig else 0.78)
		if is_sig and has_method("trigger_ink_domain_shift"):
			call("trigger_ink_domain_shift", tgt_pos, s_col, 0.88, 0.84)
	var sig_col := Color("#66e2b4") if style_id == "style_songfeng" else (Color("#68d8ff") if style_id == "style_tingyu" else Color("#ffb258"))
	var sig_dec := "lotus_frost" if style_id == "style_songfeng" else ("impact_crater" if style_id == "style_cangya" else "sword_slash")
	_emit_century_park_clash_fx(atk_pos, tgt_pos, sig_col, sig_col.lightened(0.28), sig_dec, 26.0, is_sig)


func spawn_unit_callout(unit_idx: int, text: String, accent_hex := "#ffe588", is_heavy := true, style_kind := "") -> void:
	if _battle == null or unit_idx < 0 or unit_idx >= _battle.units.size() or text.is_empty():
		return
	var wpos: Vector3 = _world_position(_battle.units[unit_idx].cell) + Vector3(0.0, 1.48, 0.0)
	_add_pop(wpos, text, Color(accent_hex), 0.0, is_heavy, style_kind)


func play_edge_hazard_knockback_fx(target_idx: int, cell: Vector2i, is_water: bool, bonus_dmg: int, is_ko := false) -> void:
	if _battle == null or target_idx < 0 or target_idx >= _battle.units.size():
		return
	var wpos := _world_position(cell)
	if is_water:
		if _wuxia_audio != null:
			_wuxia_audio.play_cue("skid_stone", 0.5)
			_wuxia_audio.play_cue("frost_chime", 0.4)
		if _vfx != null and is_inside_tree():
			_vfx.spawn_water_splash_burst_3d(wpos, 1.15 if is_ko else 0.98)
		trigger_camera_punch(Vector3(0.0, -0.6, 0.8), 0.14 if is_ko else 0.10, -0.18, 0.34)
		_add_pop(wpos + Vector3(0.0, 1.38, 0.0), "逼水落澜! −%d" % bonus_dmg, Color("#8cf4ff"), 0.0, true, "water")
	else:
		if _wuxia_audio != null:
			_wuxia_audio.play_cue("stone_boom", 0.6)
		if _vfx != null and is_inside_tree():
			_vfx.spawn_impact_flash_and_sparks_3d(wpos + Vector3(0.0, 0.72, 0.0), Vector3.UP, Color("#ffd482"), 1.05, true)
			_vfx.spawn_qi_shockwave_ring(wpos, Color("#ffd482"), 1.75, 0.36)
		trigger_camera_punch(Vector3.UP, 0.14, -0.18, 0.34)
		_add_pop(wpos + Vector3(0.0, 1.38, 0.0), "震落撞壁! −%d" % bonus_dmg, Color("#ffe088"), 0.0, true, "break")
	if is_ko:
		_pulse_cinematic_camera(wpos, 0.80, 0.44)


func play_relic_trigger_fx(unit_idx: int, target_indices: Array[int], accent_hex: String, fx_kind := "burst", callout := "") -> void:
	if _battle == null or unit_idx < 0 or unit_idx >= _battle.units.size():
		return
	var col := Color(accent_hex if not accent_hex.is_empty() else "#ffd970")
	var atk_pos: Vector3 = _world_position(_battle.units[unit_idx].cell)
	var tgt_pos: Vector3 = atk_pos + Vector3(0.8, 0.0, 0.0)
	if not target_indices.is_empty():
		var t0 := int(target_indices[0])
		if t0 >= 0 and t0 < _battle.units.size():
			tgt_pos = _world_position(_battle.units[t0].cell)
	if _standees.has(unit_idx) and is_instance_valid(_standees[unit_idx]):
		_standees[unit_idx].pulse_rim_light(col, 0.88, 0.42)
	if not callout.is_empty():
		spawn_unit_callout(unit_idx, callout, accent_hex if not accent_hex.is_empty() else "#ffd970", true)
	if _vfx != null and is_inside_tree():
		_vfx.spawn_qi_shockwave_ring(tgt_pos if (fx_kind == "slash" and not target_indices.is_empty()) else atk_pos, col, 1.45, 0.38)
		if fx_kind == "slash" or fx_kind == "star":
			var ep := tgt_pos + Vector3(0.0, 0.88, 0.0)
			var slash_dir := (tgt_pos - atk_pos).normalized() if (tgt_pos - atk_pos).length_squared() > 0.01 else Vector3.RIGHT
			_vfx.spawn_3d_slash_arc(ep, 1.0, col, -28.0, 1.12, 0.82, 0.22)
			_vfx.spawn_clash_sparks(ep, col, 0.92, slash_dir)
		else:
			_vfx.spawn_clash_sparks(atk_pos + Vector3(0.0, 0.72, 0.0), col, 0.78, Vector3.UP)


func _apply_global_hitstop(duration := 0.060) -> void:
	_hitstop_remaining = maxf(_hitstop_remaining, duration)
	if _showcase_tween != null and _showcase_tween.is_valid():
		_showcase_tween.set_speed_scale(0.03)
	for idx: int in _standees:
		_standees[idx].trigger_hitstop(duration)


## Asymmetric Martial Hitstop: Attacker freezes in razor peak-extension while Defenders vibrate at 58Hz!
func _apply_asymmetric_hitstop(attacker_idx: int, defenders: Array[int], duration := 0.068, heavy_blow := false) -> void:
	_hitstop_remaining = maxf(_hitstop_remaining, duration)
	if _showcase_tween != null and _showcase_tween.is_valid():
		_showcase_tween.set_speed_scale(0.03)
	if _standees.has(attacker_idx):
		_standees[attacker_idx].trigger_hitstop(duration)
	var amp := 0.068 if heavy_blow else 0.050
	for did in defenders:
		if _standees.has(did):
			_standees[did].trigger_hitstop(duration * 0.45)
			_standees[did].trigger_hit_vibration(duration * 1.25, amp)
		_hp_bar_shake[did] = maxf(float(_hp_bar_shake.get(did, 0.0)), 0.16 if heavy_blow else 0.11)


func _apply_showcase_hp_damage(tid: int, dmg_amount: int) -> void:
	if _battle == null or tid < 0 or tid >= _battle.units.size():
		return
	var max_h := maxf(1.0, float(_battle.units[tid].max_hp))
	var cur_loss := float(_showcase_hp_loss.get(tid, 0.0))
	var cur_ratio := clampf((max_h - cur_loss) / max_h, 0.16, 1.0)
	if not _hp_trail_ratio.has(tid) or float(_hp_trail_ratio[tid]) < cur_ratio:
		_hp_trail_ratio[tid] = cur_ratio
	_hp_trail_hold[tid] = 0.24
	_hp_bar_shake[tid] = 0.16
	# Keep showcase dummy alive at >= 18% HP so every preview blow visibly chunks a bright white drain bar!
	_showcase_hp_loss[tid] = minf(max_h * 0.82, cur_loss + float(maxi(1, dmg_amount)))


func _ensure_camera_rig_initialized() -> void:
	if _camera == null or _cam_rig_initialized or _painted_plate_mode:
		return
	var arm: Vector3 = _wide_camera_transform.basis.z.normalized()
	if arm.length_squared() < 0.01:
		arm = Vector3(0.32, 0.62, 0.72).normalized()
	_default_cam_pitch = clampf(asin(clampf(arm.y, 0.25, 0.92)), CAM_MIN_PITCH_RAD, CAM_MAX_PITCH_RAD)
	_default_cam_yaw = atan2(arm.x, arm.z)
	_default_cam_target = Vector3(0.15, 0.44, 0.15)
	_default_cam_size = clampf(_wide_camera_size() * 0.82, 5.30, 6.40) if not _live_battle else clampf(_camera.size, 4.50, 8.50)
	_base_showcase_cam_size = _default_cam_size
	_cam_rig_initialized = true
	_cam_target_goal = _default_cam_target
	_cam_cur_target = _default_cam_target
	_cam_yaw_goal = _default_cam_yaw
	_cam_cur_yaw = _default_cam_yaw
	_cam_pitch_goal = _default_cam_pitch
	_cam_cur_pitch = _default_cam_pitch
	_cam_size_goal = _default_cam_size
	_cam_cur_size = _default_cam_size
	_apply_camera_rig()


func _fit_camera() -> void:
	super._fit_camera()
	if _camera == null:
		return
	if _painted_plate_mode:
		if _review_frame.is_empty() and _entrance_camera_from.is_empty():
			_apply_camera_rig()
		_sync_painted_plate_transform()
		return
	var was_custom := is_camera_view_modified()
	_ensure_camera_rig_initialized()
	if not was_custom and _review_frame.is_empty():
		_default_cam_size = clampf(_wide_camera_size() * 0.82, 5.30, 6.40) if not _live_battle else clampf(_camera.size, 4.50, 8.50)
		_cam_size_goal = _default_cam_size
		_cam_cur_size = _default_cam_size
	if _review_frame.is_empty() and _entrance_camera_from.is_empty():
		_apply_camera_rig()


func is_camera_view_modified() -> bool:
	if not _cam_rig_initialized:
		return false
	var dyaw := absf(angle_difference(_default_cam_yaw, _cam_yaw_goal))
	var dpitch := absf(_cam_pitch_goal - _default_cam_pitch)
	var dsz := absf(_cam_size_goal - _default_cam_size)
	var dpan := Vector2(_cam_target_goal.x - _default_cam_target.x, _cam_target_goal.z - _default_cam_target.z).length()
	return dyaw > 0.03 or dpitch > 0.03 or dsz > 0.12 or dpan > 0.14


func get_camera_rig_state() -> Dictionary:
	_ensure_camera_rig_initialized()
	return {
		"yaw_deg": rad_to_deg(_cam_cur_yaw),
		"pitch_deg": rad_to_deg(_cam_cur_pitch),
		"size": _cam_cur_size,
		"zoom_ratio": _default_cam_size / maxf(0.5, _cam_cur_size),
		"target": _cam_cur_target,
		"is_custom": is_camera_view_modified(),
	}


func nudge_zoom_step(zoom_mult: float) -> void:
	zoom_camera(zoom_mult)


func reset_camera_view(instant := false) -> void:
	_ensure_camera_rig_initialized()
	_cam_target_goal = _default_cam_target
	# Unwind yaw goal to the nearest equivalent angle to _default_cam_yaw for shortest-arc smooth return!
	_cam_yaw_goal = _cam_cur_yaw + angle_difference(_cam_cur_yaw, _default_cam_yaw)
	_cam_pitch_goal = _default_cam_pitch
	_cam_size_goal = _default_cam_size
	_cam_hud_toast_timer = 1.45
	if instant:
		_cam_cur_target = _default_cam_target
		_cam_cur_yaw = _default_cam_yaw
		_cam_yaw_goal = _default_cam_yaw
		_cam_cur_pitch = _default_cam_pitch
		_cam_cur_size = _default_cam_size
		_apply_camera_rig()
	_emit_camera_state_if_needed(true)


func orbit_camera(yaw_delta_rad: float, pitch_delta_rad: float, instant := false) -> void:
	_ensure_camera_rig_initialized()
	_cam_yaw_goal += yaw_delta_rad
	_cam_pitch_goal = clampf(_cam_pitch_goal + pitch_delta_rad, CAM_MIN_PITCH_RAD, CAM_MAX_PITCH_RAD)
	_cam_hud_toast_timer = 1.75
	if instant:
		_cam_cur_yaw = _cam_yaw_goal
		_cam_cur_pitch = _cam_pitch_goal
		_apply_camera_rig()
	_emit_camera_state_if_needed()


func pan_camera_world(world_xz_delta: Vector2, instant := false) -> void:
	_ensure_camera_rig_initialized()
	if _is_painted_plate_locked():
		_cam_target_goal = _clamp_painted_plate_target(_cam_target_goal + Vector3(world_xz_delta.x, 0.0, world_xz_delta.y), _cam_size_goal)
	else:
		_cam_target_goal.x = clampf(_cam_target_goal.x + world_xz_delta.x, CAM_PAN_MIN.x, CAM_PAN_MAX.x)
		_cam_target_goal.z = clampf(_cam_target_goal.z + world_xz_delta.y, CAM_PAN_MIN.y, CAM_PAN_MAX.y)
	_cam_hud_toast_timer = 1.75
	if instant:
		_cam_cur_target = _cam_target_goal
		_apply_camera_rig()
	_emit_camera_state_if_needed()


func pan_camera_screen(screen_delta: Vector2) -> void:
	if _camera == null or _viewport == null:
		return
	_ensure_camera_rig_initialized()
	var m_per_px: float = _camera.size / maxf(1.0, size.y)
	var cam_r := Vector3(_camera.global_basis.x.x, 0.0, _camera.global_basis.x.z)
	if cam_r.length_squared() < 0.0001:
		cam_r = Vector3.RIGHT
	else:
		cam_r = cam_r.normalized()
	var cam_fwd := Vector3(-_camera.global_basis.z.x, 0.0, -_camera.global_basis.z.z)
	if cam_fwd.length_squared() < 0.0001:
		cam_fwd = Vector3.FORWARD
	else:
		cam_fwd = cam_fwd.normalized()
	var sin_p: float = maxf(0.32, sin(_cam_cur_pitch))
	var move_3d: Vector3 = -cam_r * (screen_delta.x * m_per_px) + cam_fwd * (screen_delta.y * m_per_px / sin_p)
	if _is_painted_plate_locked():
		_cam_target_goal = _clamp_painted_plate_target(_cam_target_goal + Vector3(move_3d.x, 0.0, move_3d.z), _cam_size_goal)
		_cam_cur_target = _clamp_painted_plate_target(_cam_cur_target.lerp(_cam_target_goal, 0.65), _cam_cur_size)
	else:
		_cam_target_goal.x = clampf(_cam_target_goal.x + move_3d.x, CAM_PAN_MIN.x, CAM_PAN_MAX.x)
		_cam_target_goal.z = clampf(_cam_target_goal.z + move_3d.z, CAM_PAN_MIN.y, CAM_PAN_MAX.y)
		_cam_cur_target = _cam_cur_target.lerp(_cam_target_goal, 0.65)
	_cam_hud_toast_timer = 1.75
	_apply_camera_rig()
	_emit_camera_state_if_needed()


func zoom_camera(step_factor: float, anchor_screen := Vector2(-1.0, -1.0), instant := false) -> void:
	if _camera == null:
		return
	_ensure_camera_rig_initialized()
	var locked := _is_painted_plate_locked()
	var min_sz := (_painted_plate_base_size / 2.25) if locked else CAM_MIN_SIZE
	var max_sz := _painted_plate_base_size if locked else CAM_MAX_SIZE
	var old_goal := _cam_size_goal
	var new_goal := clampf(old_goal * step_factor, min_sz, max_sz)
	if absf(new_goal - old_goal) < 0.001:
		return
	# Zoom smoothly toward the ground point under the mouse cursor when zooming in!
	if anchor_screen.x >= 0.0 and anchor_screen.y >= 0.0 and new_goal < old_goal:
		var vp_anchor := _stage_to_viewport_point(anchor_screen)
		var ray_o := _camera.project_ray_origin(vp_anchor)
		var ray_d := _camera.project_ray_normal(vp_anchor)
		if absf(ray_d.y) > 0.06:
			var t_hit := (_default_cam_target.y - ray_o.y) / ray_d.y
			var hit_pt := ray_o + ray_d * t_hit
			var pull := clampf((1.0 - new_goal / maxf(0.1, old_goal)) * 0.58, 0.0, 0.45)
			if locked:
				_cam_target_goal = _clamp_painted_plate_target(Vector3(lerpf(_cam_target_goal.x, hit_pt.x, pull), _default_cam_target.y, lerpf(_cam_target_goal.z, hit_pt.z, pull)), new_goal)
			else:
				_cam_target_goal.x = clampf(lerpf(_cam_target_goal.x, hit_pt.x, pull), CAM_PAN_MIN.x, CAM_PAN_MAX.x)
				_cam_target_goal.z = clampf(lerpf(_cam_target_goal.z, hit_pt.z, pull), CAM_PAN_MIN.y, CAM_PAN_MAX.y)
	_cam_size_goal = new_goal
	if locked:
		_cam_target_goal = _clamp_painted_plate_target(_cam_target_goal, _cam_size_goal)
	_cam_hud_toast_timer = 1.75
	if instant:
		_cam_cur_size = _cam_size_goal
		_cam_cur_target = _cam_target_goal
		_apply_camera_rig()
	_emit_camera_state_if_needed()


func _emit_camera_state_if_needed(force := false) -> void:
	var cur_custom := is_camera_view_modified()
	if force or cur_custom != _cam_was_custom or _cam_hud_toast_timer > 1.65:
		_cam_was_custom = cur_custom
		camera_view_changed.emit(
			rad_to_deg(_cam_cur_yaw),
			rad_to_deg(_cam_cur_pitch),
			_default_cam_size / maxf(0.5, _cam_cur_size),
			cur_custom
		)


func _apply_camera_rig() -> void:
	if _camera == null or not _cam_rig_initialized or not _entrance_camera_from.is_empty() or not _review_frame.is_empty():
		return
	var locked := _is_painted_plate_locked()
	var sx := sin(_cam_cur_yaw)
	var cz := cos(_cam_cur_yaw)
	# Auto-elevate minimum pitch smoothly when orbiting behind the North TrainingHall or West Colonnade roofs so fighters stay 100% unobstructed!
	var back_roof := clampf(maxf((-cz - 0.15) / 0.65, (-sx - 0.58) / 0.38), 0.0, 1.0)
	var min_clear_pitch := lerpf(CAM_MIN_PITCH_RAD, deg_to_rad(39.0), back_roof)
	var eff_pitch := _cam_cur_pitch if locked else clampf(maxf(min_clear_pitch, _cam_cur_pitch), CAM_MIN_PITCH_RAD, CAM_MAX_PITCH_RAD)
	var cp := cos(eff_pitch)
	var arm := Vector3(sx * cp, sin(eff_pitch), cz * cp).normalized()
	var min_cam_sz := (_painted_plate_base_size / 2.25) if locked else (CAM_MIN_SIZE * 0.85)
	var max_cam_sz := _painted_plate_base_size if locked else (CAM_MAX_SIZE * 1.05)
	var eff_size := clampf(_cam_cur_size * _cam_cinematic_zoom_mult + _cam_punch_zoom, min_cam_sz, max_cam_sz)
	var focus_pt := _cam_cur_target + _cam_cinematic_focus_offset + _cam_punch_offset
	if locked:
		focus_pt = _clamp_painted_plate_target(focus_pt, eff_size)
	var cam_pos := focus_pt + arm * _default_cam_dist
	_camera.look_at_from_position(cam_pos, focus_pt, Vector3.UP)
	_camera.size = eff_size
	_sync_painted_plate_transform()


func trigger_camera_punch(impact_dir: Vector3, strength := 0.09, zoom_delta := -0.16, duration := 0.30) -> void:
	if _camera == null:
		return
	_ensure_camera_rig_initialized()
	if _cam_punch_tween != null and _cam_punch_tween.is_valid():
		_cam_punch_tween.kill()
	var right: Vector3 = _camera.global_basis.x
	var up: Vector3 = _camera.global_basis.y
	var dir_n: Vector3 = impact_dir.normalized() if impact_dir.length_squared() > 0.001 else (right + up * 0.35).normalized()
	var sx: float = dir_n.dot(right)
	var sy: float = dir_n.dot(up)
	if absf(sx) < 0.15 and absf(sy) < 0.15:
		sx = 0.85
		sy = -0.35
	var punch_vec: Vector3 = (right * sx + up * sy).normalized() * clampf(strength, 0.0, 0.24)
	var clamped_zoom: float = clampf(zoom_delta, -0.32, 0.20)
	if strength >= 0.09 and has_method("pulse_combat_wind_blast"):
		call("pulse_combat_wind_blast", _cam_cur_target, sx, clampf(strength * 5.2, 0.35, 1.15), duration + 0.18)

	_cam_punch_tween = create_tween()
	_cam_punch_tween.tween_property(self, "_cam_punch_offset", punch_vec, 0.024).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	if clamped_zoom != 0.0:
		_cam_punch_tween.parallel().tween_property(self, "_cam_punch_zoom", clamped_zoom, 0.040).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_cam_punch_tween.tween_property(self, "_cam_punch_offset", -punch_vec * 0.56, 0.036).set_trans(Tween.TRANS_SINE)
	_cam_punch_tween.tween_property(self, "_cam_punch_offset", punch_vec * 0.32, 0.038).set_trans(Tween.TRANS_SINE)
	_cam_punch_tween.tween_property(self, "_cam_punch_offset", -punch_vec * 0.14, 0.040).set_trans(Tween.TRANS_SINE)
	_cam_punch_tween.tween_property(self, "_cam_punch_offset", Vector3.ZERO, 0.052).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if clamped_zoom != 0.0:
		_cam_punch_tween.tween_interval(maxf(0.02, duration - 0.22))
		_cam_punch_tween.tween_property(self, "_cam_punch_zoom", 0.0, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_cam_punch_tween.tween_callback(func() -> void:
		_cam_punch_offset = Vector3.ZERO
		_cam_punch_zoom = 0.0
	)


func _pulse_cinematic_camera(focus_world: Vector3, zoom_factor := 0.84, hold_sec := 0.42) -> void:
	if _camera == null:
		return
	_ensure_camera_rig_initialized()
	if _camera_zoom_tween != null and _camera_zoom_tween.is_valid():
		_camera_zoom_tween.kill()
	var focus_delta := (focus_world - _cam_target_goal) * 0.28
	focus_delta.y = 0.0

	_camera_zoom_tween = create_tween()
	_camera_zoom_tween.set_parallel(true)
	_camera_zoom_tween.tween_property(self, "_cam_cinematic_zoom_mult", clampf(zoom_factor, 0.72, 1.05), 0.16).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_camera_zoom_tween.tween_property(self, "_cam_cinematic_focus_offset", focus_delta, 0.16).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_camera_zoom_tween.tween_property(self, "_vignette_alpha", 0.34, 0.16)
	_camera_zoom_tween.chain().tween_interval(hold_sec)
	_camera_zoom_tween.chain().set_parallel(true)
	_camera_zoom_tween.tween_property(self, "_cam_cinematic_zoom_mult", 1.0, 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_camera_zoom_tween.tween_property(self, "_cam_cinematic_focus_offset", Vector3.ZERO, 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_camera_zoom_tween.tween_property(self, "_vignette_alpha", 0.0, 0.28)


func play_dramatic_cutin_fx(actor_idx: int, mode: String, accent_hex := "#ffe27a", hitstop_override := -1.0) -> void:
	var col := Color(accent_hex)
	var actor_pos := Vector3.ZERO
	if actor_idx >= 0 and actor_idx < _figures.size() and is_instance_valid(_figures[actor_idx]):
		actor_pos = (_figures[actor_idx] as Node3D).position
	elif not _figures.is_empty() and is_instance_valid(_figures[0]):
		actor_pos = (_figures[0] as Node3D).position
	var is_boss := mode == "boss_awaken"
	var punch_strength := 0.14 if is_boss else 0.10
	var trail_count := 4
	var trail_dt := 0.045
	match mode:
		"ult_lotus":
			punch_strength = 0.06
			trail_count = 3
			trail_dt = 0.052
		"ult_flame":
			punch_strength = 0.13
			trail_count = 5
			trail_dt = 0.040
		"ult_iron":
			punch_strength = 0.16
			trail_count = 4
			trail_dt = 0.050
			_slowmo_remaining = maxf(_slowmo_remaining, 0.14)
			_slowmo_scale = minf(_slowmo_scale, 0.48)
		"ult_opera":
			punch_strength = 0.11
			trail_count = 6
			trail_dt = 0.032
	_pulse_cinematic_camera(actor_pos, 0.78 if (is_boss or mode == "ult_iron") else 0.82, 0.70)
	trigger_camera_punch(Vector3.UP, punch_strength, -punch_strength * 1.25, 0.40)
	var hs := hitstop_override if hitstop_override > 0.0 else (0.085 if is_boss else 0.065)
	_apply_global_hitstop(hs)
	if _standees.has(actor_idx):
		var st := _standees[actor_idx]
		st.set_pose_explicit("finisher")
		st.pulse_rim_light(col, 0.96, 0.75)
		st.start_afterimage_trail(trail_count, trail_dt, col)
	if _vfx != null and is_inside_tree():
		var ep := actor_pos + Vector3(0.0, 0.9, 0.0)
		match mode:
			"ult_lotus":
				_vfx.spawn_qi_shockwave_ring(actor_pos, LOTUS_CYAN_INK, 1.85, 0.44)
				_vfx.spawn_qi_shockwave_ring(actor_pos, LOTUS_PINK_INK, 2.35, 0.54)
				_vfx.spawn_clash_sparks(ep, LOTUS_PINK_INK, 0.95, Vector3.UP)
			"ult_flame":
				_vfx.spawn_qi_shockwave_ring(actor_pos, CRIMSON_RED_INK, 2.15, 0.48)
				_vfx.spawn_qi_shockwave_ring(actor_pos, GINKGO_GOLD_INK, 2.60, 0.56)
				_vfx.spawn_3d_slash_arc(ep, 1.0, GINKGO_GOLD_INK, 24.0, 1.48, 0.90, 0.26)
				_vfx.spawn_sky_pillar(actor_pos, CRIMSON_RED_INK, true, 0.52)
			"ult_iron":
				_vfx.spawn_qi_shockwave_ring(actor_pos, Color("#d4a84c"), 2.55, 0.58)
				_vfx.spawn_sky_pillar(actor_pos, Color("#d4a84c"), true, 0.62)
			"ult_opera":
				_vfx.spawn_qi_shockwave_ring(actor_pos, col, 2.05, 0.46)
				_vfx.spawn_3d_slash_arc(ep, 1.0, col, -34.0, 1.38, 0.85, 0.24)
				_vfx.spawn_3d_slash_arc(ep, -1.0, Color("#52283a"), 34.0, 1.32, 0.82, 0.26)
				_vfx.spawn_clash_sparks(ep, col, 1.1, Vector3.UP)
			_:
				_vfx.spawn_qi_shockwave_ring(actor_pos, col, 2.3 if is_boss else 2.0, 0.50)
				_vfx.spawn_sky_pillar(actor_pos, col, true, 0.58)
				if mode == "tianshu_weiwo" and _battle != null:
					for i in _battle.units.size():
						var u: Dictionary = _battle.units[i]
						if int(u.get("team", 0)) == 1 and int(u.get("hp", 0)) > 0 and i < _figures.size() and is_instance_valid(_figures[i]):
							var tp := (_figures[i] as Node3D).position + Vector3(0.0, 0.9, 0.0)
							_vfx.spawn_3d_slash_arc(tp, 1.0, col, -28.0, 1.35, 0.85, 0.28)


func play_shield_shatter_burst(world_pos: Vector3, accent_col := Color("#ffd66b")) -> void:
	_apply_global_hitstop(0.095)
	if _vfx != null and is_inside_tree():
		_vfx.play_shield_shatter_burst(world_pos, accent_col)
	_emit_century_park_clash_fx(world_pos + Vector3(-1.0, 0.0, 0.0), world_pos, accent_col, Color.WHITE, "impact_crater", -28.0, true)
	if has_method("trigger_boost_spotlight"):
		call("trigger_boost_spotlight", world_pos, accent_col, 0.44, 0.92)


## Stage cinematic for Dual Grandmaster Phase 2/3 awakening (苍玄 × 余观涛).
func play_dual_master_phase_fx(boss_a_idx: int, boss_b_idx: int, is_final_stand := false) -> void:
	var pos_a := Vector3.ZERO
	var pos_b := Vector3.ZERO
	var has_a := boss_a_idx >= 0 and boss_a_idx < _figures.size() and is_instance_valid(_figures[boss_a_idx])
	var has_b := boss_b_idx >= 0 and boss_b_idx < _figures.size() and is_instance_valid(_figures[boss_b_idx])
	if has_a:
		pos_a = (_figures[boss_a_idx] as Node3D).position
	if has_b:
		pos_b = (_figures[boss_b_idx] as Node3D).position
	var mid := pos_a if (is_final_stand or not has_b) else ((pos_a + pos_b) * 0.5 if has_a else pos_b)
	_pulse_cinematic_camera(mid, 0.74, 0.92)
	trigger_camera_punch(Vector3.UP, 0.18, -0.22, 0.48)
	_apply_global_hitstop(0.115)
	_slowmo_remaining = 0.24
	_slowmo_scale = 0.32
	for b_idx: int in ([boss_a_idx] if is_final_stand or boss_a_idx == boss_b_idx else [boss_a_idx, boss_b_idx]):
		if _standees.has(b_idx):
			var st := _standees[b_idx]
			var rim_c := Color("#ffcf6b") if b_idx == boss_a_idx else Color("#ff5c42")
			st.set_pose_explicit("finisher")
			st.pulse_rim_light(rim_c, 1.0, 0.85)
			st.start_afterimage_trail(5, 0.045, rim_c)
	if _vfx != null and is_inside_tree():
		if has_a:
			_vfx.spawn_sky_pillar(pos_a, Color("#ff6854"), true, 0.62)
			_vfx.spawn_qi_shockwave_ring(pos_a, Color("#ffcf6b"), 2.4, 0.56)
			_vfx.spawn_3d_slash_arc(pos_a + Vector3(0.0, 0.88, 0.0), -1.0, Color("#ffcf6b"), 22.0, 1.45, 0.82, 0.28)
		if has_b and boss_b_idx != boss_a_idx and not is_final_stand:
			_vfx.spawn_sky_pillar(pos_b, Color("#ff9854"), true, 0.62)
			_vfx.spawn_qi_shockwave_ring(pos_b, Color("#ff6854"), 2.2, 0.52)
			_vfx.spawn_3d_slash_arc(pos_b + Vector3(0.0, 0.88, 0.0), -1.0, Color("#ff6854"), -22.0, 1.38, 0.78, 0.28)


## Stage cinematic for Hero + Companion Duo Combo Strike (双侠合击特写运镜).
func play_combo_cinematic_fx(hero_idx: int, ally_idx: int, target_pos: Vector3, accent_col := Color("#ffe27a"), awakened := false, combo_style := "") -> void:
	var h_pos := (_figures[hero_idx] as Node3D).position if (hero_idx >= 0 and hero_idx < _figures.size() and is_instance_valid(_figures[hero_idx])) else target_pos
	var a_pos := (_figures[ally_idx] as Node3D).position if (ally_idx >= 0 and ally_idx < _figures.size() and is_instance_valid(_figures[ally_idx])) else h_pos
	var mid := (h_pos + a_pos + target_pos) / 3.0
	_pulse_cinematic_camera(mid, 0.74 if awakened else 0.79, 0.65)
	trigger_camera_punch((target_pos - mid).normalized() if target_pos.distance_to(mid) > 0.05 else Vector3.RIGHT, 0.16 if awakened else 0.12, -0.20 if awakened else -0.14, 0.42)
	_apply_global_hitstop(0.115 if awakened else 0.088)
	_slowmo_remaining = 0.20 if awakened else 0.14
	_slowmo_scale = 0.34 if awakened else 0.42
	for u_idx: int in [hero_idx, ally_idx]:
		if _standees.has(u_idx):
			var st := _standees[u_idx]
			st.set_pose_explicit("finisher")
			st.pulse_rim_light(accent_col, 0.98, 0.78)
			st.start_afterimage_trail(5 if awakened else 4, 0.042, accent_col)
	if _vfx != null and is_inside_tree():
		var ep := target_pos + Vector3(0.0, 0.88, 0.0)
		_vfx.spawn_3d_slash_arc(ep, 1.0, accent_col, 24.0, 1.48 if awakened else 1.25, 0.85, 0.26)
		_vfx.spawn_3d_slash_arc(ep, -1.0, Color("#7ef2d4") if awakened else accent_col.lightened(0.25), -24.0, 1.42 if awakened else 1.20, 0.85, 0.28)
		_vfx.spawn_qi_shockwave_ring(target_pos, accent_col, 2.5 if awakened else 2.0, 0.52)
		if awakened:
			_vfx.spawn_sky_pillar(target_pos, accent_col, true, 0.54)
		match combo_style:
			"lotus_duet":
				# 天心伞剑 · 听雨合璧: celadon + lotus-pink crossing arcs, twin ripples, petal sparks.
				_vfx.spawn_3d_slash_arc(ep + Vector3(0.0, 0.18, 0.0), 1.0, LOTUS_CYAN_INK, 36.0, 1.36, 0.82, 0.30)
				_vfx.spawn_3d_slash_arc(ep + Vector3(0.0, 0.06, 0.0), -1.0, LOTUS_PINK_INK, -36.0, 1.30, 0.80, 0.32)
				_vfx.spawn_qi_shockwave_ring(target_pos, LOTUS_CYAN_INK, 1.6, 0.40)
				_vfx.spawn_qi_shockwave_ring(target_pos, LOTUS_PINK_INK, 2.9, 0.62)
				_vfx.spawn_clash_sparks(ep, LOTUS_PINK_INK, 1.15, Vector3.UP)
			"phoenix_duet":
				# 赤卫枪刀 · 烈火破阵: crimson + ginkgo-gold cross slash, flame ring, rising pillar.
				_vfx.spawn_3d_slash_arc(ep, 1.0, CRIMSON_RED_INK, 45.0, 1.46, 0.92, 0.26)
				_vfx.spawn_3d_slash_arc(ep, -1.0, GINKGO_GOLD_INK, -45.0, 1.46, 0.92, 0.26)
				_vfx.spawn_qi_shockwave_ring(target_pos, GINKGO_GOLD_INK, 2.7, 0.50)
				_vfx.spawn_clash_sparks(ep, GINKGO_GOLD_INK, 1.25, (target_pos - mid).normalized() if target_pos.distance_to(mid) > 0.05 else Vector3.RIGHT)
				_vfx.spawn_sky_pillar(target_pos, CRIMSON_RED_INK, true, 0.46)
	if combo_style in ["lotus_duet", "phoenix_duet"] and _wuxia_audio != null:
		_wuxia_audio.play_cue("heroine_combo_duet", 0.5)
	var c_dec := "lotus_frost" if combo_style == "lotus_duet" else ("scorch_ember" if combo_style == "phoenix_duet" else "sword_slash")
	_emit_century_park_clash_fx(mid, target_pos, accent_col, Color("#7ef2d4") if awakened else accent_col.lightened(0.25), c_dec, 30.0, true)
	if has_method("trigger_boost_spotlight"):
		call("trigger_boost_spotlight", target_pos, accent_col, 0.54, 1.0)


## Asymmetric hit-stop + localized slow-mo + shatter burst on charge break / shield shatter (破招顿帧).
func play_break_slowmo_fx(attacker_idx: int, target_idx: int, world_pos: Vector3, kind := "break") -> void:
	var col := Color("#ff6854") if kind == "both" else (Color("#ffe27a") if kind == "shatter" else Color("#7ef2d4"))
	_apply_asymmetric_hitstop(attacker_idx, [target_idx], 0.125, true)
	_slowmo_remaining = 0.26
	_slowmo_scale = 0.28
	_pulse_cinematic_camera(world_pos, 0.76, 0.48)
	trigger_camera_punch(Vector3.RIGHT, 0.15, -0.18, 0.38)
	if _vfx != null and is_inside_tree():
		_vfx.play_shield_shatter_burst(world_pos, col)
		_vfx.spawn_qi_shockwave_ring(world_pos, col, 2.25, 0.46)
		_vfx.spawn_3d_slash_arc(world_pos + Vector3(0.0, 0.85, 0.0), 1.0, col, 16.0, 1.32, 0.78, 0.22)


## Porcelain-mask shatter burst when「合击破相」cracks Boss Mo Xiaosheng's disguise.
func play_mask_shatter_fx(target_idx: int) -> void:
	var world_pos := Vector3.ZERO
	if _battle != null and target_idx >= 0 and target_idx < _battle.units.size():
		world_pos = _world_position(_battle.units[target_idx].cell)
	elif target_idx >= 0 and target_idx < _actors.size() and is_instance_valid(_actors[target_idx]):
		world_pos = _actors[target_idx].position
	if _wuxia_audio != null:
		_wuxia_audio.play_cue("opera_mask_gong", 1.2)
	_apply_asymmetric_hitstop(0, [target_idx], 0.115, true)
	_pulse_cinematic_camera(world_pos, 0.78, 0.44)
	trigger_camera_punch(Vector3.RIGHT, 0.14, -0.18, 0.36)
	if _standees.has(target_idx) and is_instance_valid(_standees[target_idx]):
		_standees[target_idx].pulse_rim_light(Color("#f4ead8"), 1.05, 0.55)
		_standees[target_idx].play_hit(Vector3.RIGHT, 12, create_tween())
	if _vfx != null and is_inside_tree():
		_vfx.play_shield_shatter_burst(world_pos, Color("#f2ece1"))
		_vfx.spawn_clash_sparks(world_pos + Vector3(0.0, 1.06, 0.0), Color("#f6e7d4"), 1.25, Vector3.UP, true)
		_vfx.spawn_3d_slash_arc(world_pos + Vector3(0.0, 0.92, 0.0), 1.0, Color("#c83d32"), 28.0, 1.30, 0.86, 0.24)
		_vfx.spawn_qi_shockwave_ring(world_pos, Color("#f2e4cb"), 2.1, 0.44)
	_emit_century_park_clash_fx(world_pos, world_pos, Color("#f2e4cb"), Color("#c83d32"), "impact_crater", 28.0, true)


func _play_weapon_swing_sfx(actor_idx: int) -> void:
	if _wuxia_audio == null:
		return
	var sig_cue := _signature_weapon_cue(_signature_weapon_style(actor_idx))
	if not sig_cue.is_empty():
		_wuxia_audio.play_cue(sig_cue, -0.5)
		return
	if actor_idx == 2:
		_wuxia_audio.play_cue("staff_whoosh", 0.5)
	elif actor_idx == 3:
		_wuxia_audio.play_cue("blade_slash", 0.0)
	else:
		_wuxia_audio.play_cue("sword_ring", -0.5)


## Character-signature weapon family (lotus / crimson_flame / mask_opera / heavy_iron), "" for generic units.
func _signature_weapon_style(actor_idx: int) -> String:
	if _battle == null or actor_idx < 0 or actor_idx >= _battle.units.size():
		return ""
	var uid := str(_battle.units[actor_idx].get("id", ""))
	if uid in ["chuxi", "fellow_chuxi"]:
		return "lotus"
	if uid in ["hongying", "fellow_hongying"]:
		return "crimson_flame"
	if uid in ["boss_moxiaosheng", "ally_moxiaosheng"]:
		return "mask_opera"
	if uid in ["boss_xiaozhige", "ally_xiaozhige"]:
		return "heavy_iron"
	return ""


static func _signature_weapon_cue(style: String) -> String:
	match style:
		"lotus":
			return "lotus_flute_slash"
		"crimson_flame":
			return "crimson_flame_burst"
		"mask_opera":
			return "opera_mask_gong"
		"heavy_iron":
			return "heavy_iron_bell"
	return ""


func _sync_unit_facings_on_grid() -> void:
	if _tactical_grid == null or _battle == null:
		return
	var fmap := {}
	for i in _battle.units.size():
		var u: Dictionary = _battle.units[i]
		if int(u.hp) <= 0 or bool(u.get("cargo", false)):
			continue
		if i < _actors.size() and not _actors[i].visible:
			continue
		var c := _current_unit_cell(i)
		if _standees.has(i):
			var tf := _standees[i].get_tactical_facing()
			fmap[c] = Vector2(tf.x, tf.z)
		else:
			fmap[c] = u.get("facing_vec", Vector2(1.0 if int(u.team) == 0 else -1.0, 0.0))
	_tactical_grid.set_unit_facings(fmap)


func _poll_keyboard_camera(delta: float) -> void:
	if not is_visible_in_tree() or _camera == null or not _review_frame.is_empty():
		return
	if Input.is_key_pressed(KEY_CTRL) or Input.is_key_pressed(KEY_META) or Input.is_key_pressed(KEY_ALT):
		return
	var shift_held := Input.is_key_pressed(KEY_SHIFT)

	# 1. Planar Pan: WASD, IJKL, and Arrow keys (when Shift is not held on Arrow keys)
	var pan_in := Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_I) or (not shift_held and Input.is_key_pressed(KEY_UP)):
		pan_in.y += 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_K) or (not shift_held and Input.is_key_pressed(KEY_DOWN)):
		pan_in.y -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_L) or (not shift_held and Input.is_key_pressed(KEY_RIGHT)):
		pan_in.x += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_J) or (not shift_held and Input.is_key_pressed(KEY_LEFT)):
		pan_in.x -= 1.0
	if pan_in.length_squared() > 0.01:
		pan_in = pan_in.normalized()
		var speed_scale := (_cam_cur_size / 5.80) * (7.2 if shift_held else 4.6) * delta
		var cam_r := Vector3(_camera.global_basis.x.x, 0.0, _camera.global_basis.x.z)
		cam_r = cam_r.normalized() if cam_r.length_squared() > 0.0001 else Vector3.RIGHT
		var cam_fwd := Vector3(-_camera.global_basis.z.x, 0.0, -_camera.global_basis.z.z)
		cam_fwd = cam_fwd.normalized() if cam_fwd.length_squared() > 0.0001 else Vector3.FORWARD
		var world_step: Vector3 = cam_r * (pan_in.x * speed_scale) + cam_fwd * (pan_in.y * speed_scale)
		pan_camera_world(Vector2(world_step.x, world_step.z))

	# 2. 360-Degree Yaw Orbit: [ / ], U / O, or Shift + Left/Right
	var yaw_in := 0.0
	if Input.is_key_pressed(KEY_BRACKETLEFT) or Input.is_key_pressed(KEY_U) or (shift_held and Input.is_key_pressed(KEY_LEFT)):
		yaw_in -= 1.0
	if Input.is_key_pressed(KEY_BRACKETRIGHT) or Input.is_key_pressed(KEY_O) or (shift_held and Input.is_key_pressed(KEY_RIGHT)):
		yaw_in += 1.0

	# 3. Pitch Elevation Tilt: PageUp / PageDown, ; / ', or Shift + Up/Down
	var pitch_in := 0.0
	if Input.is_key_pressed(KEY_PAGEUP) or Input.is_key_pressed(KEY_SEMICOLON) or (shift_held and Input.is_key_pressed(KEY_UP)):
		pitch_in += 1.0
	if Input.is_key_pressed(KEY_PAGEDOWN) or Input.is_key_pressed(KEY_APOSTROPHE) or (shift_held and Input.is_key_pressed(KEY_DOWN)):
		pitch_in -= 1.0
	if (absf(yaw_in) > 0.01 or absf(pitch_in) > 0.01) and not _painted_plate_mode:
		orbit_camera(yaw_in * 1.55 * delta, pitch_in * 0.95 * delta)

	# 4. Smooth Zoom: = / + and - / _ (including Numpad +/-)
	var zoom_in_dir := 0.0
	if Input.is_key_pressed(KEY_EQUAL) or Input.is_key_pressed(KEY_KP_ADD):
		zoom_in_dir -= 1.0
	if Input.is_key_pressed(KEY_MINUS) or Input.is_key_pressed(KEY_KP_SUBTRACT):
		zoom_in_dir += 1.0
	if absf(zoom_in_dir) > 0.01:
		zoom_camera(pow(1.85, zoom_in_dir * delta))


func _step_camera_rig_smoothing(delta: float) -> void:
	if _camera == null:
		return
	_ensure_camera_rig_initialized()
	if _cam_hud_toast_timer > 0.0:
		_cam_hud_toast_timer = maxf(0.0, _cam_hud_toast_timer - delta)
	var blend := clampf(1.0 - exp(-15.0 * minf(delta, 0.05)), 0.0, 1.0)
	_cam_cur_target = _cam_cur_target.lerp(_cam_target_goal, blend)
	_cam_cur_yaw = lerpf(_cam_cur_yaw, _cam_yaw_goal, blend)
	_cam_cur_pitch = lerpf(_cam_cur_pitch, _cam_pitch_goal, blend)
	_cam_cur_size = lerpf(_cam_cur_size, _cam_size_goal, blend)
	_apply_camera_rig()


func _process(delta: float) -> void:
	super._process(delta)
	_poll_keyboard_camera(delta)
	_step_camera_rig_smoothing(delta)
	if _post_mat != null:
		_post_mat.set_shader_parameter("skill_vignette", _vignette_alpha)
		_post_mat.set_shader_parameter("cas_sharp", _effective_post_cas_sharp())
	if _realism != null:
		var wt := _realism.get_wind_time()
		var wg := _realism.get_wind_gust()
		for s_idx: int in _standees:
			_standees[s_idx].set_wind_state(wt, wg)
	if _hitstop_remaining > 0.0:
		_hitstop_remaining -= delta
		if _hitstop_remaining <= 0.0:
			_hitstop_remaining = 0.0
			if _showcase_tween != null and _showcase_tween.is_valid():
				_showcase_tween.set_speed_scale(_slowmo_scale if _slowmo_remaining > 0.0 else _playback_rate)
	elif _slowmo_remaining > 0.0:
		_slowmo_remaining -= delta
		if _showcase_tween != null and _showcase_tween.is_valid():
			_showcase_tween.set_speed_scale(_slowmo_scale)
		if _slowmo_remaining <= 0.0:
			_slowmo_remaining = 0.0
			_slowmo_scale = 1.0
			if _showcase_tween != null and _showcase_tween.is_valid():
				_showcase_tween.set_speed_scale(_playback_rate)
	# Advance under-foot HP bar delayed white damage-drain trail & bar impact shake!
	if _battle != null:
		for uid in _battle.units.size():
			var u_d: Dictionary = _battle.units[uid]
			var max_u := maxf(1.0, float(u_d.max_hp))
			var eff_hp := float(display_health(uid))
			if not _live_battle and _showcase_active and _showcase_hp_loss.has(uid):
				eff_hp = maxf(max_u * 0.16, eff_hp - float(_showcase_hp_loss[uid]))
			var target_r := clampf(eff_hp / max_u, 0.0, 1.0)
			var prev_trail := float(_hp_trail_ratio.get(uid, target_r))
			if target_r > prev_trail + 0.002:
				_hp_trail_ratio[uid] = target_r
				_hp_trail_hold[uid] = 0.0
			elif prev_trail > target_r + 0.002:
				if not _hp_trail_hold.has(uid):
					_hp_trail_hold[uid] = 0.22
				var h_rem := float(_hp_trail_hold.get(uid, 0.0))
				if h_rem > 0.0:
					_hp_trail_hold[uid] = maxf(0.0, h_rem - delta)
				else:
					_hp_trail_ratio[uid] = move_toward(prev_trail, target_r, delta * 1.28)
			if float(_hp_bar_shake.get(uid, 0.0)) > 0.0:
				_hp_bar_shake[uid] = maxf(0.0, float(_hp_bar_shake[uid]) - delta)
	if _grid != null and _grid.visible and use_hd2d_standees:
		_grid.visible = false
	if not _showcase_pops.is_empty():
		var alive: Array[Dictionary] = []
		for pop: Dictionary in _showcase_pops:
			pop["elapsed"] = float(pop["elapsed"]) + delta
			if float(pop["elapsed"]) < 0.92:
				alive.append(pop)
		_showcase_pops = alive
	if _strike_layer != null and use_hd2d_standees:
		_strike_layer.queue_redraw()
	if _battle != null and (use_hd2d_standees or not _showcase_pops.is_empty()):
		_update_tags()
	if is_foreground_occluder_active():
		_sync_foreground_occluder_actors()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not (event is InputEventKey):
		return
	var ke := event as InputEventKey
	if ke.ctrl_pressed or ke.alt_pressed or ke.meta_pressed:
		return
	if ke.pressed and not ke.echo and ke.keycode in [KEY_HOME, KEY_BACKSPACE, KEY_BACKSLASH]:
		reset_camera_view()
		get_viewport().set_input_as_handled()
		return
	# Prevent Arrow / PageUp / PageDown keys from hijacking GUI button focus while controlling the 3D camera!
	if ke.keycode in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_PAGEUP, KEY_PAGEDOWN]:
		get_viewport().set_input_as_handled()


func _gui_input(event: InputEvent) -> void:
	# 0. Touch screen 1-finger pan / tap & 2-finger pinch-zoom + orbit gestures
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			_touch_points[st.index] = st.position
			if _touch_points.size() == 1:
				_touch_dragging = false
				_touch_press_pos = st.position
			elif _touch_points.size() >= 2:
				var pts := _touch_points.values()
				var p0 := pts[0] as Vector2
				var p1 := pts[1] as Vector2
				_touch_prev_pinch = p0.distance_to(p1)
				_touch_prev_mid = (p0 + p1) * 0.5
				_touch_dragging = true
		else:
			var was_single := _touch_points.size() <= 1 and not _touch_dragging
			_touch_points.erase(st.index)
			if _touch_points.size() < 2:
				_touch_prev_pinch = 0.0
			if was_single:
				var clicked_t := _cell_at(st.position)
				if clicked_t.x >= 0:
					tile_pressed.emit(clicked_t)
			if _touch_points.is_empty():
				_touch_dragging = false
		accept_event()
		return
	if event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		_touch_points[sd.index] = sd.position
		if _touch_points.size() == 1:
			if not _touch_dragging and _touch_press_pos.distance_to(sd.position) >= 8.0:
				_touch_dragging = true
			if _touch_dragging:
				pan_camera_screen(sd.relative * 1.15)
		elif _touch_points.size() >= 2:
			var pts2 := _touch_points.values()
			var q0 := pts2[0] as Vector2
			var q1 := pts2[1] as Vector2
			var cur_pinch := q0.distance_to(q1)
			var cur_mid := (q0 + q1) * 0.5
			if _touch_prev_pinch > 12.0 and cur_pinch > 12.0:
				zoom_camera(clampf(_touch_prev_pinch / cur_pinch, 0.85, 1.18), cur_mid)
			if _touch_prev_mid != Vector2.ZERO:
				var dmid := cur_mid - _touch_prev_mid
				if _painted_plate_mode:
					pan_camera_screen(dmid)
				else:
					orbit_camera(-dmid.x * 0.006, dmid.y * 0.004)
			_touch_prev_pinch = cur_pinch
			_touch_prev_mid = cur_mid
			_touch_dragging = true
		accept_event()
		return

	# 1. Mac Trackpad Pinch-to-Zoom & Two-Finger Orbit/Scroll Gestures
	if event is InputEventMagnifyGesture:
		var mg := event as InputEventMagnifyGesture
		zoom_camera(clampf(1.0 / maxf(0.25, mg.factor), 0.85, 1.18), mg.position)
		accept_event()
		return
	if event is InputEventPanGesture:
		var pg := event as InputEventPanGesture
		if _painted_plate_mode:
			if pg.alt_pressed or pg.ctrl_pressed:
				pan_camera_screen(-pg.delta * 18.0)
			else:
				if absf(pg.delta.y) > 0.005:
					zoom_camera(clampf(1.0 + pg.delta.y * 0.045, 0.86, 1.16), pg.position)
				if absf(pg.delta.x) > 0.01:
					pan_camera_screen(Vector2(-pg.delta.x * 16.0, 0.0))
		else:
			if pg.alt_pressed or pg.ctrl_pressed:
				orbit_camera(-pg.delta.x * 0.035, pg.delta.y * 0.025)
			else:
				if absf(pg.delta.y) > 0.005:
					zoom_camera(clampf(1.0 + pg.delta.y * 0.045, 0.86, 1.16), pg.position)
				if absf(pg.delta.x) > 0.01:
					orbit_camera(-pg.delta.x * 0.024, 0.0)
		accept_event()
		return

	# 2. Mouse Motion: Hover Hex + Active Camera Orbit/Tilt or 1:1 Ground-Locked Pan
	if event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _cam_mouse_button_down == MOUSE_BUTTON_MIDDLE or _cam_mouse_button_down == MOUSE_BUTTON_RIGHT or (_cam_mouse_button_down == MOUSE_BUTTON_LEFT and mm.alt_pressed):
			if not _cam_orbit_dragging and not _cam_pan_dragging and (mm.position - _cam_mouse_press_pos).length() >= 5.0:
				if _painted_plate_mode or mm.shift_pressed:
					_cam_pan_dragging = true
				else:
					_cam_orbit_dragging = true
			if _cam_pan_dragging:
				pan_camera_screen(mm.relative)
				accept_event()
				return
			if _cam_orbit_dragging:
				orbit_camera(-mm.relative.x * 0.0068, mm.relative.y * 0.0052)
				accept_event()
				return
		elif _cam_mouse_button_down == MOUSE_BUTTON_LEFT:
			if not _cam_pan_dragging and (mm.position - _cam_mouse_press_pos).length() >= 6.0:
				_cam_pan_dragging = true
			if _cam_pan_dragging:
				pan_camera_screen(mm.relative)
				accept_event()
				return

		if _tactical_grid != null:
			var hc := _cell_at(mm.position)
			if hc != _hovered_board_cell:
				_hovered_board_cell = hc
				_tactical_grid.set_hover_cell(hc)
				if _strike_layer != null:
					_strike_layer.queue_redraw()

	# 3. Mouse Wheel Zoom + Camera Drag / Tactical Hex Click Disambiguation
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed:
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
				zoom_camera(0.89, mb.position)
				accept_event()
				return
			if mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				zoom_camera(1.12, mb.position)
				accept_event()
				return
			if mb.button_index == MOUSE_BUTTON_WHEEL_LEFT or mb.button_index == MOUSE_BUTTON_WHEEL_RIGHT:
				if _painted_plate_mode:
					pan_camera_screen(Vector2(36.0 if mb.button_index == MOUSE_BUTTON_WHEEL_LEFT else -36.0, 0.0))
				else:
					orbit_camera(-0.08 if mb.button_index == MOUSE_BUTTON_WHEEL_LEFT else 0.08, 0.0)
				accept_event()
				return
			if mb.button_index == MOUSE_BUTTON_MIDDLE:
				if mb.double_click:
					reset_camera_view()
					_cam_mouse_button_down = 0
					accept_event()
					return
				_cam_mouse_button_down = MOUSE_BUTTON_MIDDLE
				_cam_mouse_press_pos = mb.position
				_cam_orbit_dragging = (not _painted_plate_mode) and (not mb.shift_pressed)
				_cam_pan_dragging = _painted_plate_mode or mb.shift_pressed
				accept_event()
				return
			if mb.button_index == MOUSE_BUTTON_RIGHT:
				_cam_mouse_button_down = MOUSE_BUTTON_RIGHT
				_cam_mouse_press_pos = mb.position
				_cam_orbit_dragging = false
				_cam_pan_dragging = false
				accept_event()
				return
			if mb.button_index == MOUSE_BUTTON_LEFT:
				if mb.alt_pressed:
					_cam_mouse_button_down = MOUSE_BUTTON_LEFT
					_cam_mouse_press_pos = mb.position
					_cam_orbit_dragging = not _painted_plate_mode
					_cam_pan_dragging = _painted_plate_mode
					accept_event()
					return
				var cell_l := _cell_at(mb.position)
				var is_deploy_unit_grab := (
					_deploying and not _showcase_active and not _live_battle
					and not mb.shift_pressed and not Input.is_key_pressed(KEY_SPACE)
					and _deployment_source_at(mb.position, cell_l) >= 0
				)
				if not is_deploy_unit_grab:
					_cam_mouse_button_down = MOUSE_BUTTON_LEFT
					_cam_mouse_press_pos = mb.position
					_cam_pan_dragging = false
					_cam_orbit_dragging = false
					accept_event()
					return
		else:
			if mb.button_index == _cam_mouse_button_down:
				var was_orbit := _cam_orbit_dragging
				var was_pan := _cam_pan_dragging
				var btn_released := _cam_mouse_button_down
				_cam_mouse_button_down = 0
				_cam_orbit_dragging = false
				_cam_pan_dragging = false
				if was_orbit or was_pan:
					accept_event()
					return
				# Short click (< 6px drag) -> Tactical Fighter 180-Turn or Hex Walk!
				var clicked := _cell_at(mb.position)
				if not _live_battle and _tactical_grid != null and _tactical_grid.is_walkable(clicked):
					if btn_released == MOUSE_BUTTON_RIGHT:
						if _try_turn_fighter_at_hex(clicked):
							accept_event()
							return
					elif btn_released == MOUSE_BUTTON_LEFT:
						var clicked_selected := (_selected >= 0 and _selected < _battle.units.size() and _current_unit_cell(_selected) == clicked and not bool(_battle.units[_selected].get("cargo", false)))
						if _showcase_active or not _battle.can_deploy(clicked) or clicked_selected:
							if _try_showcase_step_to_hex(clicked):
								accept_event()
								return
				if btn_released == MOUSE_BUTTON_LEFT and clicked.x >= 0:
					tile_pressed.emit(clicked)
				accept_event()
				return
	super._gui_input(event)


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT and _tactical_grid != null:
		_hovered_board_cell = NO_CELL
		_tactical_grid.set_hover_cell(NO_CELL)
	elif what == NOTIFICATION_RESIZED:
		_sync_painted_plate_transform()


func _current_unit_cell(idx: int) -> Vector2i:
	if _showcase_active and _showcase_cells.has(idx):
		return _showcase_cells[idx]
	return _battle.units[idx].cell


func _collect_unit_cells(exclude_indices: Array[int] = []) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for i in _battle.units.size():
		if i in exclude_indices:
			continue
		var u: Dictionary = _battle.units[i]
		if int(u.hp) <= 0:
			continue
		if _showcase_active and bool(u.get("cargo", false)):
			continue
		out.append(_current_unit_cell(i))
	return out


func _ally_and_enemy_cells() -> Array[Array]:
	var allies: Array[Vector2i] = []
	var enemies: Array[Vector2i] = []
	for i in _battle.units.size():
		var u: Dictionary = _battle.units[i]
		if int(u.hp) <= 0 or (_showcase_active and bool(u.get("cargo", false))):
			continue
		if i < _actors.size() and not _actors[i].visible:
			continue
		var c := _current_unit_cell(i)
		if int(u.team) == 0:
			allies.append(c)
		elif not bool(u.get("cargo", false)):
			enemies.append(c)
	return [allies, enemies]


func _sync_resting_hex_grid(active_idx := 0) -> void:
	if _tactical_grid == null or _battle == null:
		return
	var teams := _ally_and_enemy_cells()
	var allies: Array[Vector2i] = teams[0]
	var enemies: Array[Vector2i] = teams[1]
	var act: Array[Vector2i] = []
	if active_idx >= 0 and active_idx < _battle.units.size() and int(_battle.units[active_idx].hp) > 0:
		act.append(_current_unit_cell(active_idx))
	_tactical_grid.set_tactical_state(act, [], [], [], allies, enemies)
	_sync_unit_facings_on_grid()


## Hovering any move pill in the bottom bar previews its exact 《侠客风云传》 hex AoE footprint!
func preview_showcase_move_hexes(move_id: String) -> void:
	if _tactical_grid == null or _live_battle or not SHOWCASE_META.has(move_id):
		return
	# Do not overwrite active mid-animation choreography hexes while auto-showcase is running
	if _auto_showcase:
		return
	var meta: Dictionary = SHOWCASE_META[move_id]
	var actor_idx := int(meta.get("actor", 0))
	var co_idx := int(meta.get("co_actor", -1))
	var effect := str(meta.get("effect", "strike"))
	var aoe := bool(meta.get("aoe", false))
	var is_enemy := actor_idx >= 2
	var primary_target := (0 if actor_idx == 2 else 1) if is_enemy else (2 if actor_idx == 0 else 3)
	var t_cells: Array[Vector2i] = []
	if aoe:
		t_cells.append(_current_unit_cell(0 if is_enemy else 2))
		t_cells.append(_current_unit_cell(1 if is_enemy else 3))
	else:
		t_cells.append(_current_unit_cell(primary_target))

	var occ := _collect_unit_cells([actor_idx])
	var fp := _tactical_grid.compute_move_tactical_footprint(_current_unit_cell(actor_idx), t_cells, effect, move_id, occ)
	var act_cells: Array[Vector2i] = []
	for c: Vector2i in fp["active"]:
		act_cells.append(c)
	if co_idx >= 0:
		act_cells.append(_current_unit_cell(co_idx))
	var gold_cells: Array[Vector2i] = []
	for gc: Vector2i in fp["gold"]:
		gold_cells.append(gc)
	var aoe_cells: Array[Vector2i] = []
	for ac: Vector2i in fp["aoe"]:
		aoe_cells.append(ac)
	var hit_cells: Array[Vector2i] = []
	for hc: Vector2i in fp["hits"]:
		hit_cells.append(hc)
	var teams := _ally_and_enemy_cells()
	_tactical_grid.set_tactical_state(act_cells, gold_cells, aoe_cells, hit_cells, teams[0], teams[1])
	_active_range_label = "%s · %s" % [str(meta.get("title", "")).split(" · ")[-1], str(meta.get("range_tag", ""))]
	if _strike_layer != null:
		_strike_layer.queue_redraw()


func _try_turn_fighter_at_hex(cell: Vector2i) -> bool:
	for i in _battle.units.size():
		if _current_unit_cell(i) == cell and not bool(_battle.units[i].get("cargo", false)) and int(_battle.units[i].hp) > 0:
			if _auto_showcase:
				_auto_showcase = false
				auto_showcase_changed.emit(false)
			_selected = i
			if _standees.has(i):
				_standees[i].play_turn_around_demo()
				if _wuxia_audio != null:
					_wuxia_audio.play_cue("step_stone", -1.5, 0.08)
					_play_weapon_swing_sfx(i)
				if _realism != null:
					_realism.trigger_qi_gust(_actors[i].position, 1.5, 0.45, _standees[i].get_tactical_facing())
				_add_pop(_actors[i].position + Vector3(0.0, 1.32, 0.0), "旋身换向", Color("#a8f5e0"))
			_sync_resting_hex_grid(i)
			return true
	return false


## Interactive click-to-walk on any open hex tile (or click-selected-fighter to turn 180°) in Showcase Mode!
func _try_showcase_step_to_hex(dest_cell: Vector2i) -> bool:
	var occ := _collect_unit_cells()
	if dest_cell in occ:
		# First click selects character's Emerald-Green Hex; clicking the ALREADY-selected character spins them 180° volumetrically!
		for i in _battle.units.size():
			if _current_unit_cell(i) == dest_cell and not bool(_battle.units[i].get("cargo", false)):
				if _selected == i:
					return _try_turn_fighter_at_hex(dest_cell)
				_selected = i
				_sync_resting_hex_grid(i)
				return true
		return false

	if _auto_showcase:
		_auto_showcase = false
		auto_showcase_changed.emit(false)
	if _showcase_tween != null and _showcase_tween.is_valid():
		_showcase_tween.kill()
	_showcase_active = true
	if _showcase_cells.is_empty():
		for i in _battle.units.size():
			_showcase_cells[i] = _battle.units[i].cell
			if bool(_battle.units[i].get("cargo", false)):
				_actors[i].visible = false

	var walker := _selected if (_selected >= 0 and _selected < 4) else 0
	var from_cell := _current_unit_cell(walker)
	if from_cell == dest_cell:
		return true
	_showcase_cells[walker] = dest_cell
	var dest_wp := _world_position(dest_cell)
	var delta_w := dest_wp - _actors[walker].position
	var teams := _ally_and_enemy_cells()
	_tactical_grid.set_tactical_state([from_cell], [dest_cell], [], [], teams[0], teams[1])

	_showcase_tween = create_tween()
	_showcase_tween.set_speed_scale(_playback_rate)
	if _wuxia_audio != null:
		_wuxia_audio.play_cue("step_stone")
	if _standees.has(walker):
		_standees[walker].set_facing_world(delta_w)
		_standees[walker].play_step(0.22, create_tween(), 0.0)
	_showcase_tween.tween_property(_actors[walker], "position", dest_wp, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_showcase_tween.tween_callback(func() -> void:
		var hz := _tactical_grid.hazard_at(dest_cell) if _tactical_grid != null else ""
		if hz == "frost":
			_add_pop(dest_wp + Vector3(0, 1.25, 0), "踏冰·迟缓", FROST_INK)
		elif hz == "thunder":
			_add_pop(dest_wp + Vector3(0, 1.25, 0), "焦雷·感电", THUNDER_INK)
		_sync_resting_hex_grid(walker)
	)
	return true


func _add_fighter(index: int) -> void:
	super._add_fighter(index)
	var figure := _figures[index]
	var mesh_children: Array = []
	for child in figure.get_children():
		mesh_children.append(child)
	_mesh_3d_roots[index] = mesh_children
	_tag_heights_3d[index] = float(figure.get_meta("tag_height", 1.65 if index == 0 else 1.46))

	var spec := _standee_spec_for(index)
	if not spec.is_empty():
		var standee := Hd2dStandee.new()
		standee.name = "Hd2dStandee_%d" % index
		standee.scale = Vector3.ONE * COMBAT_STANDEE_HEIGHT_SCALE
		figure.add_child(standee)
		standee.setup(spec, _camera, float(index) * 1.45, _vfx)
		_standees[index] = standee
		var fig_scale := maxf(0.1, figure.scale.y)
		_tag_heights_2d[index] = (float(spec.get("height", 1.58)) * COMBAT_STANDEE_HEIGHT_SCALE + 0.12) / fig_scale

	_sync_fighter_visual_mode(index)


func refresh_companion_standee() -> void:
	if _battle == null or _figures.size() <= 1:
		return
	var figure := _figures[1]
	if _standees.has(1):
		var old_st := _standees[1]
		if is_instance_valid(old_st):
			old_st.queue_free()
		_standees.erase(1)
	var spec := _standee_spec_for(1)
	if not spec.is_empty():
		var standee := Hd2dStandee.new()
		standee.name = "Hd2dStandee_1"
		standee.scale = Vector3.ONE * COMBAT_STANDEE_HEIGHT_SCALE
		figure.add_child(standee)
		standee.setup(spec, _camera, 1.45, _vfx)
		_standees[1] = standee
		var fig_scale := maxf(0.1, figure.scale.y)
		_tag_heights_2d[1] = (float(spec.get("height", 1.58)) * COMBAT_STANDEE_HEIGHT_SCALE + 0.12) / fig_scale
		if _realism != null:
			var info := _realism.set_weather_preset(_realism.current_weather_preset())
			_apply_weather_info(info)
	_sync_fighter_visual_mode(1)
	_update_tags()


static func _make_4pose_beast_row(tex: Texture2D, norm_tex: Texture2D, row_idx: int, body_px := 196.0) -> Dictionary:
	const POSE_TO_COL := {
		"windup": 0,
		"strike_a": 1,
		"strike_b": 2,
		"finisher": 2,
		"turn_back": 0,
		"guard_brace": 0,
		"hit_recoil": 3,
	}
	var out: Dictionary = {}
	var oy := row_idx * 256
	for pk: String in POSE_TO_COL.keys():
		var col_i := int(POSE_TO_COL[pk])
		out[pk] = {
			"tex": tex,
			"normal_tex": norm_tex,
			"region": Rect2(col_i * 256, oy, 256, 256),
			"body_px": body_px,
		}
	return out


static func _make_7pose_row(tex: Texture2D, norm_tex: Texture2D, row_idx: int, body_px := 430.0) -> Dictionary:
	return _make_7pose_row_sized(tex, norm_tex, row_idx, 512, 544, 526, body_px)


static func _make_7pose_row_sized(tex: Texture2D, norm_tex: Texture2D, row_idx: int, cell_w := 384, row_h := 408, reg_h := 396, body_px := 285.0) -> Dictionary:
	const KEYS := ["windup", "strike_a", "strike_b", "finisher", "turn_back", "guard_brace", "hit_recoil"]
	var out: Dictionary = {}
	var oy := row_idx * row_h
	for col_i in KEYS.size():
		out[KEYS[col_i]] = {
			"tex": tex,
			"normal_tex": norm_tex,
			"region": Rect2(col_i * cell_w, oy, cell_w, reg_h),
			"body_px": body_px,
		}
	return out


func _heroine_pose_row_idx(uid: String, weapon_variant := "") -> int:
	var wv := weapon_variant
	if wv.is_empty() and _battle != null and _battle.has_meta("chapter1_build"):
		var bp: Variant = _battle.get_meta("chapter1_build")
		if bp is Dictionary:
			if uid in ["chuxi", "fellow_chuxi"]:
				wv = str((bp as Dictionary).get("chuxi_weapon", "fan"))
			elif uid in ["hongying", "fellow_hongying"]:
				wv = str((bp as Dictionary).get("hongying_weapon", "spear"))
	if uid in ["chuxi", "fellow_chuxi"]:
		return 1 if wv == "umbrella" else 0
	if uid in ["hongying", "fellow_hongying"]:
		return 3 if wv == "blades" else 2
	return 0


func refresh_companion_weapon_stance(unit_idx: int, weapon_variant: String) -> void:
	if _battle == null or unit_idx < 0 or unit_idx >= _battle.units.size():
		return
	var u: Dictionary = _battle.units[unit_idx]
	u["weapon_variant"] = weapon_variant
	var uid := str(u.get("id", ""))
	if uid not in ["chuxi", "fellow_chuxi", "hongying", "fellow_hongying"]:
		return
	if not _standees.has(unit_idx) or not is_instance_valid(_standees[unit_idx]):
		return
	var row_i := _heroine_pose_row_idx(uid, weapon_variant)
	var bp_map := [294.8, 265.2, 284.1, 290.6]
	var poses := _make_7pose_row_sized(TEX_POSES_HEROINES, TEX_POSES_HEROINES_NORM, row_i, 384, 408, 396, float(bp_map[row_i]))
	var idle_reg := Rect2(0, row_i * 408 + 78, 384, 314)
	_standees[unit_idx].update_attack_poses(poses, TEX_POSES_HEROINES, TEX_POSES_HEROINES_NORM, idle_reg)


func _standee_spec_for(index: int) -> Dictionary:
	var unit: Dictionary = _battle.units[index]
	var id := str(unit.get("id", ""))
	if index == 0 or id == "jiang":
		return {
			"idle_tex": TEX_JIANG_IDLE_UNIFIED,
			"idle_normal_tex": TEX_JIANG_IDLE_UNIFIED_NORM,
			"weapon_style": "sword",
			"animated_jiang_cycle": false,
			"ink_contrast": 1.06,
			"attack_poses": _make_7pose_row(TEX_POSES_JIANG, TEX_POSES_JIANG_NORM, 0, 409.0),
			"locomotion_tex": TEX_JIANG_LOCOMOTION,
			"locomotion_normal_tex": TEX_JIANG_LOCOMOTION_NORM,
			"dorsal_idle_tex": TEX_JIANG_DORSAL_IDLE,
			"dorsal_idle_normal_tex": TEX_JIANG_DORSAL_IDLE_NORM,
			"dorsal_locomotion_tex": TEX_JIANG_DORSAL_LOCOMOTION,
			"dorsal_locomotion_normal_tex": TEX_JIANG_DORSAL_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"natural_facing": 1.0,
			"initial_facing": 1.0,
			"height": 1.66,
		}
	if id == "xiaotang":
		return {
			"idle_tex": TEX_POSES_ALLIES,
			"idle_normal_tex": TEX_POSES_ALLIES_NORM,
			"idle_region": Rect2(102, 88, 307, 425),
			"weapon_style": "frost",
			"ink_contrast": 1.06,
			"attack_poses": _make_7pose_row(TEX_POSES_ALLIES, TEX_POSES_ALLIES_NORM, 0),
			"locomotion_tex": TEX_XIAOTANG_LOCOMOTION,
			"locomotion_normal_tex": TEX_XIAOTANG_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"natural_facing": 1.0,
			"initial_facing": 1.0,
			"height": 1.56,
		}
	if id == "yunzhou":
		return {
			"idle_tex": TEX_POSES_ALLIES,
			"idle_normal_tex": TEX_POSES_ALLIES_NORM,
			"idle_region": Rect2(144, 632, 215, 426),
			"weapon_style": "sword",
			"ink_contrast": 1.06,
			"attack_poses": _make_7pose_row(TEX_POSES_ALLIES, TEX_POSES_ALLIES_NORM, 1),
			"locomotion_tex": TEX_YUNZHOU_LOCOMOTION,
			"locomotion_normal_tex": TEX_YUNZHOU_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"natural_facing": 1.0,
			"initial_facing": 1.0,
			"height": 1.62,
		}
	if id in ["chuxi", "fellow_chuxi"]:
		var c_row := _heroine_pose_row_idx(id, str(unit.get("weapon_variant", "")))
		var c_bpx := 265.2 if c_row == 1 else 294.8
		return {
			"idle_tex": TEX_POSES_HEROINES,
			"idle_normal_tex": TEX_POSES_HEROINES_NORM,
			"idle_region": Rect2(0, c_row * 408 + 78, 384, 314),
			"weapon_style": "lotus",
			"ink_contrast": 1.05,
			"tint": Color.WHITE,
			"attack_poses": _make_7pose_row_sized(TEX_POSES_HEROINES, TEX_POSES_HEROINES_NORM, c_row, 384, 408, 396, c_bpx),
			"locomotion_tex": TEX_CHUXI_LOCOMOTION,
			"locomotion_normal_tex": TEX_CHUXI_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"natural_facing": 1.0,
			"initial_facing": -1.0 if id == "fellow_chuxi" else 1.0,
			"height": 1.58,
		}
	if id in ["hongying", "fellow_hongying"]:
		var h_row := _heroine_pose_row_idx(id, str(unit.get("weapon_variant", "")))
		var h_bpx := 290.6 if h_row == 3 else 284.1
		return {
			"idle_tex": TEX_POSES_HEROINES,
			"idle_normal_tex": TEX_POSES_HEROINES_NORM,
			"idle_region": Rect2(0, h_row * 408 + 78, 384, 314),
			"weapon_style": "crimson_flame",
			"ink_contrast": 1.08,
			"tint": Color.WHITE,
			"attack_poses": _make_7pose_row_sized(TEX_POSES_HEROINES, TEX_POSES_HEROINES_NORM, h_row, 384, 408, 396, h_bpx),
			"locomotion_tex": TEX_HONGYING_LOCOMOTION,
			"locomotion_normal_tex": TEX_HONGYING_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"natural_facing": 1.0,
			"initial_facing": -1.0 if id == "fellow_hongying" else 1.0,
			"height": 1.62,
		}
	if index == 1 or id == "tinglan":
		return {
			"idle_tex": TEX_COMBAT_POSES,
			"idle_normal_tex": TEX_COMBAT_POSES_NORM,
			"idle_region": Rect2(103, 106, 471, 816),
			"weapon_style": "frost",
			"ink_contrast": 1.03,
			"locomotion_tex": TEX_TINGLAN_LOCOMOTION,
			"locomotion_normal_tex": TEX_TINGLAN_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"attack_poses": {
				"windup": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(0, 0, 900, 926), "body_px": 816.0},
				"strike_a": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(900, 0, 900, 926), "body_px": 816.0},
				"strike_b": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(1800, 0, 900, 926), "body_px": 816.0},
				"finisher": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(2700, 0, 900, 926), "body_px": 816.0},
				"turn_back": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(3600, 0, 900, 926), "body_px": 816.0},
				"guard_brace": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(4500, 0, 900, 926), "body_px": 816.0},
				"hit_recoil": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(5400, 0, 900, 926), "body_px": 816.0},
			},
			"natural_facing": 1.0,
			"initial_facing": 1.0,
			"height": 1.60,
		}
	if id == "fellow_tinglan":
		return {
			"idle_tex": TEX_COMBAT_POSES,
			"idle_normal_tex": TEX_COMBAT_POSES_NORM,
			"idle_region": Rect2(103, 106, 471, 816),
			"weapon_style": "frost",
			"ink_contrast": 1.06,
			"tint": Color.WHITE,
			"locomotion_tex": TEX_TINGLAN_LOCOMOTION,
			"locomotion_normal_tex": TEX_TINGLAN_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"attack_poses": {
				"windup": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(0, 0, 900, 926), "body_px": 816.0},
				"strike_a": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(900, 0, 900, 926), "body_px": 816.0},
				"strike_b": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(1800, 0, 900, 926), "body_px": 816.0},
				"finisher": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(2700, 0, 900, 926), "body_px": 816.0},
				"turn_back": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(3600, 0, 900, 926), "body_px": 816.0},
				"guard_brace": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(4500, 0, 900, 926), "body_px": 816.0},
				"hit_recoil": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(5400, 0, 900, 926), "body_px": 816.0},
			},
			"natural_facing": 1.0,
			"initial_facing": -1.0,
			"height": 1.62,
		}
	if id == "fellow_xiaotang":
		return {
			"idle_tex": TEX_POSES_ALLIES,
			"idle_normal_tex": TEX_POSES_ALLIES_NORM,
			"idle_region": Rect2(102, 88, 307, 425),
			"weapon_style": "frost",
			"ink_contrast": 1.06,
			"tint": Color.WHITE,
			"attack_poses": _make_7pose_row(TEX_POSES_ALLIES, TEX_POSES_ALLIES_NORM, 0),
			"locomotion_tex": TEX_XIAOTANG_LOCOMOTION,
			"locomotion_normal_tex": TEX_XIAOTANG_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"natural_facing": 1.0,
			"initial_facing": -1.0,
			"height": 1.56,
		}
	if id == "fellow_yunzhou":
		return {
			"idle_tex": TEX_POSES_ALLIES,
			"idle_normal_tex": TEX_POSES_ALLIES_NORM,
			"idle_region": Rect2(144, 632, 215, 426),
			"weapon_style": "sword",
			"ink_contrast": 1.06,
			"tint": Color.WHITE,
			"attack_poses": _make_7pose_row(TEX_POSES_ALLIES, TEX_POSES_ALLIES_NORM, 1),
			"locomotion_tex": TEX_YUNZHOU_LOCOMOTION,
			"locomotion_normal_tex": TEX_YUNZHOU_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"natural_facing": 1.0,
			"initial_facing": -1.0,
			"height": 1.62,
		}
	if id in ["jinjiang_archer", "ch2_chengdu_archer"]:
		return {
			"idle_tex": TEX_ARCHER,
			"idle_normal_tex": TEX_ARCHER_NORM,
			"idle_region": Rect2(18, 20, 697, 964),
			"weapon_style": "staff",
			"ink_contrast": 1.08,
			"tint": Color.WHITE,
			"attack_poses": _make_7pose_row(TEX_POSES_BOSSES, TEX_POSES_BOSSES_NORM, 2, 386.0),
			"locomotion_tex": TEX_XIAOTANG_LOCOMOTION,
			"locomotion_normal_tex": TEX_XIAOTANG_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"natural_facing": -1.0,
			"initial_facing": -1.0,
			"height": 1.62,
		}
	if id in ["xihu_flute_scholar", "hangzhou_musician", "court_corrupt_envoy"]:
		return {
			"idle_tex": TEX_XIE_QINGQIU,
			"idle_normal_tex": TEX_XIE_QINGQIU_NORM,
			"idle_region": Rect2(25, 25, 692, 950),
			"weapon_style": "sword",
			"ink_contrast": 1.08,
			"tint": Color.WHITE,
			"attack_poses": _make_7pose_row(TEX_POSES_RIVALS, TEX_POSES_RIVALS_NORM, 1, 382.0),
			"locomotion_tex": TEX_YUNZHOU_LOCOMOTION,
			"locomotion_normal_tex": TEX_YUNZHOU_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"natural_facing": -1.0,
			"initial_facing": -1.0,
			"height": 1.64,
		}
	if id in ["boss_moxiaosheng", "ally_moxiaosheng"]:
		return {
			"idle_tex": TEX_POSES_VILLAINS,
			"idle_normal_tex": TEX_POSES_VILLAINS_NORM,
			"idle_region": Rect2(0, 0, 384, 396),
			"weapon_style": "mask_opera",
			"ink_contrast": 1.12,
			"tint": Color.WHITE,
			"attack_poses": _make_7pose_row_sized(TEX_POSES_VILLAINS, TEX_POSES_VILLAINS_NORM, 0, 384, 408, 396, 376.2),
			"locomotion_tex": TEX_MOXIAOSHENG_LOCOMOTION,
			"locomotion_normal_tex": TEX_MOXIAOSHENG_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"natural_facing": 1.0,
			"initial_facing": 1.0 if id == "ally_moxiaosheng" else -1.0,
			"height": 1.72,
		}
	if id in ["boss_xiaozhige", "ally_xiaozhige"]:
		return {
			"idle_tex": TEX_POSES_VILLAINS,
			"idle_normal_tex": TEX_POSES_VILLAINS_NORM,
			"idle_region": Rect2(0, 408, 384, 396),
			"weapon_style": "heavy_iron",
			"ink_contrast": 1.14,
			"tint": Color.WHITE,
			"attack_poses": _make_7pose_row_sized(TEX_POSES_VILLAINS, TEX_POSES_VILLAINS_NORM, 1, 384, 408, 396, 358.8),
			"locomotion_tex": TEX_XIAOZHIGE_LOCOMOTION,
			"locomotion_normal_tex": TEX_XIAOZHIGE_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"natural_facing": 1.0,
			"initial_facing": 1.0 if id == "ally_xiaozhige" else -1.0,
			"height": 1.80,
		}
	if id in ["ch2_altar_guard", "north_heavy_vanguard"]:
		return {
			"idle_tex": TEX_BOSS_CANGYUAN,
			"idle_normal_tex": TEX_BOSS_CANGYUAN_NORM,
			"idle_region": Rect2(27, 27, 707, 946),
			"weapon_style": "sword",
			"ink_contrast": 1.10,
			"tint": Color.WHITE,
			"attack_poses": _make_7pose_row(TEX_POSES_BOSSES, TEX_POSES_BOSSES_NORM, 1, 380.0),
			"locomotion_tex": TEX_XIAOZHIGE_LOCOMOTION,
			"locomotion_normal_tex": TEX_XIAOZHIGE_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"natural_facing": -1.0,
			"initial_facing": -1.0,
			"height": 1.72,
		}
	if id in ["jiangnan_duelist", "fellow_herb_guard", "fellow_bamboo_scholar"]:
		return {
			"idle_tex": TEX_XIHU_SWORD,
			"idle_normal_tex": TEX_XIHU_SWORD_NORM,
			"idle_region": Rect2(26, 26, 696, 956),
			"weapon_style": "sword",
			"ink_contrast": 1.08,
			"tint": Color.WHITE,
			"attack_poses": _make_7pose_row(TEX_POSES_RIVALS, TEX_POSES_RIVALS_NORM, 2, 383.0),
			"locomotion_tex": TEX_YUNZHOU_LOCOMOTION,
			"locomotion_normal_tex": TEX_YUNZHOU_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"natural_facing": -1.0,
			"initial_facing": -1.0,
			"height": 1.64,
		}
	if id in ["cliff_swordsman", "shushan_rival", "tourney_disciple_sword", "bamboo_duelist"]:
		return {
			"idle_tex": TEX_XIHU_SWORD,
			"idle_normal_tex": TEX_XIHU_SWORD_NORM,
			"idle_region": Rect2(26, 26, 696, 956),
			"weapon_style": "sword",
			"ink_contrast": 1.08,
			"tint": Color.WHITE,
			"attack_poses": _make_7pose_row(TEX_POSES_RIVALS, TEX_POSES_RIVALS_NORM, 2, 383.0),
			"locomotion_tex": TEX_YUNZHOU_LOCOMOTION,
			"locomotion_normal_tex": TEX_YUNZHOU_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"natural_facing": -1.0,
			"initial_facing": -1.0,
			"height": 1.64,
		}
	if id in ["wentian_guardian", "tourney_master_guest"]:
		return {
			"idle_tex": TEX_POSES_ALLIES,
			"idle_normal_tex": TEX_POSES_ALLIES_NORM,
			"idle_region": Rect2(125, 1177, 241, 424),
			"weapon_style": "sword",
			"ink_contrast": 1.10,
			"tint": Color.WHITE,
			"attack_poses": _make_7pose_row(TEX_POSES_ALLIES, TEX_POSES_ALLIES_NORM, 2, 424.0),
			"locomotion_tex": TEX_YE_ZHIXIAN_LOCOMOTION,
			"locomotion_normal_tex": TEX_YE_ZHIXIAN_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"natural_facing": 1.0,
			"initial_facing": -1.0,
			"height": 1.70,
		}
	if id in ["situ_qingmo", "ally_situ_qingmo"]:
		return {
			"idle_tex": TEX_POSES_ALLIES,
			"idle_normal_tex": TEX_POSES_ALLIES_NORM,
			"idle_region": Rect2(125, 1177, 241, 424),
			"weapon_style": "sword",
			"ink_contrast": 1.12,
			"tint": Color(0.92, 0.96, 1.0, 1.0),
			"attack_poses": _make_7pose_row(TEX_POSES_ALLIES, TEX_POSES_ALLIES_NORM, 2, 424.0),
			"locomotion_tex": TEX_YE_ZHIXIAN_LOCOMOTION,
			"locomotion_normal_tex": TEX_YE_ZHIXIAN_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"natural_facing": 1.0,
			"initial_facing": 1.0 if id.begins_with("ally_") else -1.0,
			"height": 1.72,
		}
	if id in ["li_cangya", "ally_li_cangya"]:
		return {
			"idle_tex": TEX_LU_CHENZHOU,
			"idle_normal_tex": TEX_LU_CHENZHOU_NORM,
			"idle_region": Rect2(25, 25, 777, 950),
			"weapon_style": "blade",
			"ink_contrast": 1.14,
			"tint": Color(0.94, 0.93, 0.96, 1.0),
			"attack_poses": _make_7pose_row(TEX_POSES_RIVALS, TEX_POSES_RIVALS_NORM, 0, 380.0),
			"locomotion_tex": TEX_XIAOZHIGE_LOCOMOTION,
			"locomotion_normal_tex": TEX_XIAOZHIGE_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"natural_facing": -1.0,
			"initial_facing": 1.0 if id.begins_with("ally_") else -1.0,
			"height": 1.78,
		}
	if id in ["canglan_ke", "ally_canglan_ke"]:
		return {
			"idle_tex": TEX_XIHU_SWORD,
			"idle_normal_tex": TEX_XIHU_SWORD_NORM,
			"idle_region": Rect2(26, 26, 696, 956),
			"weapon_style": "sword",
			"ink_contrast": 1.10,
			"tint": Color(0.90, 0.98, 1.0, 1.0),
			"attack_poses": _make_7pose_row(TEX_POSES_RIVALS, TEX_POSES_RIVALS_NORM, 1, 382.0),
			"locomotion_tex": TEX_YUNZHOU_LOCOMOTION,
			"locomotion_normal_tex": TEX_YUNZHOU_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"natural_facing": -1.0,
			"initial_facing": 1.0 if id.begins_with("ally_") else -1.0,
			"height": 1.74,
		}
	if id == "chisong_zi":
		return {
			"idle_tex": TEX_COMBAT_POSES,
			"idle_normal_tex": TEX_COMBAT_POSES_NORM,
			"idle_region": Rect2(107, 2086, 609, 738),
			"weapon_style": "blade",
			"ink_contrast": 1.12,
			"tint": Color(1.0, 0.93, 0.88, 1.0),
			"locomotion_tex": TEX_MOXIAOSHENG_LOCOMOTION,
			"locomotion_normal_tex": TEX_MOXIAOSHENG_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"attack_poses": {
				"windup": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(0, 1920, 900, 926), "body_px": 738.0},
				"strike_a": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(900, 1920, 900, 926), "body_px": 738.0},
				"strike_b": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(1800, 1920, 900, 926), "body_px": 738.0},
				"finisher": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(2700, 1920, 900, 926), "body_px": 738.0},
				"turn_back": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(3600, 1920, 900, 926), "body_px": 738.0},
				"guard_brace": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(4500, 1920, 900, 926), "body_px": 738.0},
				"hit_recoil": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(5400, 1920, 900, 926), "body_px": 738.0},
			},
			"natural_facing": -1.0,
			"initial_facing": -1.0,
			"height": 1.82,
		}
	if id in ["hua_qianluo", "ally_hua_qianluo"]:
		return {
			"idle_tex": TEX_XIE_QINGQIU,
			"idle_normal_tex": TEX_XIE_QINGQIU_NORM,
			"idle_region": Rect2(25, 25, 692, 950),
			"weapon_style": "blade",
			"ink_contrast": 1.12,
			"tint": Color(1.0, 0.91, 0.93, 1.0),
			"attack_poses": _make_7pose_row(TEX_POSES_RIVALS, TEX_POSES_RIVALS_NORM, 1, 382.0),
			"locomotion_tex": TEX_TINGLAN_LOCOMOTION,
			"locomotion_normal_tex": TEX_TINGLAN_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"natural_facing": -1.0,
			"initial_facing": 1.0 if id.begins_with("ally_") else -1.0,
			"height": 1.68,
		}
	if id == "pei_qingci":
		return {
			"idle_tex": TEX_XIHU_SWORD,
			"idle_normal_tex": TEX_XIHU_SWORD_NORM,
			"idle_region": Rect2(26, 26, 696, 956),
			"weapon_style": "sword",
			"ink_contrast": 1.08,
			"tint": Color(0.93, 1.0, 0.95, 1.0),
			"attack_poses": _make_7pose_row(TEX_POSES_RIVALS, TEX_POSES_RIVALS_NORM, 2, 383.0),
			"locomotion_tex": TEX_YUNZHOU_LOCOMOTION,
			"locomotion_normal_tex": TEX_YUNZHOU_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"natural_facing": -1.0,
			"initial_facing": -1.0,
			"height": 1.73,
		}
	if id == "liu_qianshang":
		return {
			"idle_tex": TEX_LU_CHENZHOU,
			"idle_normal_tex": TEX_LU_CHENZHOU_NORM,
			"idle_region": Rect2(25, 25, 777, 950),
			"weapon_style": "sword",
			"ink_contrast": 1.10,
			"tint": Color(0.93, 0.99, 0.96, 1.0),
			"attack_poses": _make_7pose_row(TEX_POSES_RIVALS, TEX_POSES_RIVALS_NORM, 0, 380.0),
			"locomotion_tex": TEX_XIAOZHIGE_LOCOMOTION,
			"locomotion_normal_tex": TEX_XIAOZHIGE_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"natural_facing": -1.0,
			"initial_facing": -1.0,
			"height": 1.76,
		}
	if id in ["shen_qiushui", "ally_shen_qiushui"]:
		return {
			"idle_tex": TEX_XIE_QINGQIU,
			"idle_normal_tex": TEX_XIE_QINGQIU_NORM,
			"idle_region": Rect2(25, 25, 692, 950),
			"weapon_style": "sword",
			"ink_contrast": 1.10,
			"tint": Color(1.0, 0.94, 0.91, 1.0),
			"attack_poses": _make_7pose_row(TEX_POSES_RIVALS, TEX_POSES_RIVALS_NORM, 1, 382.0),
			"locomotion_tex": TEX_TINGLAN_LOCOMOTION,
			"locomotion_normal_tex": TEX_TINGLAN_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"natural_facing": -1.0,
			"initial_facing": 1.0 if id.begins_with("ally_") else -1.0,
			"height": 1.70,
		}
	if id == "ch2_xie_qingqiu":
		return {
			"idle_tex": TEX_XIE_QINGQIU,
			"idle_normal_tex": TEX_XIE_QINGQIU_NORM,
			"idle_region": Rect2(25, 25, 692, 950),
			"weapon_style": "sword",
			"ink_contrast": 1.10,
			"tint": Color.WHITE,
			"attack_poses": _make_7pose_row(TEX_POSES_RIVALS, TEX_POSES_RIVALS_NORM, 1, 382.0),
			"locomotion_tex": TEX_TINGLAN_LOCOMOTION,
			"locomotion_normal_tex": TEX_TINGLAN_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"natural_facing": -1.0,
			"initial_facing": -1.0,
			"height": 1.72,
		}
	if id in ["ch2_lu_chenzhou", "rival_lu_chenzhou", "north_iron_general"]:
		return {
			"idle_tex": TEX_LU_CHENZHOU,
			"idle_normal_tex": TEX_LU_CHENZHOU_NORM,
			"idle_region": Rect2(25, 25, 777, 950),
			"weapon_style": "blade",
			"ink_contrast": 1.12,
			"tint": Color.WHITE,
			"attack_poses": _make_7pose_row(TEX_POSES_RIVALS, TEX_POSES_RIVALS_NORM, 0, 380.0),
			"locomotion_tex": TEX_XIAOZHIGE_LOCOMOTION,
			"locomotion_normal_tex": TEX_XIAOZHIGE_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"natural_facing": -1.0,
			"initial_facing": -1.0,
			"height": 1.76,
		}
	if id in ["ch2_guantao_master", "fellow_guantao", "tourney_elder_guantao"]:
		return {
			"idle_tex": TEX_POSES_ALLIES,
			"idle_normal_tex": TEX_POSES_ALLIES_NORM,
			"idle_region": Rect2(125, 1177, 241, 424),
			"weapon_style": "sword",
			"ink_contrast": 1.10,
			"tint": Color.WHITE,
			"attack_poses": _make_7pose_row(TEX_POSES_ALLIES, TEX_POSES_ALLIES_NORM, 2, 424.0),
			"locomotion_tex": TEX_YE_ZHIXIAN_LOCOMOTION,
			"locomotion_normal_tex": TEX_YE_ZHIXIAN_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"natural_facing": 1.0,
			"initial_facing": -1.0,
			"height": 1.72,
		}
	if id in ["staff_disciple", "fellow_tinglan_guard", "fellow_guantao_disciple", "market_brawler", "bamboo_staff", "tourney_disciple_staff", "tourney_guard_staff"]:
		return {
			"idle_tex": TEX_COMBAT_POSES,
			"idle_normal_tex": TEX_COMBAT_POSES_NORM,
			"idle_region": Rect2(145, 1121, 665, 744),
			"weapon_style": "staff",
			"ink_contrast": 1.06,
			"tint": Color.WHITE,
			"locomotion_tex": TEX_YUNZHOU_LOCOMOTION,
			"locomotion_normal_tex": TEX_YUNZHOU_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"attack_poses": {
				"windup": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(0, 960, 900, 926), "body_px": 744.0},
				"strike_a": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(900, 960, 900, 926), "body_px": 744.0},
				"strike_b": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(1800, 960, 900, 926), "body_px": 744.0},
				"finisher": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(2700, 960, 900, 926), "body_px": 744.0},
				"turn_back": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(3600, 960, 900, 926), "body_px": 744.0},
				"guard_brace": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(4500, 960, 900, 926), "body_px": 744.0},
				"hit_recoil": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(5400, 960, 900, 926), "body_px": 744.0},
			},
			"natural_facing": -1.0,
			"initial_facing": -1.0,
			"height": 1.64,
		}
	if id == "fire_artificer":
		return {
			"idle_tex": TEX_COMBAT_POSES,
			"idle_normal_tex": TEX_COMBAT_POSES_NORM,
			"idle_region": Rect2(107, 2086, 609, 738),
			"weapon_style": "blade",
			"ink_contrast": 1.10,
			"tint": Color.WHITE,
			"locomotion_tex": TEX_MOXIAOSHENG_LOCOMOTION,
			"locomotion_normal_tex": TEX_MOXIAOSHENG_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"attack_poses": {
				"windup": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(0, 1920, 900, 926), "body_px": 738.0},
				"strike_a": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(900, 1920, 900, 926), "body_px": 738.0},
				"strike_b": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(1800, 1920, 900, 926), "body_px": 738.0},
				"finisher": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(2700, 1920, 900, 926), "body_px": 738.0},
				"turn_back": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(3600, 1920, 900, 926), "body_px": 738.0},
				"guard_brace": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(4500, 1920, 900, 926), "body_px": 738.0},
				"hit_recoil": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(5400, 1920, 900, 926), "body_px": 738.0},
			},
			"natural_facing": -1.0,
			"initial_facing": -1.0,
			"height": 1.86,
		}
	if id in ["blade_disciple", "cliff_apprentice", "tourney_qingcheng_blade", "market_cutthroat", "rival_acolyte"]:
		return {
			"idle_tex": TEX_COMBAT_POSES,
			"idle_normal_tex": TEX_COMBAT_POSES_NORM,
			"idle_region": Rect2(107, 2086, 609, 738),
			"weapon_style": "blade",
			"ink_contrast": 1.06,
			"tint": Color.WHITE,
			"locomotion_tex": TEX_XIAOZHIGE_LOCOMOTION,
			"locomotion_normal_tex": TEX_XIAOZHIGE_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"attack_poses": {
				"windup": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(0, 1920, 900, 926), "body_px": 738.0},
				"strike_a": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(900, 1920, 900, 926), "body_px": 738.0},
				"strike_b": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(1800, 1920, 900, 926), "body_px": 738.0},
				"finisher": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(2700, 1920, 900, 926), "body_px": 738.0},
				"turn_back": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(3600, 1920, 900, 926), "body_px": 738.0},
				"guard_brace": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(4500, 1920, 900, 926), "body_px": 738.0},
				"hit_recoil": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(5400, 1920, 900, 926), "body_px": 738.0},
			},
			"natural_facing": -1.0,
			"initial_facing": -1.0,
			"height": 1.78,
		}
	if id in ["mentor_ye", "ye_zhixian"]:
		return {
			"idle_tex": TEX_PARK_UNIFIED_6,
			"idle_normal_tex": TEX_PARK_UNIFIED_6_NORM,
			"idle_region": Rect2(72, 24, 111, 282),
			"weapon_style": "sword",
			"ink_contrast": 1.08,
			"tint": Color.WHITE,
			"attack_poses": _make_7pose_row(TEX_POSES_ALLIES, TEX_POSES_ALLIES_NORM, 2),
			"locomotion_tex": TEX_YE_ZHIXIAN_LOCOMOTION,
			"locomotion_normal_tex": TEX_YE_ZHIXIAN_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"natural_facing": 1.0,
			"initial_facing": -1.0,
			"height": 1.74,
		}
	if id == "boss_xuanxiao":
		return {
			"idle_tex": TEX_BOSS_XUANXIAO,
			"idle_normal_tex": TEX_BOSS_XUANXIAO_NORM,
			"idle_region": Rect2(19, 26, 709, 960),
			"weapon_style": "frost",
			"ink_contrast": 1.14,
			"tint": Color.WHITE,
			"attack_poses": _make_7pose_row(TEX_POSES_BOSSES, TEX_POSES_BOSSES_NORM, 0, 385.0),
			"locomotion_tex": TEX_XIAOZHIGE_LOCOMOTION,
			"locomotion_normal_tex": TEX_XIAOZHIGE_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"natural_facing": -1.0,
			"initial_facing": -1.0,
			"height": 1.80,
		}
	if id == "ch2_cangyuan_boss":
		return {
			"idle_tex": TEX_BOSS_CANGYUAN,
			"idle_normal_tex": TEX_BOSS_CANGYUAN_NORM,
			"idle_region": Rect2(27, 27, 707, 946),
			"weapon_style": "sword",
			"ink_contrast": 1.14,
			"tint": Color.WHITE,
			"attack_poses": _make_7pose_row(TEX_POSES_BOSSES, TEX_POSES_BOSSES_NORM, 1, 380.0),
			"locomotion_tex": TEX_XIAOZHIGE_LOCOMOTION,
			"locomotion_normal_tex": TEX_XIAOZHIGE_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"natural_facing": -1.0,
			"initial_facing": -1.0,
			"height": 1.82,
		}
	if id in ["park_rabbit", "park_rabbit_b"]:
		return {
			"idle_tex": TEX_POSES_PARK_BEASTS,
			"idle_normal_tex": TEX_POSES_PARK_BEASTS_NORM,
			"idle_region": Rect2(0, 0, 256, 256),
			"weapon_style": "frost",
			"ink_contrast": 1.06,
			"tint": Color.WHITE,
			"attack_poses": _make_4pose_beast_row(TEX_POSES_PARK_BEASTS, TEX_POSES_PARK_BEASTS_NORM, 0, 196.0),
			"natural_facing": -1.0,
			"initial_facing": -1.0,
			"height": 1.18,
		}
	if id == "park_snake":
		return {
			"idle_tex": TEX_POSES_PARK_BEASTS,
			"idle_normal_tex": TEX_POSES_PARK_BEASTS_NORM,
			"idle_region": Rect2(0, 256, 256, 256),
			"weapon_style": "lotus",
			"ink_contrast": 1.06,
			"tint": Color.WHITE,
			"attack_poses": _make_4pose_beast_row(TEX_POSES_PARK_BEASTS, TEX_POSES_PARK_BEASTS_NORM, 1, 196.0),
			"natural_facing": -1.0,
			"initial_facing": -1.0,
			"height": 1.24,
		}
	if id == "mirror_jiang":
		return {
			"idle_tex": TEX_JIANG_IDLE_UNIFIED,
			"idle_normal_tex": TEX_JIANG_IDLE_UNIFIED_NORM,
			"weapon_style": "sword",
			"ink_contrast": 1.10,
			"tint": Color(0.84, 0.94, 1.0, 1.0),
			"attack_poses": _make_7pose_row(TEX_POSES_JIANG, TEX_POSES_JIANG_NORM, 0, 409.0),
			"locomotion_tex": TEX_JIANG_LOCOMOTION,
			"locomotion_normal_tex": TEX_JIANG_LOCOMOTION_NORM,
			"dorsal_idle_tex": TEX_JIANG_DORSAL_IDLE,
			"dorsal_idle_normal_tex": TEX_JIANG_DORSAL_IDLE_NORM,
			"dorsal_locomotion_tex": TEX_JIANG_DORSAL_LOCOMOTION,
			"dorsal_locomotion_normal_tex": TEX_JIANG_DORSAL_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"natural_facing": 1.0,
			"initial_facing": -1.0,
			"height": 1.66,
		}
	var uname := str(unit.get("name", ""))
	var is_cargo_obj := bool(unit.get("cargo", false)) or bool(unit.get("is_barricade", false))
	if not is_cargo_obj and id not in ["wooden_gate", "pine_gate", "basket", "bridge_rail", "cargo_crate"] and "栅" not in uname and "栏" not in uname and "箱" not in uname and "台" not in uname and "木人" not in uname:
		return {
			"idle_tex": TEX_XIHU_SWORD,
			"idle_normal_tex": TEX_XIHU_SWORD_NORM,
			"idle_region": Rect2(26, 26, 696, 956),
			"weapon_style": "sword",
			"ink_contrast": 1.08,
			"tint": Color.WHITE,
			"attack_poses": _make_7pose_row(TEX_POSES_RIVALS, TEX_POSES_RIVALS_NORM, 2, 383.0),
			"locomotion_tex": TEX_YUNZHOU_LOCOMOTION,
			"locomotion_normal_tex": TEX_YUNZHOU_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"natural_facing": -1.0,
			"initial_facing": 1.0 if int(unit.get("team", 1)) == 0 else -1.0,
			"height": 1.64,
		}
	return {}


func set_hd2d_mode(enabled: bool) -> void:
	use_hd2d_standees = enabled
	if _tactical_grid != null:
		_tactical_grid.visible = enabled
	if _grid != null:
		_grid.visible = not enabled
	for index in _figures.size():
		_sync_fighter_visual_mode(index)
	_update_tags()
	if _strike_layer != null:
		_strike_layer.queue_redraw()


func _sync_fighter_visual_mode(index: int) -> void:
	if not _standees.has(index):
		return
	var show_2d := use_hd2d_standees
	_standees[index].visible = show_2d
	if show_2d:
		_standees[index].reset_pose()
	for node in _mesh_3d_roots.get(index, []):
		if is_instance_valid(node) and node is Node3D:
			(node as Node3D).visible = not show_2d
	_figures[index].set_meta("tag_height", _tag_heights_2d[index] if show_2d else _tag_heights_3d[index])


func _update_tags() -> void:
	super._update_tags()
	# In HD-2D Tactical Hex Mode, hide tags for hidden actors (like wooden barricade in Showcase)
	# and replace bulky overhead ProgressBars with clean 《侠客风云传》 grounded under-foot HP bars!
	var vis_indices: Array[int] = []
	for i in _tags.size():
		if i < _actors.size() and not _actors[i].visible:
			_tags[i].visible = false
			_health_bars[i].visible = false
		elif use_hd2d_standees:
			_health_bars[i].visible = false
			_tags[i].z_index = 2
			if _tags[i].visible:
				var st_badges: Array = _unit_status_badges.get(i, [])
				if not st_badges.is_empty():
					_tags[i].text += " · " + "/".join(st_badges.slice(0, 2))
					_tags[i].reset_size()
				if _standees.has(i) and _camera != null and i < _figures.size():
					var anc_gp: Vector3 = _standees[i].card_anchor().global_position
					var lh: float = float(_tag_heights_2d.get(i, 1.66)) * _figures[i].scale.y
					var scr: Vector2 = _unproject_to_stage(anc_gp + Vector3.UP * lh)
					var p_sz: Vector2 = _tags[i].size
					_tags[i].position = Vector2(
						clampf(scr.x - p_sz.x * 0.5, 5.0, maxf(5.0, size.x - p_sz.x - 5.0)),
						scr.y - p_sz.y
					)
				vis_indices.append(i)

	# Screen-space vertical collision-avoidance so aligned fighters' nameplates NEVER overlap!
	vis_indices.sort_custom(func(a: int, b: int) -> bool:
		return _tags[a].position.y > _tags[b].position.y
	)
	for k in range(1, vis_indices.size()):
		var cur_tag := _tags[vis_indices[k]]
		var cur_w := maxf(88.0, cur_tag.size.x)
		for prev_k in range(k):
			var prev_tag := _tags[vis_indices[prev_k]]
			var prev_w := maxf(88.0, prev_tag.size.x)
			var dx := absf((cur_tag.position.x + cur_w * 0.5) - (prev_tag.position.x + prev_w * 0.5))
			if dx < (cur_w + prev_w) * 0.52:
				var min_gap := 26.0
				if cur_tag.position.y > prev_tag.position.y - min_gap and cur_tag.position.y <= prev_tag.position.y + min_gap:
					cur_tag.position.y = prev_tag.position.y - min_gap
					if dx < 34.0:
						cur_tag.position.x = clampf(cur_tag.position.x + 16.0, 5.0, maxf(5.0, size.x - cur_w - 5.0))
						prev_tag.position.x = clampf(prev_tag.position.x - 16.0, 5.0, maxf(5.0, size.x - prev_w - 5.0))

	# Floating "一袖换面" Boss Mask Phase badge directly above unit nameplate
	for mp_old_v: Variant in _mask_phase_nodes.keys():
		var mp_old := _mask_phase_nodes[mp_old_v] as Control
		if is_instance_valid(mp_old):
			mp_old.visible = false
	for mi_v: Variant in _unit_mask_phases.keys():
		var mi := int(mi_v)
		if mi < 0 or _battle == null or mi >= _battle.units.size() or int(_battle.units[mi].get("hp", 0)) <= 0:
			continue
		if mi < _actors.size() and not _actors[mi].visible:
			continue
		var phase_idx := clampi(int(_unit_mask_phases[mi_v]), 0, 3)
		var card := _mask_phase_nodes.get(mi) as PanelContainer
		if card == null or not is_instance_valid(card):
			card = PanelContainer.new()
			card.name = "BossMaskPhaseFloat_%d" % mi
			card.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card.z_index = 4
			var hb := HBoxContainer.new()
			hb.add_theme_constant_override("separation", 4)
			var icon_r := TextureRect.new()
			icon_r.name = "MaskIcon"
			icon_r.custom_minimum_size = Vector2(30, 30)
			icon_r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon_r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
			hb.add_child(icon_r)
			var mlbl := Label.new()
			mlbl.name = "MaskLabel"
			mlbl.add_theme_font_size_override("font_size", 13)
			hb.add_child(mlbl)
			card.add_child(hb)
			add_child(card)
			_mask_phase_nodes[mi] = card
		var at := AtlasTexture.new()
		at.atlas = TEX_MO_MASK_PHASES
		at.region = Rect2(phase_idx * 128, 0, 128, 128)
		var icon_tr := card.find_child("MaskIcon", true, false) as TextureRect
		if icon_tr != null:
			icon_tr.texture = at
		var p_names := ["白面·笑面", "赤面·怒目", "墨面·泣血", "裂面·破相"]
		var p_cols := [Color("#2b2b2b"), Color("#9e1f14"), Color("#421933"), Color("#b86b14")]
		var p_bgs := [Color(0.97, 0.96, 0.94, 0.90), Color(0.98, 0.91, 0.89, 0.92), Color(0.92, 0.90, 0.95, 0.92), Color(0.99, 0.95, 0.84, 0.95)]
		var st_m := StyleBoxFlat.new()
		st_m.bg_color = p_bgs[phase_idx]
		st_m.border_color = p_cols[phase_idx]
		st_m.set_border_width_all(1)
		st_m.set_corner_radius_all(8)
		st_m.content_margin_left = 5
		st_m.content_margin_right = 7
		st_m.content_margin_top = 2
		st_m.content_margin_bottom = 2
		card.add_theme_stylebox_override("panel", st_m)
		var m_lbl := card.find_child("MaskLabel", true, false) as Label
		if m_lbl != null:
			m_lbl.text = p_names[phase_idx]
			m_lbl.add_theme_color_override("font_color", p_cols[phase_idx])
		card.reset_size()
		var anchor_x := 0.0
		var anchor_top_y := 0.0
		if mi < _tags.size() and _tags[mi].visible:
			var tag_c := _tags[mi]
			anchor_x = tag_c.position.x + tag_c.size.x * 0.5
			anchor_top_y = tag_c.position.y
		elif _standees.has(mi) and _camera != null and mi < _figures.size():
			var anc_m: Vector3 = _standees[mi].card_anchor().global_position
			var lh_m: float = float(_tag_heights_2d.get(mi, 1.72)) * _figures[mi].scale.y
			var scr_m: Vector2 = _unproject_to_stage(anc_m + Vector3.UP * lh_m)
			anchor_x = scr_m.x
			anchor_top_y = scr_m.y
		elif mi < _actors.size() and _camera != null:
			var scr_ma: Vector2 = _unproject_to_stage(_actors[mi].global_position + Vector3.UP * 1.68)
			anchor_x = scr_ma.x
			anchor_top_y = scr_ma.y
		card.position = Vector2(
			clampf(anchor_x - card.size.x * 0.5, 4.0, maxf(4.0, size.x - card.size.x - 4.0)),
			maxf(4.0, anchor_top_y - card.size.y - 4.0)
		)
		card.visible = true

	for idx_v: Variant in _damage_preview_labels.keys():
		var lbl_old := _damage_preview_labels[idx_v] as Label
		if is_instance_valid(lbl_old):
			lbl_old.visible = false
	for pi_v: Variant in _damage_preview_map.keys():
		var pi := int(pi_v)
		if pi < 0 or _battle == null or pi >= _battle.units.size() or int(_battle.units[pi].get("hp", 0)) <= 0:
			continue
		var anchor_x := 0.0
		var anchor_top_y := 0.0
		if pi < _tags.size() and _tags[pi].visible:
			anchor_x = _tags[pi].position.x + _tags[pi].size.x * 0.5
			anchor_top_y = _tags[pi].position.y
		elif pi < _health_bars.size() and _health_bars[pi].visible:
			anchor_x = _health_bars[pi].position.x + _health_bars[pi].size.x * 0.5
			anchor_top_y = _health_bars[pi].position.y
		elif _standees.has(pi) and _camera != null and pi < _figures.size():
			var anc_gp: Vector3 = _standees[pi].card_anchor().global_position
			var lh: float = float(_tag_heights_2d.get(pi, 1.66)) * _figures[pi].scale.y
			var scr_p: Vector2 = _unproject_to_stage(anc_gp + Vector3.UP * lh)
			anchor_x = scr_p.x
			anchor_top_y = scr_p.y
		elif pi < _actors.size() and _camera != null:
			var scr_a: Vector2 = _unproject_to_stage(_actors[pi].global_position + Vector3.UP * 1.45)
			anchor_x = scr_a.x
			anchor_top_y = scr_a.y
		else:
			continue
		var p_lbl := _damage_preview_labels.get(pi, null) as Label
		if not is_instance_valid(p_lbl):
			p_lbl = Label.new()
			p_lbl.name = "DamagePreview_%d" % pi
			p_lbl.z_index = 6
			p_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			p_lbl.add_theme_font_size_override("font_size", 15)
			add_child(p_lbl)
			_damage_preview_labels[pi] = p_lbl
		var prev_txt := str(_damage_preview_map[pi])
		var is_lethal := ("可斩敌" in prev_txt) or ("破招" in prev_txt)
		p_lbl.add_theme_color_override("font_color", Color("#8f2116") if is_lethal else Color("#7c241b"))
		var pbox := StyleBoxFlat.new()
		pbox.bg_color = Color(0.99, 0.94, 0.80, 0.95) if is_lethal else Color(0.99, 0.92, 0.89, 0.92)
		pbox.border_color = Color("#c85a3a") if is_lethal else Color("#c96b58")
		pbox.set_border_width_all(2 if is_lethal else 1)
		pbox.set_corner_radius_all(6)
		pbox.content_margin_left = 7
		pbox.content_margin_right = 7
		pbox.content_margin_top = 2
		pbox.content_margin_bottom = 2
		p_lbl.add_theme_stylebox_override("normal", pbox)
		p_lbl.text = prev_txt
		p_lbl.reset_size()
		p_lbl.position = Vector2(
			clampf(anchor_x - p_lbl.size.x * 0.5, 4.0, maxf(4.0, size.x - p_lbl.size.x - 4.0)),
			maxf(4.0, anchor_top_y - p_lbl.size.y - 4.0)
		)
		p_lbl.visible = true


func is_auto_showcase() -> bool:
	return _auto_showcase


func set_auto_showcase(enabled: bool) -> void:
	if _auto_showcase == enabled:
		return
	_auto_showcase = enabled
	auto_showcase_changed.emit(_auto_showcase)
	if _auto_showcase:
		_showcase_cells.clear()
		_play_next_in_playlist()
	else:
		stop_showcase()


func stop_showcase() -> void:
	_auto_showcase = false
	_showcase_active = false
	_showcase_cells.clear()
	if _showcase_tween != null and _showcase_tween.is_valid():
		_showcase_tween.kill()
	_showcase_tween = null
	_showcase_pops.clear()
	if _vfx != null:
		_vfx.clear_all()
	_reset_showcase_stage_positions(false)
	_sync_resting_hex_grid(0)
	_fit_camera()
	_update_tags()
	if _strike_layer != null:
		_strike_layer.queue_redraw()


func _play_next_in_playlist() -> void:
	if not _auto_showcase or not is_inside_tree() or _live_battle:
		return
	var move_id := SHOWCASE_PLAYLIST[_playlist_cursor % SHOWCASE_PLAYLIST.size()]
	_playlist_cursor = (_playlist_cursor + 1) % SHOWCASE_PLAYLIST.size()
	play_showcase_move(move_id, false)


func _reset_showcase_stage_positions(zoom_stage := true) -> void:
	if _battle == null:
		return
	_showcase_cells.clear()
	_showcase_hp_loss.clear()
	for i in _actors.size():
		var u: Dictionary = _battle.units[i]
		_showcase_cells[i] = u.cell
		_actors[i].position = _world_position(u.cell)
		if bool(u.get("cargo", false)):
			_actors[i].visible = not zoom_stage and int(u.hp) > 0
		else:
			_actors[i].visible = true
		_figures[i].position = Vector3.ZERO
		_figures[i].rotation = Vector3.ZERO
		if _standees.has(i):
			_standees[i].reset_pose()
			_standees[i].set_facing_world_instant(Vector3.RIGHT if int(u.team) == 0 else Vector3.LEFT)
	if _grid != null:
		_grid.visible = not use_hd2d_standees and not zoom_stage
	if _tactical_grid != null:
		_tactical_grid.visible = use_hd2d_standees
	if zoom_stage and _camera != null:
		_ensure_camera_rig_initialized()
		_apply_camera_rig()
	_update_tags()


func _infer_pop_style(text: String, force_crit: bool) -> String:
	if "逼水" in text or "落水" in text or "湿缓" in text:
		return "water"
	if "夹击" in text:
		return "flank"
	if "破势" in text or "破招" in text or "破甲" in text or "碎罡" in text or "碎石" in text or "撞破" in text or "破相" in text or "撞壁" in text:
		return "break"
	if "招架" in text or "格挡" in text or "拆招" in text or "卸锋" in text:
		return "parry"
	if "回气" in text or "回春" in text or text.begins_with("+"):
		return "heal"
	if force_crit or "!" in text or "暴击" in text or "背袭" in text or "击破" in text or "击飞" in text or "震退" in text:
		return "crit"
	return "normal"


func _add_pop(world_pos: Vector3, text: String, col: Color, delay := 0.0, force_crit := false, style_kind := "") -> void:
	var skind := style_kind if not style_kind.is_empty() else _infer_pop_style(text, force_crit)
	var is_heavy := force_crit or skind in ["crit", "break", "water", "flank"]
	var drift_x := randf_range(-20.0, 20.0)
	_showcase_pops.append({
		"pos": world_pos,
		"text": text,
		"color": col,
		"elapsed": -delay,
		"is_heavy": is_heavy,
		"style_kind": skind,
		"drift_x": drift_x,
	})


# ==============================================================================
# HEX-SNAPPED 9-ARCHETYPE MARTIAL CHOREOGRAPHY (招招踩格 · 范围亮格)
# ==============================================================================
func play_showcase_move(move_id: String, manual_interrupt := true) -> void:
	if _live_battle or not SHOWCASE_META.has(move_id):
		return
	if manual_interrupt and _auto_showcase:
		_auto_showcase = false
		auto_showcase_changed.emit(false)

	if _showcase_tween != null and _showcase_tween.is_valid():
		_showcase_tween.kill()
	if _vfx != null:
		_vfx.clear_all()
	_showcase_pops.clear()
	_opening.clear()
	_showcase_active = true
	_reset_showcase_stage_positions(true)
	_moves_since_crate_restore += 1
	if _moves_since_crate_restore >= 5 and _realism != null:
		_realism.restore_corner_crates()
		_moves_since_crate_restore = 0

	var meta: Dictionary = SHOWCASE_META[move_id]
	var actor_idx := int(meta.get("actor", 0))
	var co_idx := int(meta.get("co_actor", -1))
	var effect := str(meta.get("effect", "strike"))
	var aoe := bool(meta.get("aoe", false))
	var accent: Color = meta.get("color", Color("#ffe07d"))
	var dmg := int(meta.get("damage", 5))
	var is_enemy_actor := actor_idx >= 2
	var primary_target := (0 if actor_idx == 2 else 1) if is_enemy_actor else (2 if actor_idx == 0 else 3)
	var target_indices: Array[int] = []
	if aoe:
		if is_enemy_actor:
			target_indices.append(0)
			target_indices.append(1)
		else:
			target_indices.append(2)
			target_indices.append(3)
	else:
		target_indices.append(primary_target)

	_selected = actor_idx
	_active_range_label = "%s · %s" % [str(meta.get("title", "")).split(" · ")[-1], str(meta.get("range_tag", ""))]
	showcase_move_triggered.emit(move_id)
	if _vfx != null:
		_vfx.show_cutin(str(meta.badge), str(meta.title), str(meta.sub), accent, 1.25)

	# Compute exact 《侠客风云传》 Hex Footprint!
	var actor_cell: Vector2i = _battle.units[actor_idx].cell
	var target_cell: Vector2i = _battle.units[primary_target].cell
	var target_cells: Array[Vector2i] = []
	for tid in target_indices:
		target_cells.append(_battle.units[tid].cell)
	var occ := _collect_unit_cells([actor_idx])
	var fp := _tactical_grid.compute_move_tactical_footprint(actor_cell, target_cells, effect, move_id, occ)
	var stand_cell: Vector2i = fp["stand_cell"]
	var aoe_cells: Array[Vector2i] = []
	for c: Vector2i in fp["aoe"]:
		aoe_cells.append(c)
	var hit_cells: Array[Vector2i] = []
	for hc: Vector2i in fp["hits"]:
		hit_cells.append(hc)
	var gold_cells: Array[Vector2i] = []
	for gc: Vector2i in fp["gold"]:
		gold_cells.append(gc)
	var teams := _ally_and_enemy_cells()

	# Show initial tactical board: Green under caster, Gold on step/landing cell, Crimson on AoE!
	var init_active: Array[Vector2i] = [actor_cell]
	if co_idx >= 0:
		init_active.append(_battle.units[co_idx].cell)
	_tactical_grid.set_tactical_state(init_active, gold_cells, aoe_cells, hit_cells, teams[0], teams[1])

	var home_pos := _world_position(actor_cell)
	var target_pos := _world_position(target_cell)
	var approach_dir := Vector3.LEFT if is_enemy_actor else Vector3.RIGHT
	var cam_rx := _camera.global_basis.x if _camera != null else Vector3.RIGHT
	var fsign := 1.0 if approach_dir.dot(cam_rx) >= 0.0 else -1.0

	_showcase_tween = create_tween()
	_showcase_tween.set_speed_scale(_playback_rate)

	if move_id == "staff_sky_crack":
		_choreo_staff_sky_slam(actor_idx, primary_target, actor_cell, stand_cell, home_pos, target_pos, approach_dir, fsign, accent, dmg, aoe_cells, hit_cells, teams)
	elif effect == "lunge":
		var land_cell := gold_cells[0] if not gold_cells.is_empty() else stand_cell
		_choreo_through_lunge(actor_idx, primary_target, actor_cell, land_cell, home_pos, target_pos, approach_dir, fsign, accent, dmg, aoe_cells, hit_cells, teams)
	elif effect in ["uppercut", "interrupt"]:
		_choreo_rising_uppercut(actor_idx, primary_target, actor_cell, stand_cell, home_pos, target_pos, approach_dir, fsign, accent, dmg, aoe_cells, hit_cells, teams)
	elif effect == "flurry":
		var cross_cell := _tactical_grid.behind_target_cell(stand_cell, target_cell, _collect_unit_cells([actor_idx]))
		_choreo_crossup_flurry(actor_idx, primary_target, actor_cell, stand_cell, cross_cell, home_pos, target_pos, approach_dir, fsign, accent, dmg, aoe_cells, hit_cells, teams)
	elif effect == "sweep":
		_choreo_whirlwind_sweep(actor_idx, target_indices, actor_cell, stand_cell, home_pos, approach_dir, fsign, accent, dmg, aoe_cells, hit_cells, teams)
	elif effect == "push":
		var knock_cell := _tactical_grid.behind_target_cell(stand_cell, target_cell, _collect_unit_cells([primary_target]))
		_choreo_heavy_push(actor_idx, primary_target, actor_cell, stand_cell, target_cell, knock_cell, home_pos, target_pos, approach_dir, fsign, accent, dmg, aoe_cells, hit_cells, teams)
	elif effect == "pierce":
		_choreo_double_pierce(actor_idx, primary_target, actor_cell, home_pos, target_pos, approach_dir, fsign, accent, dmg, aoe_cells, hit_cells, teams)
	elif effect in ["myriad_swords", "frost_blossom", "thunder_fall", "dual_taiji"]:
		_choreo_command_ultimate(actor_idx, co_idx, target_indices, effect, home_pos, approach_dir, fsign, accent, dmg)
	else:
		_choreo_duel_exchange(actor_idx, primary_target, effect, actor_cell, stand_cell, home_pos, target_pos, approach_dir, fsign, accent, dmg, aoe_cells, hit_cells, teams)

	_showcase_tween.tween_interval(0.30)
	_showcase_tween.tween_callback(func() -> void:
		_sync_resting_hex_grid(actor_idx)
		if _auto_showcase and not _live_battle:
			_play_next_in_playlist()
	)


func _tween_return_sprint(st: Hd2dStandee, actor_node: Node3D, home_pos: Vector3, restore_dir: Vector3, dur := 0.22, sync_grid := false) -> void:
	_showcase_tween.tween_callback(func() -> void:
		st.set_facing_world(home_pos - actor_node.position)
		st.play_locomotion_burst(dur, true)
	)
	_showcase_tween.tween_property(actor_node, "position", home_pos, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_showcase_tween.tween_callback(func() -> void:
		st.reset_pose()
		st.set_facing_world(restore_dir)
		if sync_grid:
			_sync_unit_facings_on_grid()
	)


## 1. 直线穿身落背格 (惊鸿步剑 / 疾风掠影刀 -> 触发「背袭破防·暴击！」+ 顿帧 + 特写推镜)
func _choreo_through_lunge(actor_idx: int, tid: int, home_cell: Vector2i, land_cell: Vector2i, home_pos: Vector3, target_pos: Vector3, dir: Vector3, fsign: float, accent: Color, dmg: int, aoe_cells: Array[Vector2i], hit_cells: Array[Vector2i], teams: Array) -> void:
	var actor_node := _actors[actor_idx]
	var st := _standees[actor_idx]
	var behind_pos := _world_position(land_cell)
	var mid_pos := home_pos.lerp(behind_pos, 0.45) + Vector3(0.0, 0.0, -0.32)

	_showcase_tween.tween_callback(func() -> void:
		st.set_facing_world(dir)
		st.set_pose_explicit("windup")
		if _wuxia_audio != null:
			_wuxia_audio.play_cue("step_stone")
		if _vfx != null:
			_vfx.spawn_boot_dust(home_pos, fsign, Color("#dcd2be"), 0.95)
	)
	_showcase_tween.tween_interval(0.14)

	_showcase_tween.tween_callback(func() -> void:
		st.set_pose_explicit("strike_a")
		st.start_afterimage_trail(4, 0.032, accent)
		_play_weapon_swing_sfx(actor_idx)
		if _realism != null:
			_realism.trigger_qi_gust(mid_pos, 2.2, 0.9, dir)
	)
	_showcase_tween.tween_property(actor_node, "position", mid_pos, 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_showcase_tween.tween_callback(func() -> void:
		if _vfx != null:
			_vfx.spawn_pierce_lance(mid_pos, behind_pos, accent, 0.95)
	)
	_showcase_tween.tween_property(actor_node, "position", behind_pos, 0.11).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)

	# Land dead-center BEHIND enemy -> Emerald Green Hex shifts onto `land_cell` + Backstab Crit!
	_showcase_tween.tween_callback(func() -> void:
		_showcase_cells[actor_idx] = land_cell
		st.set_facing_world(-dir)
		_tactical_grid.set_tactical_state([land_cell], [], aoe_cells, hit_cells, teams[0], teams[1])
		_sync_unit_facings_on_grid()
		st.set_pose_explicit("finisher")
		_pulse_cinematic_camera(target_pos, 0.85, 0.34)
	)
	_showcase_tween.tween_interval(0.10)
	_showcase_tween.tween_callback(func() -> void:
		_apply_asymmetric_hitstop(actor_idx, [tid], 0.088, true)
		_apply_showcase_hp_damage(tid, dmg + 1)
		if _wuxia_audio != null:
			_wuxia_audio.play_cue("backstab_crit", 0.8)
		if _vfx != null:
			_vfx.spawn_cross_rend(target_pos, accent, 1.08)
			_vfx.spawn_clash_sparks(target_pos + Vector3(0, 0.90, 0), accent, 1.12, dir)
			_vfx.directional_camera_punch(dir, 0.125, -0.18, 0.32)
		if _standees.has(tid):
			_standees[tid].play_backstab_hit(dir, 10, create_tween())
		_add_pop(target_pos + Vector3(-0.1, 1.28, 0), "−%d 背袭暴击!" % (dmg + 1), Color("#ffd86b"), 0.0, true)
	)
	_showcase_tween.tween_interval(0.36)
	_showcase_tween.tween_callback(func() -> void:
		_showcase_cells[actor_idx] = home_cell
		_tactical_grid.set_tactical_state([land_cell], [home_cell], [], [], teams[0], teams[1])
	)
	_tween_return_sprint(st, actor_node, home_pos, dir, 0.22, true)


func _safe_melee_strike_spot(stand_pos: Vector3, target_pos: Vector3, min_clearance := 0.88) -> Vector3:
	var delta := Vector2(stand_pos.x - target_pos.x, stand_pos.z - target_pos.z)
	var dist := delta.length()
	if dist >= min_clearance or dist <= 0.001:
		return stand_pos
	var dir2 := delta / dist
	return Vector3(target_pos.x + dir2.x * min_clearance, stand_pos.y, target_pos.z + dir2.y * min_clearance)


## 2. 踏格低扫 · 旱地升龙击飞 (挑月剑 / 截风点穴 / 断水截脉刀)
func _choreo_rising_uppercut(actor_idx: int, tid: int, home_cell: Vector2i, stand_cell: Vector2i, home_pos: Vector3, target_pos: Vector3, dir: Vector3, fsign: float, accent: Color, dmg: int, aoe_cells: Array[Vector2i], hit_cells: Array[Vector2i], teams: Array) -> void:
	var actor_node := _actors[actor_idx]
	var st := _standees[actor_idx]
	var strike_spot := _safe_melee_strike_spot(_world_position(stand_cell), target_pos)

	_showcase_tween.tween_callback(func() -> void:
		st.set_facing_world(dir)
		st.set_pose_explicit("windup")
		if _wuxia_audio != null:
			_wuxia_audio.play_cue("step_stone")
		if _vfx != null:
			_vfx.spawn_boot_dust(home_pos, fsign)
	)
	_showcase_tween.tween_property(actor_node, "position", strike_spot, 0.15).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)

	_showcase_tween.tween_callback(func() -> void:
		_tactical_grid.set_tactical_state([stand_cell], [], aoe_cells, hit_cells, teams[0], teams[1])
		_play_weapon_swing_sfx(actor_idx)
		if actor_idx == 0:
			st.play_sword_clip("tiaoyue", 34, 96, 40.0)
		else:
			st.set_pose_explicit("strike_a")
		if _vfx != null:
			_vfx.spawn_weapon_slash(st.card_anchor(), Vector3(0.32 * fsign, 0.52, 0.0), fsign, accent, -22.0, 0.85)
	)
	_showcase_tween.tween_interval(0.11)

	_showcase_tween.tween_callback(func() -> void:
		_apply_asymmetric_hitstop(actor_idx, [tid], 0.075, true)
		_apply_showcase_hp_damage(tid, dmg)
		if actor_idx != 0:
			st.set_pose_explicit("strike_b")
		st.start_afterimage_trail(3, 0.04, accent)
		if _wuxia_audio != null:
			_wuxia_audio.play_cue("flesh_hit", 0.7)
		if _realism != null:
			_realism.trigger_qi_gust(target_pos, 2.4, 0.95, dir)
		if _vfx != null:
			_vfx.spawn_boot_dust(strike_spot, fsign, accent.lerp(Color.WHITE, 0.55), 0.95)
			_vfx.spawn_rising_dragon(st.card_anchor(), Vector3(0.38 * fsign, 0.88, 0.0), fsign, accent, 1.05)
			_vfx.spawn_clash_sparks(target_pos + Vector3(0, 1.15, 0), accent, 1.05, Vector3(dir.x * 0.5, 0.85, 0.0))
			_vfx.directional_camera_punch(Vector3(dir.x * 0.45, 0.90, 0.0), 0.105, -0.17, 0.32)
		if _standees.has(tid):
			_standees[tid].play_airborne_hit(dir, 0.78, create_tween())
		_add_pop(target_pos + Vector3(0, 1.48, 0), "−%d 破防击飞" % dmg, accent.lightened(0.22), 0.0, true)
	)
	_showcase_tween.tween_property(actor_node, "position", strike_spot + Vector3(0.0, 0.78, 0.0), 0.17).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_showcase_tween.tween_interval(0.07)
	_showcase_tween.tween_property(actor_node, "position", strike_spot, 0.19).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_showcase_tween.tween_callback(func() -> void:
		_tactical_grid.set_tactical_state([stand_cell], [home_cell], [], [], teams[0], teams[1])
	)
	_tween_return_sprint(st, actor_node, home_pos, dir, 0.22, false)


## 3. 跨格跃顶 · 梅花七格坠砸 (千钧劈山棍 -> 碎石裂坑持久战痕 + 震碎木箱酒坛 + 特写推镜)
func _choreo_staff_sky_slam(actor_idx: int, tid: int, home_cell: Vector2i, stand_cell: Vector2i, home_pos: Vector3, target_pos: Vector3, dir: Vector3, fsign: float, accent: Color, dmg: int, aoe_cells: Array[Vector2i], hit_cells: Array[Vector2i], teams: Array) -> void:
	var actor_node := _actors[actor_idx]
	var st := _standees[actor_idx]
	var slam_spot := _safe_melee_strike_spot(_world_position(stand_cell), target_pos)
	var apex_spot := home_pos.lerp(slam_spot, 0.75) + Vector3(0.0, 1.16, 0.0)

	_showcase_tween.tween_callback(func() -> void:
		st.set_facing_world(dir)
		st.set_pose_explicit("windup")
		if _wuxia_audio != null:
			_wuxia_audio.play_cue("step_stone")
		if _vfx != null:
			_vfx.spawn_boot_dust(home_pos, fsign, Color("#dcd2be"), 1.05)
	)
	_showcase_tween.tween_interval(0.12)

	_showcase_tween.tween_callback(func() -> void:
		st.set_pose_explicit("finisher")
		st.start_afterimage_trail(4, 0.04, accent)
		_play_weapon_swing_sfx(actor_idx)
		_pulse_cinematic_camera(target_pos, 0.84, 0.48)
	)
	_showcase_tween.tween_property(actor_node, "position", apex_spot, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_showcase_tween.tween_interval(0.10)

	_showcase_tween.tween_property(actor_node, "position", slam_spot, 0.11).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	_showcase_tween.tween_callback(func() -> void:
		_tactical_grid.set_tactical_state([stand_cell], [], aoe_cells, hit_cells, teams[0], teams[1])
		st.set_pose_explicit("strike_a")
		# Bone-crushing 108ms Heavy War-Staff Hitstop + 58Hz Defender Vibration + 3D Flying Stone Chips!
		_apply_asymmetric_hitstop(actor_idx, [tid], 0.108, true)
		_apply_showcase_hp_damage(tid, dmg)
		if _wuxia_audio != null:
			_wuxia_audio.play_cue("heavy_staff_slam", 1.4)
			_wuxia_audio.play_cue("crate_smash", -1.2)
		if _realism != null:
			_realism.spawn_battle_scar(target_pos, "crater")
			_realism.trigger_qi_gust(target_pos, 4.5, 1.35, dir, true)
		if _vfx != null:
			_vfx.spawn_heavy_crush(target_pos, accent, 1.08)
			_vfx.spawn_clash_sparks(target_pos + Vector3(0, 0.65, 0), accent, 1.15, Vector3(dir.x * 0.4, -0.9, 0.0), true)
			_vfx.directional_camera_punch(Vector3(dir.x * 0.35, -1.0, 0.0), 0.155, -0.22, 0.38)
		if _standees.has(tid):
			_standees[tid].play_airborne_hit(dir, 0.62, create_tween())
		_add_pop(target_pos + Vector3(0, 1.30, 0), "−%d 崩山碎石!" % dmg, accent.lightened(0.25), 0.0, true)
	)
	_showcase_tween.tween_interval(0.38)
	_showcase_tween.tween_callback(func() -> void:
		_tactical_grid.set_tactical_state([stand_cell], [home_cell], [], [], teams[0], teams[1])
	)
	_tween_return_sprint(st, actor_node, home_pos, dir, 0.24, false)


## 4. 前格被敌招架 · 闪入敌后格绕背破防暴击 (青莲剑歌 / 流云连携 / 松影回旋刀)
func _choreo_crossup_flurry(actor_idx: int, tid: int, home_cell: Vector2i, front_cell: Vector2i, back_cell: Vector2i, home_pos: Vector3, target_pos: Vector3, dir: Vector3, fsign: float, accent: Color, dmg: int, aoe_cells: Array[Vector2i], hit_cells: Array[Vector2i], teams: Array) -> void:
	var actor_node := _actors[actor_idx]
	var st := _standees[actor_idx]
	var front_spot := _safe_melee_strike_spot(_world_position(front_cell), target_pos)
	var back_spot := _world_position(back_cell)
	var hit1_dmg := maxi(1, (dmg - 1) / 2)
	var hit2_dmg := maxi(3, dmg - hit1_dmg + 1)

	_showcase_tween.tween_callback(func() -> void:
		st.set_facing_world(dir)
		st.set_pose_explicit("windup")
		if _wuxia_audio != null:
			_wuxia_audio.play_cue("step_stone")
		if _vfx != null:
			_vfx.spawn_boot_dust(home_pos, fsign)
	)
	_showcase_tween.tween_property(actor_node, "position", front_spot, 0.14).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)

	# Hit 1 on `front_cell`: Defender raises weapon in `guard_brace` to PARRY (横兵招架 + 金铁交鸣 + 60ms 顿帧)!
	_showcase_tween.tween_callback(func() -> void:
		_tactical_grid.set_tactical_state([front_cell], [back_cell], aoe_cells, hit_cells, teams[0], teams[1])
		_apply_asymmetric_hitstop(actor_idx, [tid], 0.060, false)
		_apply_showcase_hp_damage(tid, hit1_dmg)
		if _wuxia_audio != null:
			_wuxia_audio.play_cue("parry_clang", 0.8)
		if actor_idx == 0:
			st.play_sword_clip("xieying", 38, 62, 42.0)
		else:
			st.set_pose_explicit("strike_a")
		if _vfx != null:
			_vfx.spawn_weapon_slash(st.card_anchor(), Vector3(0.36 * fsign, 0.84, 0.0), fsign, accent, 24.0, 0.98)
			_vfx.spawn_clash_sparks(target_pos + Vector3(0, 0.92, 0), Color("#fff2a6"), 1.12, dir)
			_vfx.directional_camera_punch(dir, 0.068, -0.08, 0.18)
		if _standees.has(tid):
			_standees[tid].play_parry_block(dir, create_tween())
		_add_pop(target_pos + Vector3(-0.22, 1.18, 0), "招架 −%d" % hit1_dmg, Color("#ffe89c"))
	)
	_showcase_tween.tween_interval(0.17)

	# Cross-up behind defender's back onto `back_cell` -> Rear Backstab Crit!
	_showcase_tween.tween_callback(func() -> void:
		st.start_afterimage_trail(3, 0.032, accent)
		_play_weapon_swing_sfx(actor_idx)
		if _vfx != null:
			_vfx.spawn_boot_dust(front_spot, fsign, accent.lerp(Color.WHITE, 0.55), 0.92)
	)
	_showcase_tween.tween_property(actor_node, "position", back_spot, 0.11).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	_showcase_tween.tween_callback(func() -> void:
		_showcase_cells[actor_idx] = back_cell
		_tactical_grid.set_tactical_state([back_cell], [], aoe_cells, hit_cells, teams[0], teams[1])
		var back_face := (target_pos - back_spot).normalized()
		if back_face.length_squared() < 0.01:
			back_face = -dir
		st.set_facing_world(back_face)
		_sync_unit_facings_on_grid()
		var b_sign := st.facing_sign()
		_apply_asymmetric_hitstop(actor_idx, [tid], 0.085, true)
		_apply_showcase_hp_damage(tid, hit2_dmg)
		if _wuxia_audio != null:
			_wuxia_audio.play_cue("backstab_crit", 0.8)
		if _realism != null:
			_realism.trigger_qi_gust(target_pos, 2.5, 0.95, back_face)
		if actor_idx == 0:
			st.play_sword_clip("xieying", 62, 102, 42.0)
		else:
			st.set_pose_explicit("strike_b")
		if _vfx != null:
			_vfx.spawn_weapon_slash(st.card_anchor(), Vector3(0.38 * b_sign, 0.88, 0.0), b_sign, Color("#ffffff").lerp(accent, 0.65), -28.0, 1.05)
			_vfx.spawn_cross_rend(target_pos, accent, 0.98)
			_vfx.spawn_clash_sparks(target_pos + Vector3(0, 0.88, 0), accent, 1.05, back_face)
			_vfx.directional_camera_punch(back_face, 0.115, -0.16, 0.30)
		if _standees.has(tid):
			_standees[tid].play_backstab_hit(back_face, 10, create_tween())
		_add_pop(target_pos + Vector3(0.14, 1.44, 0), "−%d 绕背破防!" % hit2_dmg, Color("#ffd86b"), 0.0, true)
	)
	_showcase_tween.tween_interval(0.32)
	_showcase_tween.tween_callback(func() -> void:
		_showcase_cells[actor_idx] = home_cell
		_tactical_grid.set_tactical_state([back_cell], [home_cell], [], [], teams[0], teams[1])
	)
	_tween_return_sprint(st, actor_node, home_pos, dir, 0.22, true)


## 5. 踏入阵心格 · 扇形三格 / 周身六格旋风扫堂 (斜影剑 / 盘龙扫堂棍)
func _choreo_whirlwind_sweep(actor_idx: int, target_indices: Array[int], home_cell: Vector2i, stand_cell: Vector2i, home_pos: Vector3, dir: Vector3, fsign: float, accent: Color, dmg: int, aoe_cells: Array[Vector2i], hit_cells: Array[Vector2i], teams: Array) -> void:
	var actor_node := _actors[actor_idx]
	var st := _standees[actor_idx]
	var spin_spot := _world_position(stand_cell)
	if not target_indices.is_empty():
		var t0_pos := _actors[target_indices[0]].position
		spin_spot = _safe_melee_strike_spot(spin_spot, t0_pos)

	_showcase_tween.tween_callback(func() -> void:
		st.set_facing_world(dir)
		st.set_pose_explicit("windup")
		if _wuxia_audio != null:
			_wuxia_audio.play_cue("step_stone")
		if _vfx != null:
			_vfx.spawn_boot_dust(home_pos, fsign)
	)
	_showcase_tween.tween_property(actor_node, "position", spin_spot, 0.16).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)

	_showcase_tween.tween_callback(func() -> void:
		_tactical_grid.set_tactical_state([stand_cell], [], aoe_cells, hit_cells, teams[0], teams[1])
		_play_weapon_swing_sfx(actor_idx)
		if _realism != null:
			_realism.trigger_qi_gust(spin_spot, 3.6, 1.15, dir)
		if actor_idx == 0:
			st.play_sword_clip("xieying", 38, 98, 42.0)
		st.play_spin_turn(3, 0.28, create_tween())
		if _vfx != null:
			_vfx.spawn_whirl_sweep(st.card_anchor(), fsign, accent, 1.08)
			_vfx.pulse_camera(0.08, -0.14, 0.28)
	)
	_showcase_tween.tween_interval(0.14)
	_showcase_tween.tween_callback(func() -> void:
		var is_staff_sweep := (actor_idx == 2)
		_apply_asymmetric_hitstop(actor_idx, target_indices, 0.088 if is_staff_sweep else 0.065, is_staff_sweep)
		if _wuxia_audio != null:
			_wuxia_audio.play_cue("heavy_staff_slam" if is_staff_sweep else "flesh_hit", 0.6)
		if _vfx != null:
			_vfx.directional_camera_punch(dir, 0.115 if is_staff_sweep else 0.088, -0.15, 0.28)
		for tid in target_indices:
			_apply_showcase_hp_damage(tid, dmg)
			var tpos := _actors[tid].position
			if _standees.has(tid):
				_standees[tid].play_hit(dir, 10, create_tween())
			if _vfx != null:
				_vfx.spawn_clash_sparks(tpos + Vector3(0, 0.78, 0), accent, 0.92, dir, is_staff_sweep)
				_vfx.spawn_boot_dust(tpos, -fsign, Color("#dcd2be"), 0.88)
			_add_pop(tpos + Vector3(0, 1.20, 0), "−%d" % dmg, accent.lightened(0.22))
	)
	_showcase_tween.tween_interval(0.32)
	_tween_return_sprint(st, actor_node, home_pos, dir, 0.22, false)


## 6. 扇形硬撼 · 震退敌手滑入后格 (回澜剑 / 崩山横棍 -> 滑退擦石声 + 碎石痕)
func _choreo_heavy_push(actor_idx: int, tid: int, home_cell: Vector2i, stand_cell: Vector2i, target_cell: Vector2i, knock_cell: Vector2i, home_pos: Vector3, target_pos: Vector3, dir: Vector3, fsign: float, accent: Color, dmg: int, aoe_cells: Array[Vector2i], hit_cells: Array[Vector2i], teams: Array) -> void:
	var actor_node := _actors[actor_idx]
	var st := _standees[actor_idx]
	var target_node := _actors[tid]
	var brace_spot := _safe_melee_strike_spot(_world_position(stand_cell), target_pos)
	var skid_dest := _world_position(knock_cell) if knock_cell != target_cell else (target_pos + dir * 1.15)

	_showcase_tween.tween_callback(func() -> void:
		st.set_facing_world(dir)
		st.set_pose_explicit("windup")
		if _wuxia_audio != null:
			_wuxia_audio.play_cue("step_stone")
		if _vfx != null:
			_vfx.spawn_boot_dust(home_pos, fsign)
	)
	_showcase_tween.tween_property(actor_node, "position", brace_spot, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_showcase_tween.tween_callback(func() -> void:
		_tactical_grid.set_tactical_state([stand_cell], [knock_cell], aoe_cells, hit_cells, teams[0], teams[1])
	)
	_showcase_tween.tween_interval(0.08)

	_showcase_tween.tween_callback(func() -> void:
		var is_staff_push := (actor_idx == 2)
		_apply_asymmetric_hitstop(actor_idx, [tid], 0.095 if is_staff_push else 0.072, true)
		_apply_showcase_hp_damage(tid, dmg)
		_play_weapon_swing_sfx(actor_idx)
		if _wuxia_audio != null:
			_wuxia_audio.play_cue("heavy_staff_slam" if is_staff_push else "flesh_hit", 0.8)
			_wuxia_audio.play_cue("skid_stone", 0.3)
		if _realism != null:
			_realism.trigger_qi_gust(target_pos, 3.0, 1.05, dir)
			if is_staff_push:
				_realism.spawn_battle_scar(target_pos, "crater")
		if actor_idx == 0:
			st.play_sword_clip("huilan", 40, 98, 40.0)
		else:
			st.set_pose_explicit("strike_a")
		if _vfx != null:
			_vfx.spawn_weapon_slash(st.card_anchor(), Vector3(0.38 * fsign, 0.82, 0.0), fsign, accent, -6.0, 1.05)
			_vfx.spawn_clash_sparks(target_pos + Vector3(0, 0.84, 0), accent, 1.05, dir, is_staff_push)
			_vfx.spawn_boot_dust(target_pos, -fsign, Color("#dcd2be"), 1.08)
			_vfx.directional_camera_punch(dir, 0.125 if is_staff_push else 0.098, -0.16, 0.30)
		if _standees.has(tid):
			_standees[tid].play_hit(dir, 10, create_tween())
		_add_pop(target_pos + Vector3(0, 1.22, 0), "−%d 震退!" % dmg, accent.lightened(0.22), 0.0, true)
	)
	_showcase_tween.tween_property(target_node, "position", skid_dest, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_showcase_tween.tween_callback(func() -> void:
		if _vfx != null:
			_vfx.spawn_boot_dust(skid_dest, -fsign, Color("#dcd2be"), 0.88)
	)
	_showcase_tween.tween_interval(0.24)
	_showcase_tween.tween_callback(func() -> void:
		st.set_facing_world(home_pos - actor_node.position)
		st.play_locomotion_burst(0.22, true)
	)
	_showcase_tween.set_parallel(true)
	_showcase_tween.tween_property(actor_node, "position", home_pos, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_showcase_tween.tween_property(target_node, "position", target_pos, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_showcase_tween.chain().tween_callback(func() -> void:
		st.reset_pose()
		st.set_facing_world(dir)
	)


## 7. 直线三格朱红剑路 · 二段破空贯刺 (穿云剑 -> 首刺被格挡 · 二刺破甲插地残剑)
func _choreo_double_pierce(actor_idx: int, tid: int, home_cell: Vector2i, home_pos: Vector3, target_pos: Vector3, dir: Vector3, fsign: float, accent: Color, dmg: int, aoe_cells: Array[Vector2i], hit_cells: Array[Vector2i], teams: Array) -> void:
	var actor_node := _actors[actor_idx]
	var st := _standees[actor_idx]
	var fwd_cell := _tactical_grid.step_cell(home_cell, _tactical_grid.best_dir_toward(home_cell, _battle.units[tid].cell))
	var step1 := _world_position(fwd_cell) if _tactical_grid.is_walkable(fwd_cell) else (home_pos + dir * 0.55)

	_showcase_tween.tween_callback(func() -> void:
		st.set_facing_world(dir)
		st.play_sword_clip("chuanyun", 22, 102, 36.0)
	)
	_showcase_tween.tween_interval(0.56)
	_showcase_tween.tween_callback(func() -> void:
		if _tactical_grid.is_walkable(fwd_cell):
			_tactical_grid.set_tactical_state([fwd_cell], [], aoe_cells, hit_cells, teams[0], teams[1])
		_play_weapon_swing_sfx(actor_idx)
		if _vfx != null:
			_vfx.spawn_boot_dust(home_pos, fsign)
			_vfx.spawn_pierce_lance(step1, target_pos, accent, 1.0)
	)
	_showcase_tween.tween_property(actor_node, "position", step1, 0.10).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_showcase_tween.tween_callback(func() -> void:
		_apply_asymmetric_hitstop(actor_idx, [tid], 0.056, false)
		_apply_showcase_hp_damage(tid, 1)
		if _wuxia_audio != null:
			_wuxia_audio.play_cue("parry_clang", 0.6)
		if _vfx != null:
			_vfx.spawn_clash_sparks(target_pos + Vector3(0, 0.90, 0), Color("#fff2a6"), 1.02, dir)
			_vfx.directional_camera_punch(dir, 0.062, -0.07, 0.16)
		if _standees.has(tid):
			_standees[tid].play_parry_block(dir, create_tween())
		_add_pop(target_pos + Vector3(-0.15, 1.18, 0), "招架 −1", Color("#ffe89c"))
	)
	_showcase_tween.tween_interval(0.58)
	_showcase_tween.tween_callback(func() -> void:
		_apply_asymmetric_hitstop(actor_idx, [tid], 0.082, true)
		_apply_showcase_hp_damage(tid, maxi(3, dmg - 1))
		if _wuxia_audio != null:
			_wuxia_audio.play_cue("sword_ring", 0.5)
			_wuxia_audio.play_cue("backstab_crit", 0.6)
		if _realism != null:
			_realism.trigger_qi_gust(target_pos, 2.8, 0.9, dir)
			_realism.spawn_battle_scar(target_pos + dir * 0.35, "sword")
		if _vfx != null:
			_vfx.spawn_pierce_lance(step1, target_pos, Color("#ffffff").lerp(accent, 0.6), 1.15)
			_vfx.directional_camera_punch(dir, 0.112, -0.16, 0.28)
			_vfx.spawn_clash_sparks(target_pos + Vector3(0, 0.88, 0), Color.WHITE, 1.12, dir)
		if _standees.has(tid):
			_standees[tid].play_backstab_hit(dir, 10, create_tween())
		_add_pop(target_pos + Vector3(0.18, 1.38, 0), "−%d 破甲贯刺!" % maxi(3, dmg - 1), Color.WHITE, 0.0, true)
	)
	_showcase_tween.tween_interval(0.30)
	_tween_return_sprint(st, actor_node, home_pos, dir, 0.22, false)


## 8. 翡翠本格掐诀 · 梅花七格敕剑轰击 (万剑归宗 / 寒江映雪剑 / 九霄惊雷剑 / 太虚两仪阵 -> 电影推镜 + 冰面/焦雷/残剑地形战痕)
func _choreo_command_ultimate(actor_idx: int, co_idx: int, target_indices: Array[int], effect: String, home_pos: Vector3, dir: Vector3, fsign: float, accent: Color, dmg: int) -> void:
	var st := _standees[actor_idx]
	var targets_3d: Array[Vector3] = []
	for tid in target_indices:
		targets_3d.append(_actors[tid].position)

	_showcase_tween.tween_callback(func() -> void:
		_pulse_cinematic_camera(home_pos.lerp(targets_3d[0], 0.62), 0.82, 0.62)
		_play_weapon_swing_sfx(actor_idx)
		st.pulse_rim_light(accent, 0.92, 0.65)
		if _vfx != null:
			_vfx.trigger_sword_domain(targets_3d[0], accent, 0.90, 0.72)
			_vfx.spawn_boot_dust(home_pos, fsign, accent.lerp(Color.WHITE, 0.55), 0.90)
			if effect != "thunder_fall":
				var sec := Color("#5ce8ff") if effect == "dual_taiji" else Color.TRANSPARENT
				_vfx.spawn_command_swords_2d(home_pos, targets_3d, accent, 7, sec, 0.28)
			if co_idx >= 0 and co_idx < _actors.size():
				var co_pos := _actors[co_idx].position
				_vfx.spawn_command_swords_2d(co_pos, targets_3d, Color("#62ecff"), 6, accent, 0.28)
		st.play_strike(dir, 0.28, create_tween(), effect)
		if co_idx >= 0 and _standees.has(co_idx):
			_standees[co_idx].pulse_rim_light(FROST_INK, 0.88, 0.60)
			_standees[co_idx].play_strike(dir, 0.28, create_tween(), "frost_blossom")
	)

	_showcase_tween.tween_interval(0.42)
	_showcase_tween.tween_callback(func() -> void:
		_apply_asymmetric_hitstop(actor_idx, target_indices, 0.092, true)
		if _wuxia_audio != null:
			if effect == "thunder_fall":
				_wuxia_audio.play_cue("thunder_crack", 1.0)
			elif effect == "frost_blossom":
				_wuxia_audio.play_cue("frost_chime", 0.8)
				_wuxia_audio.play_cue("flesh_hit", 0.2)
			else:
				_wuxia_audio.play_cue("sword_ring", 0.6)
				_wuxia_audio.play_cue("stone_boom", -0.5)
			if effect in ["myriad_swords", "dual_taiji"]:
				_wuxia_audio.play_cue("crate_smash", -1.6)
		if _realism != null:
			_realism.trigger_qi_gust(targets_3d[0], 4.8, 1.30, dir, effect in ["myriad_swords", "dual_taiji", "thunder_fall"])
		if _vfx != null:
			_vfx.directional_camera_punch(Vector3(dir.x * 0.5, -0.85, 0.0), 0.135, -0.19, 0.36)
			if effect == "thunder_fall":
				_vfx.spawn_sky_pillar(targets_3d[0], accent, true, 0.50)
			elif effect == "frost_blossom":
				_vfx.spawn_low_ice_crystals(home_pos.lerp(targets_3d[0], 0.45), targets_3d[0], 3)
		for tid in target_indices:
			_apply_showcase_hp_damage(tid, dmg)
			var tpos := _actors[tid].position
			var tcell: Vector2i = _battle.units[tid].cell
			if _standees.has(tid):
				_standees[tid].pulse_rim_light(accent, 0.92, 0.45)
				_standees[tid].play_backstab_hit(dir, 10, create_tween())
			if _vfx != null:
				_vfx.spawn_cross_rend(tpos, accent, 0.92)
				_vfx.spawn_clash_sparks(tpos + Vector3(0, 0.86, 0), accent, 0.96, dir, effect == "thunder_fall")
			if _realism != null:
				if effect == "frost_blossom":
					_realism.spawn_battle_scar(tpos, "frost")
					for hc in _tactical_grid.cluster_7_cells(tcell):
						_tactical_grid.set_terrain_hazard(hc, "frost", 14.0)
				elif effect == "thunder_fall":
					_realism.spawn_battle_scar(tpos, "scorch")
					_tactical_grid.set_terrain_hazard(tcell, "thunder", 14.0)
				else:
					_realism.spawn_battle_scar(tpos + Vector3(0.22, 0.0, 0.14), "sword")
			var suffix := " 冰封绝斩!" if effect == "frost_blossom" else (" 焦雷轰顶!" if effect == "thunder_fall" else " 剑阵贯破!")
			_add_pop(tpos + Vector3(0, 1.26, 0), "−%d%s" % [dmg, suffix], accent.lightened(0.25), 0.0, true)
		if effect == "dual_taiji":
			_standees[0].play_heal_aura(create_tween())
			_add_pop(home_pos + Vector3(0, 1.32, 0), "+3 回气", HEAL_INK)
	)
	_showcase_tween.tween_interval(0.46)


## 9. 踏格近身拆招 · 金铁架招接破防刺击 (基础剑式 / 松风剑 / 听岚护剑 / 归元剑意 / 回春拂袖)
func _choreo_duel_exchange(actor_idx: int, tid: int, effect: String, home_cell: Vector2i, stand_cell: Vector2i, home_pos: Vector3, target_pos: Vector3, dir: Vector3, fsign: float, accent: Color, dmg: int, aoe_cells: Array[Vector2i], hit_cells: Array[Vector2i], teams: Array) -> void:
	var actor_node := _actors[actor_idx]
	var st := _standees[actor_idx]
	var strike_spot := _safe_melee_strike_spot(_world_position(stand_cell), target_pos)

	_showcase_tween.tween_callback(func() -> void:
		st.set_facing_world(dir)
		st.set_pose_explicit("windup")
		if _wuxia_audio != null:
			_wuxia_audio.play_cue("step_stone")
		if _vfx != null:
			_vfx.spawn_boot_dust(home_pos, fsign)
	)
	_showcase_tween.tween_property(actor_node, "position", strike_spot, 0.15).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_showcase_tween.tween_callback(func() -> void:
		_tactical_grid.set_tactical_state([stand_cell], [], aoe_cells, hit_cells, teams[0], teams[1])
		_play_weapon_swing_sfx(actor_idx)
		st.play_strike(dir, 0.22, create_tween(), effect, true)
		if actor_idx == 1 and _vfx != null:
			_vfx.spawn_low_ice_crystals(strike_spot, target_pos, 2)
	)
	_showcase_tween.tween_interval(0.11)
	# Beat A: Defender parries first blade edge in `guard_brace` with ringing steel sparks!
	_showcase_tween.tween_callback(func() -> void:
		_apply_asymmetric_hitstop(actor_idx, [tid], 0.056, false)
		if _wuxia_audio != null:
			_wuxia_audio.play_cue("parry_clang", 0.6)
		if _vfx != null:
			_vfx.spawn_clash_sparks(target_pos + Vector3(0, 0.90, 0), Color("#fff2a6"), 1.0, dir)
			_vfx.directional_camera_punch(dir, 0.055, -0.06, 0.16)
		if _standees.has(tid):
			_standees[tid].play_parry_block(dir, create_tween())
		_add_pop(target_pos + Vector3(-0.20, 1.15, 0), "拆招!", Color("#ffe89c"))
	)
	_showcase_tween.tween_interval(0.13)
	# Beat B: Follow-up thrust slips past the guard!
	_showcase_tween.tween_callback(func() -> void:
		_apply_asymmetric_hitstop(actor_idx, [tid], 0.068, false)
		_apply_showcase_hp_damage(tid, dmg)
		if _wuxia_audio != null:
			_wuxia_audio.play_cue("flesh_hit", 0.6)
		if _realism != null:
			_realism.trigger_qi_gust(target_pos, 2.0, 0.65, dir)
		if _vfx != null:
			_vfx.spawn_clash_sparks(target_pos + Vector3(0, 0.84, 0), accent, 1.02, dir)
			_vfx.directional_camera_punch(dir, 0.088, -0.12, 0.24)
		if _standees.has(tid):
			_standees[tid].play_hit(dir, 10, create_tween())
		_add_pop(target_pos + Vector3(0.16, 1.32, 0), "−%d" % dmg, accent.lightened(0.22))
		if effect == "heal":
			var heal_idx := 0 if actor_idx == 0 else 1
			if _standees.has(heal_idx):
				_standees[heal_idx].play_heal_aura(create_tween())
			_add_pop(_actors[heal_idx].position + Vector3(0, 1.32, 0), "+3 回气", HEAL_INK)
	)
	_showcase_tween.tween_interval(0.28)
	_tween_return_sprint(st, actor_node, home_pos, dir, 0.22, false)


# ==============================================================================
# LIVE 2V2 HEX COMBAT: TACTICAL HEX HIGHLIGHTS + ACTION-COUPLED 2D VFX
# ==============================================================================
func _spawn_3d_move_spectacle(actor_idx: int, co_idx: int, target_indices: Array[int], effect: String, _accent: Color) -> void:
	if _vfx == null or actor_idx < 0 or actor_idx >= _actors.size():
		return
	var origin := _actors[actor_idx].position
	var unit_id := str(_battle.units[actor_idx].get("id", "")) if _battle != null and actor_idx < _battle.units.size() else ""
	var targets_3d: Array[Vector3] = []
	for tid in target_indices:
		if tid >= 0 and tid < _actors.size():
			targets_3d.append(_actors[tid].position)
	if targets_3d.is_empty():
		var fallback_dx := -1.8 if actor_idx >= 2 else 1.8
		targets_3d.append(origin + Vector3(fallback_dx, 0, 0))
	var primary_3d := targets_3d[0]

	if unit_id in ["jinjiang_archer", "ch2_chengdu_archer"]:
		_vfx.spawn_arrow_flight(origin, primary_3d, Color("#ffe6a3"))
		return
	if unit_id in ["jiangnan_duelist", "xihu_flute_scholar", "ch2_xie_qingqiu", "ch2_altar_guard", "canglan_ke", "pei_qingci", "hua_qianluo", "shen_qiushui"]:
		_vfx.spawn_sword_wave_arc(origin, primary_3d, Color("#7ef4ff"))
		return

	if actor_idx == 2 or unit_id == "staff_disciple":
		if effect == "uppercut":
			_vfx.spawn_heavy_crush(primary_3d, STAFF_INK, 0.95)
		else:
			_vfx.spawn_compact_ground_crack(primary_3d, 1.0)
		_vfx.spawn_clash_sparks(primary_3d + Vector3(0, 0.80, 0), STAFF_INK, 0.90)
		return

	if actor_idx == 3 or unit_id == "blade_disciple":
		if effect == "lunge":
			_vfx.spawn_pierce_lance(origin, primary_3d, BLADE_INK, 0.95)
		if effect in ["flurry", "lunge"]:
			_vfx.spawn_cross_rend(primary_3d, BLADE_INK, 0.88)
		_vfx.spawn_clash_sparks(primary_3d + Vector3(0, 0.86, 0), BLADE_INK, 0.88)
		return

	if unit_id in ["chuxi", "fellow_chuxi"]:
		if effect in ["finisher_aoe", "frost_blossom", "heal"]:
			_vfx.spawn_qi_shockwave_ring(origin, LOTUS_CYAN_INK, 2.3, 0.45)
			_vfx.spawn_clash_sparks(primary_3d + Vector3(0, 0.85, 0), LOTUS_PINK_INK, 1.05)
		else:
			_vfx.spawn_sword_wave_arc(origin, primary_3d, LOTUS_CYAN_INK, 0.24)
			_vfx.spawn_clash_sparks(primary_3d + Vector3(0, 0.82, 0), LOTUS_PINK_INK, 0.88)
		return
	if unit_id in ["hongying", "fellow_hongying"]:
		if effect in ["finisher_aoe", "lunge", "flurry"]:
			_vfx.spawn_cross_rend(primary_3d, CRIMSON_RED_INK, 1.05)
			_vfx.spawn_qi_shockwave_ring(primary_3d, GINKGO_GOLD_INK, 2.1, 0.40)
		elif effect in ["pierce", "windup_strike_b"]:
			_vfx.spawn_pierce_lance(origin, primary_3d, CRIMSON_RED_INK, 1.05)
			_vfx.spawn_clash_sparks(primary_3d + Vector3(0, 0.88, 0), GINKGO_GOLD_INK, 1.05)
		else:
			_vfx.spawn_clash_sparks(primary_3d + Vector3(0, 0.86, 0), CRIMSON_RED_INK, 0.96)
			_vfx.spawn_clash_sparks(primary_3d + Vector3(0, 0.96, 0), GINKGO_GOLD_INK, 0.88)
		return
	if actor_idx == 1 or unit_id == "tinglan":
		if effect == "frost_blossom":
			_vfx.trigger_sword_domain(primary_3d, FROST_INK, 0.85, 0.72)
			_vfx.spawn_command_swords_2d(origin, targets_3d, FROST_INK, 6, Color("#ffffff"), 0.22)
		else:
			_vfx.spawn_low_ice_crystals(origin, primary_3d, 2)
			_vfx.spawn_clash_sparks(primary_3d + Vector3(0, 0.86, 0), FROST_INK, 0.85)
		return

	match effect:
		"pierce", "lunge":
			_vfx.spawn_pierce_lance(origin, primary_3d, Color("#7de8ff") if effect == "pierce" else LUNGE_INK, 0.95)
			_vfx.spawn_clash_sparks(primary_3d + Vector3(0, 0.88, 0), Color("#9ef4ff"), 0.90)
		"flurry":
			_vfx.spawn_cross_rend(primary_3d, FLURRY_ALLY_INK, 0.85)
		"thunder_fall":
			_vfx.trigger_sword_domain(primary_3d, THUNDER_INK, 0.85, 0.72)
			_vfx.spawn_sky_pillar(primary_3d, THUNDER_INK, true, 0.48)
		"myriad_swords":
			_vfx.trigger_sword_domain(origin.lerp(primary_3d, 0.5), MYRIAD_INK, 0.90, 0.72)
			_vfx.spawn_command_swords_2d(origin, targets_3d, MYRIAD_INK, 7, Color("#5ef0c8"), 0.22)
		"dual_taiji":
			_vfx.trigger_sword_domain(origin.lerp(primary_3d, 0.5), TAIJI_INK, 0.95, 0.70)
			_vfx.spawn_command_swords_2d(origin, targets_3d, MYRIAD_INK, 6, FROST_INK, 0.22)
			if co_idx >= 0 and co_idx < _actors.size():
				_vfx.spawn_command_swords_2d(_actors[co_idx].position, targets_3d, FROST_INK, 5, TAIJI_INK, 0.22)
		_:
			_vfx.spawn_clash_sparks(primary_3d + Vector3(0, 0.88, 0), Color("#9ef0d8"), 0.85)


func set_live_battle(active: bool, deployment_pose: Dictionary = {}) -> void:
	if active and (_showcase_active or _auto_showcase):
		stop_showcase()
	if _painted_plate_mode:
		super.set_live_battle(active, {})
		_apply_camera_rig()
		_sync_painted_plate_transform()
		call_deferred("_sync_painted_plate_transform")
		if active and not deployment_pose.is_empty():
			call_deferred("emit_signal", "battle_entrance_finished")
	else:
		super.set_live_battle(active, deployment_pose)
	if _grid != null:
		_grid.visible = not use_hd2d_standees
	if _tactical_grid != null:
		_tactical_grid.visible = use_hd2d_standees
		_sync_resting_hex_grid(0)


func _build_other_fighter(figure: Node3D, index: int, side: Color) -> void:
	var unit: Dictionary = _battle.units[index]
	var id: String = str(unit.get("id", ""))
	if id in ["staff_disciple", "blade_disciple"]:
		var is_staff := id == "staff_disciple"
		var rival := BridgeBandit.new(is_staff)
		rival.name = "CourtyardStaffDisciple" if is_staff else "CourtyardBladeDisciple"
		rival.planted_staff = is_staff
		figure.set_meta("tag_height", 1.48 if is_staff else 1.44)
		figure.add_child(rival)
		_human_rivals[index] = rival
		return
	super._build_other_fighter(figure, index, side)


func _face(actor: Node3D, direction: Vector3) -> void:
	super._face(actor, direction)
	var index := _actors.find(actor)
	if index >= 0 and _standees.has(index):
		_standees[index].set_facing_world(direction)


func show_review(frame: Dictionary) -> void:
	super.show_review(frame)
	if frame.is_empty() or not use_hd2d_standees:
		return
	# The parent restores actor transforms, but a fallen card keeps its own tilt and tint.
	for index: int in _standees:
		if int(frame.units[index].hp) > 0:
			_standees[index].reset_pose()


func present(battle: Rules, deploying: bool, selected: int, events: Array[Dictionary] = []) -> void:
	if _showcase_active and deploying and events.is_empty():
		return
	super.present(battle, deploying, selected, events)
	if _grid != null and use_hd2d_standees:
		_grid.visible = false
	if use_hd2d_standees and (deploying or events.is_empty()):
		for index: int in _standees:
			_standees[index].reset_pose()
			var unit: Dictionary = battle.units[index]
			_standees[index].set_facing_instant(1.0 if int(unit.team) == 0 else -1.0)
		if _tactical_grid != null:
			var sel := selected if selected >= 0 else 0
			var deploy_gold: Array[Vector2i] = []
			if deploying:
				for r in battle.board_size.y:
					for c in battle.board_size.x:
						var cell := Vector2i(c, r)
						if battle.can_deploy(cell) and cell != battle.units[sel].cell:
							deploy_gold.append(cell)
			var teams := _ally_and_enemy_cells()
			_tactical_grid.set_tactical_state([battle.units[sel].cell], deploy_gold, [], [], teams[0], teams[1])


func _has_grounded_step(index: int) -> bool:
	if use_hd2d_standees and _standees.has(index):
		return true
	return _human_rivals.has(index) or super._has_grounded_step(index)


func _animate_step(index: int, duration: float, pace: Tween, lead: float, destination: Vector3) -> void:
	if _tactical_grid != null and use_hd2d_standees:
		var from_c := _tactical_grid.world_to_nearest_cell(_actors[index].position)
		var to_c := _tactical_grid.world_to_nearest_cell(destination)
		var teams := _ally_and_enemy_cells()
		_tactical_grid.set_tactical_state([from_c], [to_c], [], [], teams[0], teams[1])
		pace.tween_callback(func() -> void:
			if _tactical_grid != null:
				var t2 := _ally_and_enemy_cells()
				_tactical_grid.set_tactical_state([to_c], [], [], [], t2[0], t2[1])
		).set_delay(maxf(0.05, duration * 0.7))
	if use_hd2d_standees and _standees.has(index):
		if _wuxia_audio != null:
			_wuxia_audio.play_cue("step_stone")
		_standees[index].set_facing_world(destination - _actors[index].position)
		_standees[index].play_step(duration, pace, lead)
		return
	if _human_rivals.has(index):
		_human_rivals[index].step(duration, pace, lead)
		return
	super._animate_step(index, duration, pace, lead, destination)


func _brace_for_attack(lead: Dictionary) -> void:
	var idx := int(lead.get("index", -1))
	if _tactical_grid != null and use_hd2d_standees and idx >= 0:
		var from_c: Vector2i = lead.get("from", _battle.units[idx].cell)
		var to_c: Vector2i = lead.get("to", from_c)
		var fid := str(lead.get("form_id", ""))
		var eff := str(lead.get("effect", "strike"))
		var fp := _tactical_grid.compute_move_tactical_footprint(from_c, [to_c], eff, fid)
		var aoe_c: Array[Vector2i] = []
		for c: Vector2i in fp["aoe"]:
			aoe_c.append(c)
		if lead.has("sweep_cells"):
			for sc: Vector2i in lead.sweep_cells:
				if sc not in aoe_c:
					aoe_c.append(sc)
		var teams := _ally_and_enemy_cells()
		_tactical_grid.set_tactical_state([from_c], [], aoe_c, [to_c], teams[0], teams[1])
	if use_hd2d_standees and _standees.has(idx):
		_standees[idx].set_facing_world(_world_position(lead.to) - _world_position(lead.from))
		_standees[idx].play_windup(EXCHANGE_WINDUP, _presentation_tween())
		return
	super._brace_for_attack(lead)


func _strike(event: Dictionary) -> void:
	var idx: int = int(event.get("index", -1))
	var effect := str(event.get("effect", "strike"))
	var target_idx := int(event.get("target", -1))
	var t_indices: Array[int] = []
	if target_idx >= 0:
		t_indices.append(target_idx)
	if event.has("sweep_cells"):
		t_indices.clear()
		for sc: Vector2i in event.sweep_cells:
			var uid := _battle.unit_at(sc)
			if uid >= 0:
				t_indices.append(uid)
		if t_indices.is_empty() and target_idx >= 0:
			t_indices.append(target_idx)

	# Highlight acting fighter's Emerald-Green Hex + Dark-Crimson AoE Honeycomb!
	if _tactical_grid != null and use_hd2d_standees and idx >= 0:
		var from_c: Vector2i = event.get("from", _battle.units[idx].cell)
		var to_c: Vector2i = event.get("to", from_c)
		var fid_h := str(event.get("form_id", ""))
		var t_cells: Array[Vector2i] = [to_c]
		if event.has("sweep_cells"):
			for sc2: Vector2i in event.sweep_cells:
				if sc2 not in t_cells:
					t_cells.append(sc2)
		var fp2 := _tactical_grid.compute_move_tactical_footprint(from_c, t_cells, effect, fid_h)
		var aoe2: Array[Vector2i] = []
		for ac2: Vector2i in fp2["aoe"]:
			aoe2.append(ac2)
		for tc2 in t_cells:
			if tc2 not in aoe2:
				aoe2.append(tc2)
		var gold2: Array[Vector2i] = []
		if event.has("push"):
			var sh: Dictionary = event.push
			if int(sh.get("steps", 0)) > 0:
				gold2.append(sh.landing)
		var act2: Array[Vector2i] = [from_c]
		if effect == "dual_taiji" and _battle.units.size() > 1 and int(_battle.units[1].hp) > 0:
			act2.append(_battle.units[1].cell)
		var teams2 := _ally_and_enemy_cells()
		_tactical_grid.set_tactical_state(act2, gold2, aoe2, t_cells, teams2[0], teams2[1])

	var is_ally := int(_battle.units[idx].team) == 0
	var unit_id := str(_battle.units[idx].get("id", ""))
	if event.has("form"):
		var fid := str(event.get("form_id", ""))
		live_combat_move_cast.emit(idx, fid, FormationReview.attack_name(event))
		var co := 1 if effect == "dual_taiji" else -1
		_spawn_3d_move_spectacle(idx, co, t_indices, effect, FORM_LIGHT if is_ally else HIT_INK)
		if _vfx != null:
			var actor_name := str(_battle.units[idx].name)
			var is_ult := effect in ["thunder_fall", "myriad_swords", "frost_blossom", "dual_taiji"]
			var badge := "【蜀山绝学】" if is_ult else "【蜀山剑诀】"
			var banner_col := MYRIAD_INK if is_ult else Color("#7ef0d4")
			if unit_id in ["chuxi", "fellow_chuxi"]:
				badge = "【西湖清韵】" if is_ult or effect == "finisher_aoe" else "【听雨点澜】"
				banner_col = LOTUS_CYAN_INK
			elif unit_id in ["hongying", "fellow_hongying"]:
				badge = "【炽凰裂阵】" if is_ult or effect == "finisher_aoe" else "【赤卫烈锋】"
				banner_col = CRIMSON_RED_INK
			elif unit_id == "tinglan":
				badge = "【冰魄绝学】" if is_ult else "【寒霜剑诀】"
				banner_col = FROST_INK
			elif unit_id == "staff_disciple":
				badge = "【青崖重棍】"
				banner_col = STAFF_INK
			elif unit_id == "blade_disciple":
				badge = "【松门快刀】"
				banner_col = BLADE_INK
			if not _is_modern_wuxia_hud_active():
				_vfx.show_cutin(badge, "%s · %s" % [actor_name, FormationReview.attack_name(event)], "", banner_col, 0.78 if is_ult else 0.52)
			if is_ult:
				_vfx.pulse_camera(0.09, -0.18, 0.34)
	else:
		_spawn_3d_move_spectacle(idx, -1, t_indices, effect, FORM_LIGHT if is_ally else HIT_INK)

	if use_hd2d_standees and _standees.has(idx):
		var dir := (_world_position(event.to) - _world_position(event.from)).normalized()
		_face(_actors[idx], dir)
		var is_ranged_u := unit_id in ["jinjiang_archer", "ch2_chengdu_archer", "xihu_flute_scholar", "hangzhou_musician"]
		var is_melee_dash := (
			not is_ranged_u
			and effect not in ["pierce", "thunder_fall", "myriad_swords", "frost_blossom", "dual_taiji"]
			and event.has("from") and event.has("to")
			and _battle.distance(event.from, event.to) <= 1
			and idx >= 0 and idx < _actors.size() and is_instance_valid(_actors[idx])
		)
		if is_melee_dash:
			var from_w := _world_position(event.from)
			var to_w := _world_position(event.to)
			var dash_pos := _safe_melee_strike_spot(from_w.lerp(to_w, 0.62), to_w, 0.74)
			var dash_tw := _presentation_tween()
			if _vfx != null:
				_vfx.spawn_boot_dust(from_w, 1.0 if dir.x >= 0.0 else -1.0, Color("#dcd2be"), 0.85)
			if bool(event.get("backstab", false)) or bool(event.get("flurry_followup", false)) or effect in ["lunge", "finisher_aoe"]:
				_standees[idx].start_afterimage_trail(2, 0.036, FORM_LIGHT if is_ally else HIT_INK)
			dash_tw.tween_property(_actors[idx], "position", dash_pos, 0.085).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
			dash_tw.tween_interval(0.14)
			dash_tw.tween_property(_actors[idx], "position", _world_position(_battle.units[idx].cell), 0.13).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_standees[idx].play_strike(dir, PUSH_CONTACT, _presentation_tween(), effect, true)
		return
	if _human_rivals.has(idx):
		_human_rivals[idx].strike(0.28, _presentation_tween())
		return
	super._strike(event)


func _is_modern_wuxia_hud_active() -> bool:
	var p: Node = get_parent()
	while p != null:
		var wh := p.find_child("WuxiaBattleHud", true, false) as Control
		if wh != null and wh.visible:
			return true
		p = p.get_parent()
	return false


func _show_contact_plaque(_event: Dictionary) -> bool:
	return not use_hd2d_standees


func _draw_damage_number(canvas: Control, contact: Vector2, elapsed: float, damage: int, ink: Color) -> void:
	if not use_hd2d_standees:
		super._draw_damage_number(canvas, contact, elapsed, damage, ink)


func _draw_exchange_readout(canvas: Control) -> void:
	if not use_hd2d_standees and not _is_modern_wuxia_hud_active():
		super._draw_exchange_readout(canvas)


func _finish_staged_beat() -> void:
	super._finish_staged_beat()


func set_playback_rate(rate: float) -> void:
	super.set_playback_rate(rate)
	if _showcase_tween != null and _showcase_tween.is_valid() and not _playback_paused and not _holding_impact and _hitstop_remaining <= 0.0 and _slowmo_remaining <= 0.0:
		_showcase_tween.set_speed_scale(_playback_rate)
	if _tactical_grid != null and use_hd2d_standees:
		_sync_resting_hex_grid(0)


func snap_actor_to_cell(index: int, cell: Vector2i) -> void:
	if index >= 0 and index < _actors.size() and is_instance_valid(_actors[index]):
		_actors[index].position = _world_position(cell)
	if use_hd2d_standees and _standees.has(index) and is_instance_valid(_standees[index]):
		_standees[index].reset_pose()
	_update_tags()
	if is_instance_valid(_strike_layer):
		_strike_layer.queue_redraw()


func _land_staged_attack(attack: Array[Dictionary]) -> void:
	super._land_staged_attack(attack)
	var changed := false
	for hit: Dictionary in attack:
		if hit.has("healed"):
			var h: Dictionary = hit.healed
			var patient_idx := int(h.get("index", -1))
			var amt := int(h.get("amount", 0))
			if patient_idx >= 0 and patient_idx < _visible_health.size():
				if amt > 0:
					_visible_health[patient_idx] = mini(int(_battle.units[patient_idx].max_hp), _visible_health[patient_idx] + amt)
					changed = true
				if use_hd2d_standees and _standees.has(patient_idx):
					_standees[patient_idx].play_heal_aura(_presentation_tween())
	if changed:
		_update_tags()
		_strike_layer.queue_redraw()


func _play_hit_reaction(hit: Dictionary, remaining: int) -> void:
	var idx := int(hit.get("target", -1))
	if use_hd2d_standees and _standees.has(idx):
		var shove: Dictionary = hit.get("push", {})
		var pushed := int(shove.get("steps", 0)) > 0
		var guarded := _absorbed_damage(hit) > 0
		var is_parried := bool(hit.get("parried", false))
		var is_backstab := bool(hit.get("backstab", false))
		var impact_dir := (_world_position(hit.to) - _world_position(hit.from)).normalized()
		var eff := str(hit.get("effect", ""))
		var target_pos := _actors[idx].position

		if _realism != null:
			_realism.trigger_qi_gust(target_pos, 2.6, 1.0 if is_backstab else 0.75, impact_dir, eff in ["myriad_swords", "dual_taiji", "thunder_fall"])
			if eff == "frost_blossom":
				_realism.spawn_battle_scar(target_pos, "frost")
				_tactical_grid.set_terrain_hazard(hit.to, "frost", 16.0)
			elif eff == "thunder_fall":
				_realism.spawn_battle_scar(target_pos, "scorch")
				_tactical_grid.set_terrain_hazard(hit.to, "thunder", 16.0)
			elif eff == "myriad_swords" or eff == "pierce":
				_realism.spawn_battle_scar(target_pos + impact_dir * 0.25, "sword")
			elif pushed or (int(hit.get("index", -1)) == 2 and eff == "uppercut"):
				_realism.spawn_battle_scar(target_pos, "crater")

		if hit.damage <= 0 and not pushed:
			if guarded or is_parried:
				if _wuxia_audio != null:
					_wuxia_audio.play_cue("parry_clang", 0.5)
				_standees[idx].play_parry_block(impact_dir, _presentation_tween())
			return

		var actor := _actors[idx]
		var falls := remaining == 0 and not _keep_defeated_fighter(idx)
		var form_lbl_pop := str(hit.get("form_label", ""))
		var is_tactical_crash := ("借刀误伤" in form_lbl_pop) or ("撞人破背" in form_lbl_pop) or ("撞壁破背" in form_lbl_pop) or ("撞阵破背" in form_lbl_pop) or ("撞碑引雷" in form_lbl_pop)
		if _live_battle and not bool(_battle.units[idx].get("cargo", false)):
			var pop_offset := Vector3(0.16 if is_backstab else 0.0, 1.32, 0.0)
			if "借刀误伤" in form_lbl_pop:
				_add_pop(target_pos + pop_offset, "借刀! −%d" % int(hit.damage), Color("#ff8a54"), 0.0, true, "break")
			elif ("撞人破背" in form_lbl_pop) or ("撞壁破背" in form_lbl_pop) or ("撞阵破背" in form_lbl_pop) or ("撞碑引雷" in form_lbl_pop):
				_add_pop(target_pos + pop_offset, "撞破背! −%d" % int(hit.damage), Color("#ffbe5c"), 0.0, true, "break")
			elif ("破招" in form_lbl_pop) or ("破相" in form_lbl_pop) or ("碎" in form_lbl_pop) or ("震散锁格" in form_lbl_pop):
				_add_pop(target_pos + pop_offset, "破势! −%d" % int(hit.damage), Color("#ffe680"), 0.0, true, "break")
			elif is_backstab or ("背袭" in form_lbl_pop):
				_add_pop(target_pos + pop_offset, "背袭! −%d" % int(hit.damage), Color("#ffdf7a"), 0.0, true, "crit")
			elif bool(hit.get("flank_followup", false)) or ("合璧" in form_lbl_pop) or ("夹击" in form_lbl_pop):
				var duet_pop := form_lbl_pop.replace("！", "").strip_edges() if "合璧" in form_lbl_pop else "夹击"
				_add_pop(target_pos + Vector3(-0.18, 1.46, 0.0), "%s! −%d" % [duet_pop, int(hit.damage)], Color("#ffd268"), 0.06, true, "flank")
			elif "同门护翼" in form_lbl_pop:
				_add_pop(target_pos + Vector3(0.14, 1.42, 0.0), "护翼反刺! −%d" % int(hit.damage), Color("#7ef2d4"), 0.04, true, "flank")
			elif is_parried or guarded:
				_add_pop(target_pos + pop_offset, "招架 −%d" % int(hit.damage), Color("#8ef5d8"), 0.0, false, "parry")
			elif int(hit.damage) > 0:
				var is_tgt_enemy := int(_battle.units[idx].get("team", 1)) == 1
				var n_col := Color("#fff3cf") if is_tgt_enemy else Color("#ff9884")
				_add_pop(target_pos + pop_offset, "−%d" % int(hit.damage), n_col, 0.0, int(hit.damage) >= 6)
			if remaining == 0 and int(_battle.units[idx].get("team", 1)) == 1:
				_add_pop(target_pos + Vector3(0.0, 1.62, 0.0), "击破!", Color("#ffcf6e"), 0.10, true, "crit")
		var reaction := _presentation_tween().set_parallel(true)
		if pushed:
			var landing := _world_position(shove.landing)
			_face(actor, actor.position - landing)
			if _wuxia_audio != null:
				_wuxia_audio.play_cue("skid_stone", 0.2)
			if _vfx != null:
				_vfx.spawn_boot_dust(actor.position, -_standees[idx].facing_sign(), Color("#dcd2be"), 0.95)
			reaction.tween_property(actor, "position", landing, PUSH_TRAVEL).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

		var attacker_idx := int(hit.get("index", -1))
		var is_staff_attacker := (attacker_idx == 2)
		if hit.damage > 0 or pushed:
			var from_pos := _world_position(hit.from)
			var live_col := FROST_INK if eff == "frost_blossom" else (THUNDER_INK if eff == "thunder_fall" else (UPPERCUT_INK if is_backstab or pushed else Color("#86f2d8")))
			var live_dec := "lotus_frost" if eff == "frost_blossom" else ("scorch_ember" if eff == "thunder_fall" else ("impact_crater" if pushed or is_staff_attacker else "sword_slash"))
			_emit_century_park_clash_fx(from_pos, target_pos, live_col, live_col.lightened(0.25), live_dec, -26.0 if is_staff_attacker else 22.0, is_backstab or pushed)
		if is_parried and remaining > 0 and not pushed:
			_apply_asymmetric_hitstop(attacker_idx, [idx], 0.058, false)
			if _wuxia_audio != null:
				_wuxia_audio.play_cue("parry_clang", 0.7)
			if _vfx != null:
				_vfx.spawn_clash_sparks(target_pos + Vector3(0, 0.90, 0), Color("#fff2a6"), 1.05, impact_dir)
				_vfx.directional_camera_punch(impact_dir, 0.065, -0.07, 0.18)
			_standees[idx].play_parry_block(impact_dir, reaction)
		elif is_tactical_crash and remaining > 0:
			_apply_asymmetric_hitstop(attacker_idx, [idx], 0.092, true)
			if _wuxia_audio != null:
				_wuxia_audio.play_cue("shield_break", 0.9)
				_wuxia_audio.play_cue("heavy_staff_slam", 0.4)
			if _vfx != null:
				_vfx.spawn_clash_sparks(target_pos + Vector3(0, 0.85, 0), Color("#ffbe5c"), 1.15, impact_dir, true)
				_vfx.directional_camera_punch(impact_dir, 0.135, -0.17, 0.30)
			_standees[idx].play_backstab_hit(impact_dir, remaining, reaction)
		elif is_backstab and remaining > 0:
			_apply_asymmetric_hitstop(attacker_idx, [idx], 0.088, true)
			if _wuxia_audio != null:
				_wuxia_audio.play_cue("backstab_crit", 0.8)
			if _vfx != null:
				_vfx.directional_camera_punch(impact_dir, 0.125, -0.16, 0.30)
			_pulse_cinematic_camera(target_pos, 0.86, 0.30)
			_standees[idx].play_backstab_hit(impact_dir, remaining, reaction)
		elif eff in ["uppercut", "interrupt"] and remaining > 0 and not pushed:
			_apply_asymmetric_hitstop(attacker_idx, [idx], 0.102 if is_staff_attacker else 0.074, true)
			if _wuxia_audio != null:
				_wuxia_audio.play_cue("heavy_staff_slam" if is_staff_attacker else "flesh_hit", 0.8)
			if _vfx != null:
				_vfx.directional_camera_punch(Vector3(impact_dir.x * 0.4, -0.9 if is_staff_attacker else 0.9, 0.0), 0.135 if is_staff_attacker else 0.102, -0.17, 0.32)
			_standees[idx].play_airborne_hit(impact_dir, 0.60, reaction)
		else:
			_apply_asymmetric_hitstop(attacker_idx, [idx], 0.085 if is_staff_attacker else 0.064, is_staff_attacker or pushed)
			if _wuxia_audio != null:
				_wuxia_audio.play_cue("heavy_staff_slam" if is_staff_attacker else "flesh_hit", 0.6)
			if _vfx != null:
				_vfx.directional_camera_punch(impact_dir, 0.112 if is_staff_attacker else 0.082, -0.12, 0.24)
			_standees[idx].play_hit(impact_dir, remaining, reaction)

		_sync_unit_facings_on_grid()
		if falls:
			_pulse_cinematic_camera(target_pos, 0.84, 0.45)
			if show_push_landings and pushed:
				reaction.tween_interval(PUSH_TRAVEL)
			reaction.chain().tween_callback(actor.hide)
		return
	if use_hd2d_standees and idx >= 0 and _battle != null and idx < _battle.units.size() and bool(_battle.units[idx].get("cargo", false)):
		if remaining <= 0 and idx < _actors.size() and is_instance_valid(_actors[idx]):
			var bname := str(_battle.units[idx].get("name", "障碍"))
			_add_pop(_actors[idx].position + Vector3(0.0, 1.15, 0.0), "%s已破!" % bname, Color("#ffe082"), 0.0, true, "break")
			if _vfx != null and is_inside_tree():
				var deb_col := Color("#e8eef0") if _barricade_prop_style == "marble_balustrade" else Color("#d89a56")
				_vfx.spawn_clash_sparks(_actors[idx].position + Vector3(0.0, 0.48, 0.0), deb_col, 1.05, Vector3.UP, true)
				_vfx.spawn_qi_shockwave_ring(_actors[idx].position, deb_col, 1.38, 0.34)
	super._play_hit_reaction(hit, remaining)


func _draw_gate_break(canvas: Control) -> void:
	if use_hd2d_standees:
		return
	super._draw_gate_break(canvas)


func _basic_attack_origin(hit: Dictionary) -> Vector2:
	if use_hd2d_standees and _standees.has(int(hit.get("index", -1))):
		return _project_cell(hit.from, 0.90)
	return super._basic_attack_origin(hit)


func _draw_jiang_blade(canvas: Control, elapsed: float, effect: String) -> void:
	if use_hd2d_standees:
		return
	super._draw_jiang_blade(canvas, elapsed, effect)


func _sample_blade_trail(at_contact := false) -> void:
	if use_hd2d_standees:
		return
	super._sample_blade_trail(at_contact)


func _draw_stage(canvas: Control) -> void:
	if not (_showcase_active and not _live_battle and use_hd2d_standees and _drag_index < 0):
		super._draw_stage(canvas)

	# Cinematic Wuxia Finisher / Ultimate Focus Framing Vignette!
	if _vignette_alpha > 0.01:
		var vr := Rect2(Vector2.ZERO, size)
		var border_col := Color(0.03, 0.05, 0.06, _vignette_alpha)
		canvas.draw_rect(Rect2(0.0, 0.0, vr.size.x, 32.0), border_col)
		canvas.draw_rect(Rect2(0.0, vr.size.y - 32.0, vr.size.x, 32.0), border_col)
		canvas.draw_rect(Rect2(0.0, 32.0, 36.0, vr.size.y - 64.0), border_col * Color(1, 1, 1, 0.72))
		canvas.draw_rect(Rect2(vr.size.x - 36.0, 32.0, 36.0, vr.size.y - 64.0), border_col * Color(1, 1, 1, 0.72))

	if use_hd2d_standees and _battle != null and _camera != null:
		_update_tags()
		# 1. 《侠客风云传》-style grounded slim HP + Delayed White Drain + Qi bars right under each fighter's boots!
		for i in _actors.size():
			if not _actors[i].visible:
				continue
			var u: Dictionary = _battle.units[i]
			var raw_hp := float(display_health(i))
			if raw_hp <= 0.0:
				continue
			var max_hp_f := maxf(1.0, float(u.max_hp))
			if not _live_battle and _showcase_active and _showcase_hp_loss.has(i):
				raw_hp = maxf(max_hp_f * 0.16, raw_hp - float(_showcase_hp_loss[i]))
			var is_cargo := bool(u.get("cargo", false))
			# Project exact live grounded boot center (post-tween!) & place slim HP/Qi bar cleanly BELOW boots;
			# if a closer front-row fighter's body occludes this foot zone, dock sleekly under `_tags[i]` so NO bar ever cuts across another fighter's face/waist!
			var self_gp: Vector3 = _standees[i].card_anchor().global_position if _standees.has(i) else _actors[i].global_position
			var foot_screen := _unproject_to_stage(Vector3(self_gp.x, 0.0, self_gp.z))
			var shake_t := float(_hp_bar_shake.get(i, 0.0))
			var shake_dx := sin(shake_t * 210.0) * 4.2 * clampf(shake_t / 0.16, 0.0, 1.0) if shake_t > 0.0 else 0.0
			var bar_w := 38.0 if is_cargo else 48.0
			var bar_h := 5.0
			var bx := foot_screen.x - bar_w * 0.5 + shake_dx
			var by := foot_screen.y + 11.0
			var occluded_by_front := false
			for j in _actors.size():
				if j == i or not _actors[j].visible or int(display_health(j)) <= 0:
					continue
				var oth_gp: Vector3 = _standees[j].card_anchor().global_position if _standees.has(j) else _actors[j].global_position
				var other_foot := _unproject_to_stage(Vector3(oth_gp.x, 0.0, oth_gp.z))
				var other_h_px := 54.0 if bool(_battle.units[j].get("cargo", false)) else 118.0
				if other_foot.y > foot_screen.y + 8.0 and absf(other_foot.x - foot_screen.x) < 46.0 and by > other_foot.y - other_h_px and by < other_foot.y + 14.0:
					occluded_by_front = true
					break
			if occluded_by_front and i < _tags.size() and _tags[i].visible:
				var tag_ctrl := _tags[i]
				var tag_cx := tag_ctrl.position.x + maxf(56.0, tag_ctrl.size.x) * 0.5
				var tag_bot := tag_ctrl.position.y + maxf(20.0, tag_ctrl.size.y)
				bx = tag_cx - bar_w * 0.5 + shake_dx
				by = tag_bot + 1.0
			canvas.draw_rect(Rect2(bx - 1.5, by - 1.5, bar_w + 3.0, bar_h + (3.0 if is_cargo else 6.0)), Color(0.04, 0.06, 0.06, 0.92))
			var hp_ratio := clampf(raw_hp / max_hp_f, 0.0, 1.0)
			var trail_ratio := clampf(float(_hp_trail_ratio.get(i, hp_ratio)), hp_ratio, 1.0)
			var hp_col := Color("#e0b858") if is_cargo else (Color("#4ce83e") if int(u.team) == 0 else Color("#eb3b3b"))
			canvas.draw_rect(Rect2(bx, by, bar_w, bar_h), Color(0.18, 0.12, 0.12, 0.88))
			# Delayed blazing white-gold damage-drain trail (`受击残血白条`)!
			if trail_ratio > hp_ratio + 0.005:
				canvas.draw_rect(Rect2(bx + bar_w * hp_ratio, by, bar_w * (trail_ratio - hp_ratio), bar_h), Color(1.0, 0.96, 0.82, 0.96))
			canvas.draw_rect(Rect2(bx, by, bar_w * hp_ratio, bar_h), hp_col)
			# Crisp top specular highlight on HP bar
			canvas.draw_rect(Rect2(bx, by, bar_w * hp_ratio, 1.4), hp_col.lightened(0.35))
			if not is_cargo:
				var qi_col := Color("#3ca8ff") if int(u.team) == 0 else Color("#d99838")
				canvas.draw_rect(Rect2(bx, by + bar_h + 1.2, bar_w, 2.2), qi_col)

		# 2. Top-Right 《侠客风云传》-style dark-ink & jade-border tactical round / hex-range plaque!
		var font := get_theme_default_font()
		var w_hud := get_node_or_null("WuxiaBattleHud") as Control
		var plaque_txt := ""
		if _live_battle and not live_edge_hud and (w_hud == null or not w_hud.visible):
			plaque_txt = "第 %d 回合" % maxi(1, _battle.tick)
		elif not _live_battle and _active_range_label != "套路战棋 · 六角格演武":
			plaque_txt = _active_range_label
		if not plaque_txt.is_empty():
			var tw := font.get_string_size(plaque_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 28.0
			var visible_w := minf(size.x, get_viewport_rect().size.x - global_position.x)
			var px := maxf(16.0, visible_w - tw - 18.0)
			var py := 12.0
			var pr := Rect2(px, py, tw, 30.0)
			canvas.draw_rect(pr, Color(0.04, 0.07, 0.08, 0.88))
			canvas.draw_rect(pr, Color("#56d8d0"), false, 1.5)
			canvas.draw_line(Vector2(px + 4.0, py + 27.0), Vector2(px + tw - 4.0, py + 27.0), Color("#f2cf78"), 1.5)
			canvas.draw_string(font, Vector2(px + 14.0, py + 21.0), plaque_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#f4f8f5"))

		# 3. Auto-fading Interactive Camera Rig HUD Toast (shows azimuth, pitch & zoom whenever camera moves!)
		if _cam_hud_toast_timer > 0.01:
			var cam_alpha := clampf(_cam_hud_toast_timer / 0.45, 0.0, 1.0)
			var yaw_deg_wrapped := fposmod(rad_to_deg(_cam_cur_yaw) + 180.0, 360.0) - 180.0
			var pitch_deg := rad_to_deg(_cam_cur_pitch)
			var zoom_pct := int(round((_default_cam_size / maxf(0.5, _cam_cur_size)) * 100.0))
			var cam_txt := ""
			if _is_painted_plate_locked():
				if zoom_pct <= 101:
					cam_txt = "画卷视角  缩放 100% · 滚轮放大后可拖动平移  [Backspace复位]"
				else:
					cam_txt = "画卷视角  缩放 %d%% · 拖动平移  [滚轮缩放 / Backspace复位]" % zoom_pct
			else:
				cam_txt = "运镜  环绕 %+d度 · 高低 %d度 · 缩放 %d%%  [Backspace复位]" % [int(round(yaw_deg_wrapped)), int(round(pitch_deg)), zoom_pct]
			var ctw := font.get_string_size(cam_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 22.0
			var vis_w2 := minf(size.x, get_viewport_rect().size.x - global_position.x)
			var cpx := maxf(16.0, vis_w2 - ctw - 18.0)
			var cpy := 48.0
			var cpr := Rect2(cpx, cpy, ctw, 25.0)
			canvas.draw_rect(cpr, Color(0.05, 0.09, 0.09, 0.84 * cam_alpha))
			canvas.draw_rect(cpr, Color(0.58, 0.85, 0.78, 0.85 * cam_alpha), false, 1.0)
			canvas.draw_string(font, Vector2(cpx + 11.0, cpy + 17.0), cam_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.92, 0.98, 0.95, cam_alpha))

	if not _showcase_pops.is_empty():
		var font2 := get_theme_default_font()
		for pop: Dictionary in _showcase_pops:
			var el := float(pop["elapsed"])
			if el < 0.0:
				continue
			var skind := str(pop.get("style_kind", "normal"))
			var is_heavy_pop: bool = bool(pop.get("is_heavy", false)) or skind in ["crit", "break", "water", "flank"]
			var alpha := clampf(1.0 - smoothstep(0.54, 0.90, el), 0.0, 1.0)
			# Spring-overshoot calligraphy stamp scale: 2.15x -> 0.93x -> 1.0x
			var scale_mult := 1.0
			if el < 0.075:
				scale_mult = lerpf(2.15 if is_heavy_pop else 1.58, 0.93, el / 0.075)
			elif el < 0.135:
				scale_mult = lerpf(0.93, 1.0, (el - 0.075) / 0.060)
			var base_fsize := 28 if is_heavy_pop else 23
			var fsize := clampi(int(round(float(base_fsize) * scale_mult)), 16, 58)
			# True ballistic upward launch + hang arc
			var rise_t := minf(1.0, el / 0.36)
			var rise_y := 52.0 * (1.0 - pow(maxf(0.0, 1.0 - rise_t), 2.5)) + el * 10.0
			var tremor_x := sin(el * 195.0) * 3.8 * (1.0 - el / 0.12) if (is_heavy_pop and el < 0.12) else 0.0
			var drift_x := float(pop.get("drift_x", 0.0)) * minf(1.0, el / 0.28) + tremor_x
			var txt := str(pop["text"])
			var str_sz := font2.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize)
			var center_screen := _unproject_to_stage(pop["pos"]) + Vector2(drift_x, -rise_y)
			var draw_pt := Vector2(center_screen.x - str_sz.x * 0.5, center_screen.y)
			var col := Color(pop["color"], alpha)

			# Song-Ink Skewed Calligraphic Impact Seal (`朱砂/玄金/沧浪/银杏/青瓷印底`)
			if is_heavy_pop or skind != "normal":
				var pad_x := (13.0 if is_heavy_pop else 9.0) * scale_mult
				var pad_y := (5.5 if is_heavy_pop else 4.0) * scale_mult
				var bx0 := draw_pt.x - pad_x
				var by0 := draw_pt.y - str_sz.y * 0.78 - pad_y
				var bw := str_sz.x + pad_x * 2.0
				var bh := str_sz.y * 0.92 + pad_y * 2.0
				var skew := 9.0 if is_heavy_pop else 6.0
				var seal_pts := PackedVector2Array([
					Vector2(bx0 + skew, by0),
					Vector2(bx0 + bw + skew, by0),
					Vector2(bx0 + bw - skew, by0 + bh),
					Vector2(bx0 - skew, by0 + bh),
				])
				var fill_c := Color(0.28, 0.04, 0.05, 0.88 * alpha)
				var rim_c := Color(1.0, 0.84, 0.42, 0.94 * alpha)
				if skind == "break":
					fill_c = Color(0.22, 0.13, 0.03, 0.90 * alpha)
					rim_c = Color(1.0, 0.90, 0.48, 0.96 * alpha)
				elif skind == "water":
					fill_c = Color(0.04, 0.16, 0.26, 0.88 * alpha)
					rim_c = Color(0.48, 0.94, 1.0, 0.94 * alpha)
				elif skind == "flank":
					fill_c = Color(0.26, 0.14, 0.04, 0.88 * alpha)
					rim_c = Color(1.0, 0.84, 0.36, 0.94 * alpha)
				elif skind == "parry":
					fill_c = Color(0.05, 0.22, 0.18, 0.86 * alpha)
					rim_c = Color(0.55, 0.96, 0.84, 0.90 * alpha)
				elif skind == "heal":
					fill_c = Color(0.06, 0.24, 0.15, 0.86 * alpha)
					rim_c = Color(0.62, 0.98, 0.72, 0.90 * alpha)
				canvas.draw_colored_polygon(seal_pts, fill_c)
				var border_pts := seal_pts.duplicate()
				border_pts.append(seal_pts[0])
				canvas.draw_polyline(border_pts, rim_c, 2.0 if is_heavy_pop else 1.4)

			canvas.draw_string_outline(font2, draw_pt, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, 7 if is_heavy_pop else 5, Color(0.05, 0.06, 0.07, alpha))
			canvas.draw_string(font2, draw_pt, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, col)


func _draw_form(canvas: Control, hit: Dictionary, elapsed: float, alpha: float, caption_y: float) -> void:
	if hit.get("flurry_followup", false):
		if elapsed >= PUSH_CONTACT:
			var to := _project_cell(hit.to, 0.85) + Vector2(24.0, -20.0)
			var is_ally := int(_battle.units[hit.index].team) == 0
			var ink := Color(FLURRY_ALLY_INK if is_ally else FLURRY_ENEMY_INK, alpha)
			_draw_damage_number(canvas, to, elapsed, int(hit.damage), ink)
		return

	var effect := str(hit.get("effect", "strike"))
	if effect not in ["uppercut", "lunge", "flurry", "heal", "thunder_fall", "myriad_swords", "frost_blossom", "dual_taiji"]:
		super._draw_form(canvas, hit, elapsed, alpha, caption_y)
		return

	var from := _basic_attack_origin(hit)
	var to := _project_cell(hit.to, 0.90)
	var actor: Dictionary = _battle.units[hit.index]
	var is_ally := int(actor.team) == 0
	var copy := "%s · %s" % [actor.short_name, FormationReview.attack_name(hit)]
	var blade := Color(FORM_LIGHT if is_ally else HIT_INK, alpha)

	match effect:
		"uppercut":
			blade = Color(UPPERCUT_INK, alpha)
			if not use_hd2d_standees:
				_draw_uppercut_arc(canvas, from, to, elapsed, blade)
			if elapsed >= PUSH_CONTACT and hit.get("interrupted", false):
				copy += " · 击飞断势"
		"lunge":
			blade = Color(LUNGE_INK, alpha)
			if not use_hd2d_standees:
				_draw_lunge_streaks(canvas, from, to, elapsed, blade)
			if elapsed >= PUSH_CONTACT:
				copy += " · 穿身破阵"
		"flurry":
			blade = Color(FLURRY_ALLY_INK if is_ally else FLURRY_ENEMY_INK, alpha)
			if not use_hd2d_standees:
				_draw_flurry_cross(canvas, from, to, elapsed, blade)
			if elapsed >= PUSH_CONTACT:
				copy += " · 绕背连斩"
		"heal":
			blade = Color(HEAL_INK, alpha)
			if not use_hd2d_standees:
				_draw_slash(canvas, from, to, elapsed, blade)
			if elapsed >= PUSH_CONTACT and hit.has("healed"):
				var h: Dictionary = hit.healed
				var amt := int(h.get("amount", 0))
				_draw_heal_lotus(canvas, int(h.get("index", hit.index)), elapsed, alpha, amt)
				copy += " · %s回气 +%d" % [str(h.get("name", actor.short_name)), amt] if amt > 0 else " · 气血充盈"
		"thunder_fall":
			blade = Color(THUNDER_INK, alpha)
			if elapsed >= PUSH_CONTACT:
				copy += " · 剑引落雷"
		"myriad_swords":
			blade = Color(MYRIAD_INK, alpha)
			if elapsed >= PUSH_CONTACT:
				copy += " · 敕剑齐射"
		"frost_blossom":
			blade = Color(FROST_INK, alpha)
			if elapsed >= PUSH_CONTACT:
				copy += " · 寒剑列阵"
		"dual_taiji":
			blade = Color(TAIJI_INK, alpha)
			if elapsed >= PUSH_CONTACT:
				copy += " · 双剑同敕"

	if elapsed >= PUSH_CONTACT and hit.get("guard_after", false):
		_draw_guard(canvas, hit.index, Color(GUARD_INK, alpha))
	if not _is_modern_wuxia_hud_active() and (not _live_battle or live_attack_captions) and (not show_contact_log or elapsed < PUSH_CONTACT):
		_draw_field_caption(canvas, Vector2(26, caption_y), copy, blade)


func _draw_uppercut_arc(canvas: Control, from: Vector2, to: Vector2, elapsed: float, ink: Color) -> void:
	if elapsed >= PUSH_CONTACT + 0.22:
		return
	var progress := minf(1.0, elapsed / PUSH_CONTACT)
	var trail := PackedVector2Array()
	for i in range(11):
		var t := progress * float(i) / 10.0
		var pt := from.lerp(to, t) + Vector2(0.0, 26.0 - 66.0 * sin(t * PI * 0.85))
		trail.append(pt)
	if trail.size() >= 2:
		canvas.draw_polyline(trail, Color(ink, ink.a * 0.38), 13.0, true)
		canvas.draw_polyline(trail, ink, 4.0, true)


func _draw_lunge_streaks(canvas: Control, from: Vector2, to: Vector2, elapsed: float, ink: Color) -> void:
	if elapsed >= PUSH_CONTACT + 0.18:
		return
	var progress := minf(1.0, elapsed / PUSH_CONTACT)
	var dir := (to - from).normalized()
	var perp := dir.orthogonal()
	for offset: float in [-11.0, 0.0, 11.0]:
		var head := from.lerp(to, progress) + perp * offset
		var tail := from.lerp(head, 0.35 + 0.45 * smoothstep(PUSH_CONTACT, 0.42, elapsed)) + perp * (offset * 0.5)
		var width := 4.2 if offset == 0.0 else 2.0
		canvas.draw_line(tail, head, Color(ink, ink.a * (0.95 if offset == 0.0 else 0.55)), width, true)


func _draw_flurry_cross(canvas: Control, from: Vector2, to: Vector2, elapsed: float, ink: Color) -> void:
	if elapsed >= PUSH_CONTACT + 0.24:
		return
	var p1 := minf(1.0, elapsed / (PUSH_CONTACT * 0.85))
	var p2 := clampf((elapsed - PUSH_CONTACT * 0.35) / (PUSH_CONTACT * 0.85), 0.0, 1.0)
	var slash_len := 36.0
	var a1 := to + Vector2(-slash_len, -slash_len * 0.72)
	var b1 := to + Vector2(slash_len, slash_len * 0.72)
	canvas.draw_line(a1, a1.lerp(b1, p1), ink, 3.4, true)
	if p2 > 0.0:
		var a2 := to + Vector2(slash_len, -slash_len * 0.72)
		var b2 := to + Vector2(-slash_len, slash_len * 0.72)
		canvas.draw_line(a2, a2.lerp(b2, p2), Color("#ffffff", ink.a * 0.92), 3.0, true)
	_draw_slash(canvas, from, to, elapsed, Color(ink, ink.a * 0.55))


func _draw_heal_lotus(canvas: Control, index: int, elapsed: float, alpha: float, amount: int) -> void:
	if index < 0 or index >= _actors.size():
		return
	var at := _actors[index].position
	var lift := clampf((elapsed - PUSH_CONTACT) * 1.4, 0.0, 0.8)
	var radius := 0.48 + lift * 0.22
	var loop := PackedVector2Array()
	for step in range(25):
		var angle := TAU * float(step) / 24.0
		var point := at + Vector3(cos(angle) * radius, 0.22 + lift * 0.55, sin(angle) * radius)
		loop.append(_unproject_to_stage(point))
	canvas.draw_polyline(loop, Color(HEAL_INK, alpha), 2.5, true)
	if amount > 0:
		var pos := _unproject_to_stage(at + Vector3.UP * 1.25) + Vector2(-14.0, -elapsed * 32.0)
		var font := get_theme_default_font()
		var txt := "+%d 回气" % amount
		canvas.draw_string_outline(font, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 4, Color(0.06, 0.14, 0.10, alpha))
		canvas.draw_string(font, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(HEAL_INK, alpha))
