extends Control

signal restart_battle_requested

## 《侠客风云传》式战棋 HUD：
##  - 顶部居中：行动顺序条（我方剩余行动者 → 敌方，蓄势「蓄」标记）+ 右上回合牌
##  - 左下：侠客立绘卡（气血 / 真气 / 功体 / 状态药丸 / 朝向）
##  - 底部居中：大号圆形武学槽（招式名、快捷键、真气、CD 遮罩、范围标签）+ 预判文字
##  - 右下：调息 / 服药 / 转向 菱形钮
##  - 悬停查看：指向任意单位时浮出小卡
## 由 Hd2dManualTacticsController 通过 hud_changed 信号驱动。

const INK_BG := Color(0.97, 0.95, 0.91, 0.76)
const XUAN_MIST := Color(0.97, 0.95, 0.91, 0.76)
const XUAN_MIST_POPOVER := Color(0.97, 0.95, 0.91, 0.88)
const CELADON_MIST := Color(0.87, 0.94, 0.90, 0.82)
const IVORY_ACTIVE := Color(0.99, 0.95, 0.85, 0.88)
const ROSE_MIST := Color(0.97, 0.90, 0.88, 0.82)
const GLASS_DISABLED := Color(0.93, 0.91, 0.87, 0.72)
const BRD_CELADON := Color(0.58, 0.66, 0.62, 0.58)
const BRD_JADE := Color(0.40, 0.60, 0.52, 0.72)
const BRD_ROSE := Color(0.77, 0.41, 0.34, 0.70)
const BRD_OCHRE := Color(0.77, 0.59, 0.27, 0.78)
const INK_PRIMARY := Color("#1e2521")
const INK_SECONDARY := Color("#505c55")
const INK_JADE := Color("#18503f")
const INK_OCHRE := Color("#6e4f1d")
const INK_VERMILION := Color("#943023")
const GOLD := Color("#b8954e")
const GOLD_BRIGHT := Color("#8a621c")
const JADE := Color("#2f6853")
const TEXT := Color("#1e2521")
const MUTED := Color("#5b655e")
const ENEMY_RED := Color("#c2453a")
const COMBO_VIOLET := Color("#7a4fb0")
const SUMI_INK := Color("#1e2521")
const INK_MUTED := Color("#505c55")
const VERMILION_INK := Color("#943023")
const JADE_INK := Color("#18503f")
const PARCHMENT_CREAM := Color("#1e2521")
const SettingsStore := preload("res://scripts/chapter1/wuxia_settings_store.gd")

const UI_TEX_PREFIX := "res://assets/art/xiake_ui/"
const TEX_HERO_CARD := UI_TEX_PREFIX + "battle_hero_card.png"
const TEX_AVATAR_FRAME := UI_TEX_PREFIX + "battle_avatar_frame.png"
const TEX_HP_FILL := UI_TEX_PREFIX + "battle_hp_fill.png"
const TEX_HP_BG := UI_TEX_PREFIX + "battle_hp_bg.png"
const TEX_QI_FILL := UI_TEX_PREFIX + "battle_qi_fill.png"
const TEX_QI_BG := UI_TEX_PREFIX + "battle_qi_bg.png"
const TEX_TERRAIN_TAG := UI_TEX_PREFIX + "battle_terrain_tag.png"
const TEX_ORDER_RAIL := UI_TEX_PREFIX + "battle_order_rail.png"
const TEX_INTENT_SCROLL := UI_TEX_PREFIX + "battle_intent_scroll.png"
const TEX_TOKEN_GOLD := UI_TEX_PREFIX + "battle_token_gold.png"
const TEX_TOKEN_JADE := UI_TEX_PREFIX + "battle_token_jade.png"
const TEX_TOKEN_RED := UI_TEX_PREFIX + "battle_token_red.png"
const TEX_SKILL_NORMAL := UI_TEX_PREFIX + "battle_skill_normal.png"
const TEX_SKILL_ACTIVE := UI_TEX_PREFIX + "battle_skill_active.png"
const TEX_SKILL_DISABLED := UI_TEX_PREFIX + "battle_skill_disabled.png"
const TEX_BTN_SCROLL_PARCH := UI_TEX_PREFIX + "battle_btn_scroll_parchment.png"
const TEX_BTN_SCROLL_JADE := UI_TEX_PREFIX + "battle_btn_scroll_jade.png"
const TEX_BTN_PILL_JADE := UI_TEX_PREFIX + "battle_btn_pill_jade.png"
const TEX_BTN_PILL_DARK := UI_TEX_PREFIX + "battle_btn_pill_dark.png"
const TEX_VICTORY_SCROLL := UI_TEX_PREFIX + "battle_victory_scroll.png"
const TEX_DEFEAT_SCROLL := UI_TEX_PREFIX + "battle_defeat_scroll.png"
const TEX_MO_MASK_PHASES := preload("res://assets/art/chapter1_cast/mo_mask_phases.webp")

const PORTRAITS := {
	"jiang": "res://assets/art/chapter1_cast/busts/jiang_smile.webp",
	"tinglan": "res://assets/art/chapter1_cast/busts/tinglan_smile.webp",
	"fellow_tinglan": "res://assets/art/chapter1_cast/busts/tinglan_smile.webp",
	"xiaotang": "res://assets/art/chapter1_cast/busts/xiaotang_smile.webp",
	"fellow_xiaotang": "res://assets/art/chapter1_cast/busts/xiaotang_smile.webp",
	"yunzhou": "res://assets/art/chapter1_cast/busts/yunzhou_smile.webp",
	"fellow_yunzhou": "res://assets/art/chapter1_cast/busts/yunzhou_smile.webp",
	"chuxi": "res://assets/art/chapter1_cast/busts/chuxi_smile.webp",
	"fellow_chuxi": "res://assets/art/chapter1_cast/busts/chuxi_smile.webp",
	"hongying": "res://assets/art/chapter1_cast/busts/hongying_smile.webp",
	"fellow_hongying": "res://assets/art/chapter1_cast/busts/hongying_smile.webp",
	"boss_xuanxiao": "res://assets/art/chapter1_cast/busts/xuanxiao_fierce.webp",
	"xuanxiao": "res://assets/art/chapter1_cast/busts/xuanxiao_fierce.webp",
	"wentian_guardian": "res://assets/art/chapter1_cast/enemy_wentian_guardian.webp",
	"shushan_rival": "res://assets/art/chapter1_cast/enemy_shushan_rival.webp",
	"chengdu_artificer": "res://assets/art/chapter1_cast/enemy_chengdu_artificer.webp",
	"ch2_cangyuan_boss": "res://assets/art/chapter1_cast/busts/cangyuan_fierce.webp",
	"boss_cangyuan": "res://assets/art/chapter1_cast/busts/cangyuan_fierce.webp",
	"cangyuan": "res://assets/art/chapter1_cast/busts/cangyuan_fierce.webp",
	"ch2_lu_chenzhou": "res://assets/art/chapter1_cast/busts/luchenzhou_fierce.webp",
	"lu_chenzhou": "res://assets/art/chapter1_cast/busts/luchenzhou_fierce.webp",
	"ch2_xie_qingqiu": "res://assets/art/chapter1_cast/busts/xieqingqiu_smile.webp",
	"xie_qingqiu": "res://assets/art/chapter1_cast/busts/xieqingqiu_smile.webp",
	"ch2_guantao_master": "res://assets/art/chapter1_cast/busts/guantao_fierce.webp",
	"fellow_guantao": "res://assets/art/chapter1_cast/busts/guantao_smile.webp",
	"guantao": "res://assets/art/chapter1_cast/busts/guantao_smile.webp",
	"uncle_guantao": "res://assets/art/chapter1_cast/busts/guantao_smile.webp",
	"jinjiang_archer": "res://assets/art/chapter1_cast/busts/jinjiang_archer_fierce.webp",
	"ch2_chengdu_archer": "res://assets/art/chapter1_cast/busts/jinjiang_archer_fierce.webp",
	"jiangnan_duelist": "res://assets/art/chapter1_cast/enemy_xihu_swordsman.webp",
	"xihu_flute_scholar": "res://assets/art/chapter1_cast/busts/xihu_musician_smile.webp",
	"xihu_musician": "res://assets/art/chapter1_cast/busts/xihu_musician_smile.webp",
	"su_ahe": "res://assets/art/chapter1_cast/busts/su_ahe_smile.webp",
	"luo_songnian": "res://assets/art/chapter1_cast/busts/luo_songnian_smile.webp",
	"uncle_liu": "res://assets/art/chapter1_cast/busts/uncle_liu_smile.webp",
	"tea_doctor": "res://assets/art/chapter1_cast/busts/tea_doctor_smile.webp",
	"ch2_altar_guard": "res://assets/art/chapter1_cast/enemy_cangxuan_guard.webp",
	"boss_moxiaosheng": "res://assets/art/chapter1_cast/busts/moxiaosheng_fierce.webp",
	"boss_xiaozhige": "res://assets/art/chapter1_cast/busts/xiaozhige_fierce.webp",
	"ally_moxiaosheng": "res://assets/art/chapter1_cast/busts/moxiaosheng_smile.webp",
	"ally_xiaozhige": "res://assets/art/chapter1_cast/busts/xiaozhige_smile.webp",
	"north_iron_general": "res://assets/art/chapter1_cast/busts/luchenzhou_fierce.webp",
	"north_heavy_vanguard": "res://assets/art/chapter1_cast/enemy_cangxuan_guard.webp",
	"court_corrupt_envoy": "res://assets/art/chapter1_cast/busts/xihu_musician_fierce.webp",
	"mentor_ye": "res://assets/art/chapter1_cast/busts/yezhixian_smile.webp",
	"ye_zhixian": "res://assets/art/chapter1_cast/busts/yezhixian_smile.webp",
	"situ_qingmo": "res://assets/art/chapter1_cast/busts/situ_qingmo_smile.webp",
	"li_cangya": "res://assets/art/chapter1_cast/busts/li_cangya_fierce.webp",
	"canglan_ke": "res://assets/art/chapter1_cast/busts/canglan_ke_smile.webp",
	"chisong_zi": "res://assets/art/chapter1_cast/busts/chisong_zi_fierce.webp",
	"hua_qianluo": "res://assets/art/chapter1_cast/busts/hua_qianluo_fierce.webp",
	"pei_qingci": "res://assets/art/chapter1_cast/busts/pei_qingci_smile.webp",
	"liu_qianshang": "res://assets/art/chapter1_cast/busts/liu_qianshang_smile.webp",
	"shen_qiushui": "res://assets/art/chapter1_cast/busts/shen_qiushui_smile.webp",
	"ally_situ_qingmo": "res://assets/art/chapter1_cast/busts/situ_qingmo_smile.webp",
	"ally_li_cangya": "res://assets/art/chapter1_cast/busts/li_cangya_fierce.webp",
	"ally_canglan_ke": "res://assets/art/chapter1_cast/busts/canglan_ke_smile.webp",
	"ally_hua_qianluo": "res://assets/art/chapter1_cast/busts/hua_qianluo_fierce.webp",
	"ally_shen_qiushui": "res://assets/art/chapter1_cast/busts/shen_qiushui_smile.webp",
}

const BUST_MOOD_PORTRAITS := {
	"jiang_smile": "res://assets/art/chapter1_cast/busts/jiang_smile.webp",
	"jiang_fierce": "res://assets/art/chapter1_cast/busts/jiang_fierce.webp",
	"jiang_worried": "res://assets/art/chapter1_cast/busts/jiang_worried.webp",
	"tinglan_smile": "res://assets/art/chapter1_cast/busts/tinglan_smile.webp",
	"tinglan_fierce": "res://assets/art/chapter1_cast/busts/tinglan_fierce.webp",
	"tinglan_worried": "res://assets/art/chapter1_cast/busts/tinglan_worried.webp",
	"xiaotang_smile": "res://assets/art/chapter1_cast/busts/xiaotang_smile.webp",
	"xiaotang_fierce": "res://assets/art/chapter1_cast/busts/xiaotang_fierce.webp",
	"xiaotang_worried": "res://assets/art/chapter1_cast/busts/xiaotang_worried.webp",
	"yunzhou_smile": "res://assets/art/chapter1_cast/busts/yunzhou_smile.webp",
	"yunzhou_fierce": "res://assets/art/chapter1_cast/busts/yunzhou_fierce.webp",
	"yunzhou_worried": "res://assets/art/chapter1_cast/busts/yunzhou_worried.webp",
	"chuxi_smile": "res://assets/art/chapter1_cast/busts/chuxi_smile.webp",
	"chuxi_fierce": "res://assets/art/chapter1_cast/busts/chuxi_fierce.webp",
	"chuxi_worried": "res://assets/art/chapter1_cast/busts/chuxi_worried.webp",
	"hongying_smile": "res://assets/art/chapter1_cast/busts/hongying_smile.webp",
	"hongying_fierce": "res://assets/art/chapter1_cast/busts/hongying_fierce.webp",
	"hongying_worried": "res://assets/art/chapter1_cast/busts/hongying_worried.webp",
	"moxiaosheng_smile": "res://assets/art/chapter1_cast/busts/moxiaosheng_smile.webp",
	"moxiaosheng_fierce": "res://assets/art/chapter1_cast/busts/moxiaosheng_fierce.webp",
	"moxiaosheng_worried": "res://assets/art/chapter1_cast/busts/moxiaosheng_worried.webp",
	"xiaozhige_smile": "res://assets/art/chapter1_cast/busts/xiaozhige_smile.webp",
	"xiaozhige_fierce": "res://assets/art/chapter1_cast/busts/xiaozhige_fierce.webp",
	"xiaozhige_worried": "res://assets/art/chapter1_cast/busts/xiaozhige_worried.webp",
	"yezhixian_smile": "res://assets/art/chapter1_cast/busts/yezhixian_smile.webp",
	"yezhixian_fierce": "res://assets/art/chapter1_cast/busts/yezhixian_fierce.webp",
	"yezhixian_worried": "res://assets/art/chapter1_cast/busts/yezhixian_worried.webp",
	"guantao_smile": "res://assets/art/chapter1_cast/busts/guantao_smile.webp",
	"guantao_fierce": "res://assets/art/chapter1_cast/busts/guantao_fierce.webp",
	"guantao_worried": "res://assets/art/chapter1_cast/busts/guantao_worried.webp",
	"luchenzhou_smile": "res://assets/art/chapter1_cast/busts/luchenzhou_smile.webp",
	"luchenzhou_fierce": "res://assets/art/chapter1_cast/busts/luchenzhou_fierce.webp",
	"luchenzhou_worried": "res://assets/art/chapter1_cast/busts/luchenzhou_worried.webp",
	"xieqingqiu_smile": "res://assets/art/chapter1_cast/busts/xieqingqiu_smile.webp",
	"xieqingqiu_fierce": "res://assets/art/chapter1_cast/busts/xieqingqiu_fierce.webp",
	"xieqingqiu_worried": "res://assets/art/chapter1_cast/busts/xieqingqiu_worried.webp",
	"xuanxiao_smile": "res://assets/art/chapter1_cast/busts/xuanxiao_smile.webp",
	"xuanxiao_fierce": "res://assets/art/chapter1_cast/busts/xuanxiao_fierce.webp",
	"xuanxiao_worried": "res://assets/art/chapter1_cast/busts/xuanxiao_worried.webp",
	"cangyuan_smile": "res://assets/art/chapter1_cast/busts/cangyuan_smile.webp",
	"cangyuan_fierce": "res://assets/art/chapter1_cast/busts/cangyuan_fierce.webp",
	"cangyuan_worried": "res://assets/art/chapter1_cast/busts/cangyuan_worried.webp",
	"jinjiang_archer_smile": "res://assets/art/chapter1_cast/busts/jinjiang_archer_smile.webp",
	"jinjiang_archer_fierce": "res://assets/art/chapter1_cast/busts/jinjiang_archer_fierce.webp",
	"jinjiang_archer_worried": "res://assets/art/chapter1_cast/busts/jinjiang_archer_worried.webp",
	"xihu_musician_smile": "res://assets/art/chapter1_cast/busts/xihu_musician_smile.webp",
	"xihu_musician_fierce": "res://assets/art/chapter1_cast/busts/xihu_musician_fierce.webp",
	"xihu_musician_worried": "res://assets/art/chapter1_cast/busts/xihu_musician_worried.webp",
	"su_ahe_smile": "res://assets/art/chapter1_cast/busts/su_ahe_smile.webp",
	"su_ahe_fierce": "res://assets/art/chapter1_cast/busts/su_ahe_fierce.webp",
	"su_ahe_worried": "res://assets/art/chapter1_cast/busts/su_ahe_worried.webp",
	"luo_songnian_smile": "res://assets/art/chapter1_cast/busts/luo_songnian_smile.webp",
	"luo_songnian_fierce": "res://assets/art/chapter1_cast/busts/luo_songnian_fierce.webp",
	"luo_songnian_worried": "res://assets/art/chapter1_cast/busts/luo_songnian_worried.webp",
	"uncle_liu_smile": "res://assets/art/chapter1_cast/busts/uncle_liu_smile.webp",
	"uncle_liu_fierce": "res://assets/art/chapter1_cast/busts/uncle_liu_fierce.webp",
	"uncle_liu_worried": "res://assets/art/chapter1_cast/busts/uncle_liu_worried.webp",
	"tea_doctor_smile": "res://assets/art/chapter1_cast/busts/tea_doctor_smile.webp",
	"tea_doctor_fierce": "res://assets/art/chapter1_cast/busts/tea_doctor_fierce.webp",
	"tea_doctor_worried": "res://assets/art/chapter1_cast/busts/tea_doctor_worried.webp",
	"situ_qingmo_smile": "res://assets/art/chapter1_cast/busts/situ_qingmo_smile.webp",
	"situ_qingmo_fierce": "res://assets/art/chapter1_cast/busts/situ_qingmo_fierce.webp",
	"situ_qingmo_worried": "res://assets/art/chapter1_cast/busts/situ_qingmo_worried.webp",
	"li_cangya_smile": "res://assets/art/chapter1_cast/busts/li_cangya_smile.webp",
	"li_cangya_fierce": "res://assets/art/chapter1_cast/busts/li_cangya_fierce.webp",
	"li_cangya_worried": "res://assets/art/chapter1_cast/busts/li_cangya_worried.webp",
	"canglan_ke_smile": "res://assets/art/chapter1_cast/busts/canglan_ke_smile.webp",
	"canglan_ke_fierce": "res://assets/art/chapter1_cast/busts/canglan_ke_fierce.webp",
	"canglan_ke_worried": "res://assets/art/chapter1_cast/busts/canglan_ke_worried.webp",
	"chisong_zi_smile": "res://assets/art/chapter1_cast/busts/chisong_zi_smile.webp",
	"chisong_zi_fierce": "res://assets/art/chapter1_cast/busts/chisong_zi_fierce.webp",
	"chisong_zi_worried": "res://assets/art/chapter1_cast/busts/chisong_zi_worried.webp",
	"hua_qianluo_smile": "res://assets/art/chapter1_cast/busts/hua_qianluo_smile.webp",
	"hua_qianluo_fierce": "res://assets/art/chapter1_cast/busts/hua_qianluo_fierce.webp",
	"hua_qianluo_worried": "res://assets/art/chapter1_cast/busts/hua_qianluo_worried.webp",
	"pei_qingci_smile": "res://assets/art/chapter1_cast/busts/pei_qingci_smile.webp",
	"pei_qingci_fierce": "res://assets/art/chapter1_cast/busts/pei_qingci_fierce.webp",
	"pei_qingci_worried": "res://assets/art/chapter1_cast/busts/pei_qingci_worried.webp",
	"liu_qianshang_smile": "res://assets/art/chapter1_cast/busts/liu_qianshang_smile.webp",
	"liu_qianshang_fierce": "res://assets/art/chapter1_cast/busts/liu_qianshang_fierce.webp",
	"liu_qianshang_worried": "res://assets/art/chapter1_cast/busts/liu_qianshang_worried.webp",
	"shen_qiushui_smile": "res://assets/art/chapter1_cast/busts/shen_qiushui_smile.webp",
	"shen_qiushui_fierce": "res://assets/art/chapter1_cast/busts/shen_qiushui_fierce.webp",
	"shen_qiushui_worried": "res://assets/art/chapter1_cast/busts/shen_qiushui_worried.webp",
}

var _weapon_swap_btn: Button

var controller: Node

var _turn_bar: HBoxContainer
var _round_badge: Label
var _terrain_panel: PanelContainer
var _terrain_lbl: Label
var _portrait_card: PanelContainer
var _portrait_wrap: Control
var _portrait_rect: TextureRect
var _hero_mood_badge: PanelContainer
var _hero_mood_lbl: Label
var _portrait_pop_tween: Tween
var _last_hero_mood_key: String = ""
var _name_lbl: Label
var _hp_bar: ProgressBar
var _hp_lbl: Label
var _qi_bar: ProgressBar
var _qi_lbl: Label
var _gongti_lbl: Label
var _status_row: HFlowContainer
var _relic_row: HFlowContainer
var _practice_bar: HBoxContainer
var _tianshu_bar: HBoxContainer
var _skill_dock: HBoxContainer
var _forecast_lbl: Label
var _action_box: VBoxContainer
var _undo_btn: Button
var _undo_turn_btn: Button
var _facing_btn: Button
var _meditate_btn: Button
var _elixir_btn: Button
var _util_row: HBoxContainer
var _restart_btn: Button
var _speed_btn: Button
var _auto_btn: Button
var _tools_toggle_btn: Button
var _tools_popover: PanelContainer
var _momentum_pill: PanelContainer
var _momentum_lbl: Label
var _threat_btn: Button
var _help_btn: Button
var _guide_panel: PanelContainer
var _guide_lbl: Label
var _guide_visible: bool = false
var _elixir_menu: VBoxContainer
var _hover_card: PanelContainer
var _hover_portrait: TextureRect
var _hover_lbl: Label
var _dock_panel: PanelContainer
var _forecast_panel: PanelContainer
var _top_panel: PanelContainer
var _rb_panel: PanelContainer
var _touch_cam_panel: PanelContainer
var _touch_cam_needed: bool = false
var _hud_fade_tween: Tween
var _hud_was_shown: bool = false
var _is_narrow: bool = false
var _turn_banner: PanelContainer
var _turn_banner_lbl: Label
var _turn_banner_tween: Tween
var _last_banner_key: String = ""
var _cutin_panel: PanelContainer
var _cutin_hero_rect: TextureRect
var _cutin_ally_rect: TextureRect
var _cutin_title: Label
var _cutin_sub: Label
var _cutin_tween: Tween
const COMBO_CUTIN_HOLD_MS := 1300
var _last_combo_cutin_ms: int = -100000
var _dramatic_panel: PanelContainer
var _dramatic_left_rect: TextureRect
var _dramatic_right_rect: TextureRect
var _dramatic_seal_box: PanelContainer
var _dramatic_seal_lbl: Label
var _dramatic_eyebrow_lbl: Label
var _dramatic_title_lbl: Label
var _dramatic_brush_rule: ColorRect
var _dramatic_sub_lbl: Label
var _dramatic_top_rule: ColorRect
var _dramatic_bot_rule: ColorRect
var _dramatic_tween: Tween
var _skill_banner: PanelContainer
var _skill_banner_seal: Label
var _skill_banner_portrait: TextureRect
var _skill_banner_title: Label
var _skill_banner_actor: Label
var _skill_banner_tween: Tween
var _banter_bubble: PanelContainer
var _banter_portrait: TextureRect
var _banter_speaker_lbl: Label
var _banter_mood_badge: PanelContainer
var _banter_mood_lbl: Label
var _banter_body_lbl: Label
var _banter_tween: Tween
var _banter_pop_tween: Tween
var _settlement_panel: PanelContainer
var _settlement_visible: bool = false
var _courtyard_tip: Label
var _mentor_review_jump: Button
var _wentian_trial := false
var _chengdu_arena_trial := false
var _sanctum_trial_kind := ""
const WENTIAN_RESULTS := {
	"guard": "并肩护剑", "dodge": "让剑落空", "break": "出招截势", "stone_break": "剑石断招",
	"stone": "剑石破罡", "friendly_fire": "借剑反击", "hit": "重剑命中",
}
const CHENGDU_ARENA_RESULTS := {
	"guard": "并肩接刀", "dodge": "让刀落空", "break": "出招破刀", "stone_break": "斩锁断刀",
	"stone": "斩锁破罡", "friendly_fire": "借刀反制", "hit": "硬接重刀",
}
const HANGZHOU_PAVILION_RESULTS := {
	"guard": "并肩护伞", "dodge": "让雨落空", "break": "截断十招", "stone_break": "展伞破招",
	"stone": "借伞回气", "friendly_fire": "借势反击", "hit": "硬接十招",
}
const CANGXUAN_ALTAR_RESULTS := {
	"guard": "并肩护碑", "dodge": "让锋避星", "break": "破势镇坛", "stone_break": "星石断招",
	"stone": "星石共鸣", "friendly_fire": "借阵反制", "hit": "硬接古剑",
}
const TIANHENG_SUMMIT_RESULTS := {
	"guard": "并肩抵岳", "dodge": "错步避锋", "break": "截断归寂", "stone_break": "破柱解阵",
	"stone": "破柱夺势", "friendly_fire": "借丝反制", "hit": "硬接重岳",
}
const NORTH_PASS_RESULTS := {
	"guard": "并肩守关", "dodge": "让锤避雪", "break": "迎锋截锤", "stone_break": "退楔开闸",
	"stone": "冲阵破甲", "friendly_fire": "借势破敌", "hit": "硬接玄铁",
}
const SANCTUM_HUD_SPECS := {
	"wentian": {"p1": "问天初式", "p2": "问天二式", "boss": "玄霄", "mech": "靠近青石断招，气血最多+3 · 余%d", "mech_done": "青石已尽 · 绕背出招可截势", "dodge": "走开避剑，或"},
	"chengdu_arena": {"p1": "西川初刀", "p2": "西川第三刀", "boss": "陆沉舟", "mech": "靠近[2,1]玄铁暗锁断刀（气血+3·真气+15）", "mech_done": "暗锁已断 · 绕背出招可破刀", "dodge": "走开避刀，或"},
	"hangzhou_pavilion": {"p1": "听剑初式", "p2": "十招终式", "boss": "谢清秋", "mech": "靠近[2,1]碧荷诱饵伞借影破招（气血+3·真气+15）", "mech_done": "诱饵伞已展 · 绕背出招可截势", "dodge": "走开避扇，或"},
	"cangxuan_altar": {"p1": "苍玄初式", "p2": "星河裂坛", "boss": "沉元", "mech": "靠近北辰/南明星石破罡共鸣 · 余%d", "mech_done": "双石已鸣 · 合击破开护门剑罡", "dodge": "走开避锋，或"},
	"tianheng_summit": {"p1": "止戈初式", "p2": "天衡归寂", "boss": "萧止戈", "mech": "靠近归茶锁柱/断丝柱解阵 · 余%d", "mech_done": "双柱已破 · 趁势截断归寂", "dodge": "走开避岳，或"},
	"north_pass": {"p1": "破城初式", "p2": "铁浮屠连锤", "boss": "铁兵统领", "mech": "靠近水门木楔/火油桩退楔断势 · 余%d", "mech_done": "木楔已退 · 正面决战守住北关", "dodge": "走开避锤，或"},
}
var _settlement_grade_lbl: Label
var _settlement_grade_box: PanelContainer
var _settlement_title_lbl: Label
var _settlement_sub_lbl: Label
var _settlement_vitals_row: HBoxContainer
var _settlement_stats_row: HBoxContainer
var _settlement_challenges_row: HBoxContainer
var _settlement_tween: Tween
var _intent_panel: PanelContainer
var _intent_box: VBoxContainer
var _puzzle_banner: PanelContainer
var _puzzle_banner_lbl: Label
var _coach_banner: PanelContainer
var _coach_banner_lbl: Label
var _coach_dismiss_btn: Button
var _coach_wanted: bool = false
var _dual_boss_bar: PanelContainer
var _dual_boss_lbl: Label
var _break_stamp: PanelContainer
var _break_target_portrait: TextureRect
var _break_stamp_title: Label
var _break_stamp_sub: Label
var _break_stamp_tween: Tween
var _impact_flash_rect: ColorRect
var _impact_flash_tween: Tween
var _ink_domain_veil: ColorRect
var _ink_domain_mat: ShaderMaterial
var _ink_domain_tween: Tween
static var _xuan_ink_domain_shader: Shader = null

const XUAN_INK_DOMAIN_SHADER_CODE := """shader_type canvas_item;
uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform float alpha_env : hint_range(0.0, 1.0) = 0.0;
uniform vec3 accent_col = vec3(0.84, 0.68, 0.34);

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void fragment() {
	vec2 uv = UV;
	// Subtle Xuan-paper border wash + center ink focus frame
	float edge_x = smoothstep(0.32, 0.98, abs(uv.x - 0.5) * 2.0);
	float edge_y = smoothstep(0.28, 0.98, abs(uv.y - 0.5) * 2.0);
	float frame_ink = max(edge_x * 0.72, edge_y * 0.85);
	float grain = hash21(floor(uv * vec2(260.0, 150.0))) * 0.07;

	// Diagonal calligraphy dry-brush slash sweeping across the battlefield
	float diag = (uv.x * 0.84 - (1.0 - uv.y) * 0.54) + 0.16;
	float head = progress * 1.45 - 0.18;
	float band = abs((uv.y - 0.46) + (uv.x - 0.5) * 0.34);
	float brush_w = mix(0.012, 0.095, smoothstep(head - 0.55, head, diag)) * (1.0 - smoothstep(head, head + 0.09, diag));
	float bristles = 0.75 + 0.25 * sin(uv.y * 190.0 + uv.x * 42.0);
	float slash_m = smoothstep(brush_w, brush_w * 0.18, band) * step(diag, head + 0.06) * smoothstep(head - 0.72, head - 0.10, diag) * bristles;

	// Gold-leaf calligraphy edge rim
	float rim_m = smoothstep(brush_w * 1.45, brush_w * 0.72, band) * (1.0 - smoothstep(brush_w * 0.65, brush_w * 0.15, band)) * step(diag, head + 0.05) * smoothstep(head - 0.65, head - 0.08, diag);

	vec3 xuan_wash = vec3(0.95, 0.92, 0.84) - vec3(grain);
	vec3 sumi_col = vec3(0.08, 0.09, 0.10);
	vec3 col = mix(xuan_wash, sumi_col, clamp(frame_ink * 0.72 + slash_m * 0.86, 0.0, 1.0));
	col = mix(col, accent_col, clamp(rim_m * 0.88, 0.0, 0.92));

	float out_a = clamp((0.18 + frame_ink * 0.42 + slash_m * 0.52 + rim_m * 0.46) * alpha_env, 0.0, 0.76);
	COLOR = vec4(col, out_a);
}
"""
var _last_snapshot: Dictionary = {}
var _tex_cache: Dictionary = {}
var _unit_mood_overrides: Dictionary = {}
var _mood_expire_seq: int = 0
var _last_mood_feel_tier: String = "calm_flow"
var _badge_pop_tween: Tween


func _init() -> void:
	name = "WuxiaBattleHud"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 20


func bind(ctrl: Node) -> void:
	controller = ctrl
	_build()
	if controller != null and controller.has_signal("hud_changed"):
		controller.connect("hud_changed", refresh)
	if controller != null and controller.has_signal("manual_mode_changed"):
		controller.connect("manual_mode_changed", func(_on: bool) -> void: refresh())
	if controller != null and controller.has_signal("auto_pilot_changed"):
		controller.connect("auto_pilot_changed", func(_on: bool) -> void: refresh())
	if controller != null and controller.has_signal("combo_cast"):
		controller.connect("combo_cast", show_combo_cutin)
	if controller != null and controller.has_signal("dramatic_cutin"):
		controller.connect("dramatic_cutin", show_dramatic_cutin)
	if controller != null and controller.has_signal("battle_banter_triggered"):
		controller.connect("battle_banter_triggered", show_battle_banter_bubble)
	if controller != null and controller.has_signal("skill_cast"):
		controller.connect("skill_cast", show_skill_calligraphy)
	if controller != null and controller.has_signal("combat_mood_triggered"):
		controller.connect("combat_mood_triggered", trigger_combat_mood)
	if controller != null and controller.has_signal("help_guide_toggled"):
		controller.connect("help_guide_toggled", toggle_tactical_guide)
	if controller != null and controller.has_signal("battle_settled"):
		controller.connect("battle_settled", show_battle_settlement)
	if controller != null and controller.has_signal("break_impact"):
		controller.connect("break_impact", show_break_stamp)
	if controller != null and controller.has_signal("restart_battle_requested"):
		controller.connect("restart_battle_requested", func() -> void: restart_battle_requested.emit())
	refresh()


func _call_stage_cam(method_name: String, arg: Variant = null) -> void:
	if controller == null:
		return
	var stg := controller.get("_stage") as Node
	if stg == null or not is_instance_valid(stg) or not stg.has_method(method_name):
		return
	if arg != null:
		stg.call(method_name, arg)
	else:
		stg.call(method_name)


func _ui_tex(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		tex = load(path) as Texture2D
	_tex_cache[path] = tex
	return tex


func _tex_style(path: String, ml: float, mr: float, mt: float, mb: float, pl: int = 8, pr: int = 8, pt: int = 6, pb: int = 6, tint: Color = Color.WHITE, fb_bg: Color = INK_BG, fb_brd: Color = GOLD, fb_rad: int = 8) -> StyleBox:
	var tex := _ui_tex(path)
	if tex == null:
		var fb := _panel_style(fb_bg, fb_brd, fb_rad, 1, pl)
		fb.content_margin_left = pl
		fb.content_margin_right = pr
		fb.content_margin_top = pt
		fb.content_margin_bottom = pb
		return fb
	var st := StyleBoxTexture.new()
	st.texture = tex
	st.texture_margin_left = ml
	st.texture_margin_right = mr
	st.texture_margin_top = mt
	st.texture_margin_bottom = mb
	st.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	st.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	st.modulate_color = tint
	st.content_margin_left = pl
	st.content_margin_right = pr
	st.content_margin_top = pt
	st.content_margin_bottom = pb
	return st


func _mist_style(bg: Color, border: Color, radius := 8, bw := 1, pl := 10.0, pr := 10.0, pt := 5.0, pb := 5.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(radius)
	s.content_margin_left = pl
	s.content_margin_right = pr
	s.content_margin_top = pt
	s.content_margin_bottom = pb
	return s


func _apply_pill_btn_skin(b: Button, dark_normal: bool = false, font_norm: Color = INK_JADE, font_hov: Color = Color("#122a22")) -> void:
	if not is_instance_valid(b):
		return
	var bg_n := ROSE_MIST if dark_normal else XUAN_MIST
	var brd_n := BRD_ROSE if dark_normal else BRD_CELADON
	var bg_h := Color(0.98, 0.86, 0.83, 0.88) if dark_normal else Color(0.88, 0.95, 0.91, 0.88)
	var brd_h := BRD_ROSE if dark_normal else BRD_JADE
	var bg_p := Color(0.95, 0.83, 0.80, 0.90) if dark_normal else CELADON_MIST
	var resolved_norm := INK_VERMILION if (dark_normal and font_norm == INK_JADE) else font_norm
	b.add_theme_stylebox_override("normal", _mist_style(bg_n, brd_n, 14, 1, 12.0, 12.0, 4.0, 4.0))
	b.add_theme_stylebox_override("hover", _mist_style(bg_h, brd_h, 14, 1, 12.0, 12.0, 4.0, 4.0))
	b.add_theme_stylebox_override("pressed", _mist_style(bg_p, brd_h, 14, 2, 12.0, 12.0, 4.0, 4.0))
	b.add_theme_stylebox_override("disabled", _mist_style(GLASS_DISABLED, Color(0.58, 0.62, 0.58, 0.58), 14, 1, 12.0, 12.0, 4.0, 4.0))
	b.add_theme_color_override("font_color", resolved_norm)
	b.add_theme_color_override("font_hover_color", INK_VERMILION if dark_normal else font_hov)
	b.add_theme_color_override("font_pressed_color", INK_VERMILION if dark_normal else font_hov)
	b.add_theme_color_override("font_disabled_color", Color("#505a54"))


func _apply_scroll_btn_skin(b: Button, jade_primary: bool = false) -> void:
	if not is_instance_valid(b):
		return
	var bg_n := Color(0.86, 0.94, 0.90, 0.84) if jade_primary else Color(0.97, 0.95, 0.91, 0.78)
	var brd_n := Color(0.38, 0.59, 0.51, 0.76) if jade_primary else Color(0.74, 0.62, 0.42, 0.65)
	var f_norm := Color("#143d30") if jade_primary else Color("#242019")
	var bg_h := Color(0.81, 0.92, 0.87, 0.90) if jade_primary else Color(0.98, 0.96, 0.90, 0.88)
	b.add_theme_stylebox_override("normal", _mist_style(bg_n, brd_n, 10, 1, 12.0, 12.0, 6.0, 6.0))
	b.add_theme_stylebox_override("hover", _mist_style(bg_h, BRD_JADE if jade_primary else BRD_OCHRE, 10, 1, 12.0, 12.0, 6.0, 6.0))
	b.add_theme_stylebox_override("pressed", _mist_style(bg_h.darkened(0.05), BRD_JADE if jade_primary else BRD_OCHRE, 10, 2, 12.0, 12.0, 6.0, 6.0))
	b.add_theme_stylebox_override("disabled", _mist_style(GLASS_DISABLED, Color(0.58, 0.62, 0.58, 0.58), 10, 1, 12.0, 12.0, 6.0, 6.0))
	b.add_theme_color_override("font_color", f_norm)
	b.add_theme_color_override("font_hover_color", Color("#0f3126") if jade_primary else INK_PRIMARY)
	b.add_theme_color_override("font_pressed_color", Color("#0f3126") if jade_primary else INK_PRIMARY)
	b.add_theme_color_override("font_disabled_color", Color("#505a54"))


func _panel_style(bg: Color, border: Color, radius := 8, bw := 2, pad := 8) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(pad)
	return s


func _label(txt: String, fs: int, col: Color) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _bar(fill: Color, w: float, tex_kind: String = "") -> ProgressBar:
	var b := ProgressBar.new()
	b.custom_minimum_size = Vector2(w, 14)
	b.show_percentage = false
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.84, 0.82, 0.77, 0.75)
	bg.border_color = Color(0.64, 0.66, 0.61, 0.48)
	bg.set_border_width_all(1)
	bg.set_corner_radius_all(4)
	var fg := StyleBoxFlat.new()
	fg.bg_color = Color("#c2503e") if tex_kind == "hp" else (Color("#3c8a72") if tex_kind == "qi" else fill)
	fg.set_corner_radius_all(4)
	b.add_theme_stylebox_override("background", bg)
	b.add_theme_stylebox_override("fill", fg)
	return b


func _build() -> void:
	for ch: Node in get_children():
		ch.queue_free()

	var battle_view := controller.get_parent() if is_instance_valid(controller) else null
	_wentian_trial = battle_view != null and battle_view.get_meta("wentian_trial", false)
	_chengdu_arena_trial = battle_view != null and battle_view.get_meta("chengdu_arena_trial", false)
	_sanctum_trial_kind = str(battle_view.get_meta("sanctum_trial_kind", "chengdu_arena" if _chengdu_arena_trial else ("wentian" if _wentian_trial else ""))) if battle_view != null else ""
	if battle_view != null and battle_view.get_meta("mentor_review_enabled", false):
		_courtyard_tip = _label("", 17, INK_JADE)
		_courtyard_tip.name = "CourtyardQiReceipt"
		_courtyard_tip.offset_left = 16
		_courtyard_tip.offset_top = 48
		_courtyard_tip.add_theme_stylebox_override("normal", _mist_style(IVORY_ACTIVE, BRD_JADE, 8, 1, 12.0, 12.0, 6.0, 6.0))
		add_child(_courtyard_tip)

	# Top: turn order bamboo rail + hanging tokens
	_top_panel = PanelContainer.new()
	_top_panel.name = "TurnOrderPanel"
	_top_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_top_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_top_panel.anchor_left = 0.5
	_top_panel.anchor_right = 0.5
	_top_panel.offset_top = 42
	_top_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	add_child(_top_panel)
	var top_col := VBoxContainer.new()
	top_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_col.add_theme_constant_override("separation", -4)
	_top_panel.add_child(top_col)
	var rail_tex := _ui_tex(TEX_ORDER_RAIL)
	if rail_tex != null:
		var rail_atlas := AtlasTexture.new()
		rail_atlas.atlas = rail_tex
		rail_atlas.region = Rect2(0, 0, rail_tex.get_width(), mini(36, rail_tex.get_height()))
		var rail_rect := TextureRect.new()
		rail_rect.name = "TurnOrderBambooRail"
		rail_rect.texture = rail_atlas
		rail_rect.custom_minimum_size = Vector2(280, 14)
		rail_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rail_rect.stretch_mode = TextureRect.STRETCH_SCALE
		rail_rect.modulate = Color(1.0, 1.0, 1.0, 0.72)
		rail_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_col.add_child(rail_rect)
	var top_row := HBoxContainer.new()
	top_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_row.alignment = BoxContainer.ALIGNMENT_CENTER
	top_row.add_theme_constant_override("separation", 5)
	top_col.add_child(top_row)
	var ord_hdr_pill := _pill("行\n动\n顺\n序", Color("#587568"))
	ord_hdr_pill.custom_minimum_size = Vector2(28, 60)
	ord_hdr_pill.add_theme_stylebox_override("panel", _mist_style(XUAN_MIST, BRD_CELADON, 10, 1, 5.0, 5.0, 6.0, 6.0))
	var ord_lbl := ord_hdr_pill.get_child(0) as Label
	if ord_lbl != null:
		ord_lbl.add_theme_font_size_override("font_size", 12)
		ord_lbl.add_theme_constant_override("line_spacing", -3)
		ord_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ord_lbl.add_theme_color_override("font_color", Color("#1c4538"))
	top_row.add_child(ord_hdr_pill)
	_turn_bar = HBoxContainer.new()
	_turn_bar.name = "TurnOrderBar"
	_turn_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_turn_bar.add_theme_constant_override("separation", 4)
	top_row.add_child(_turn_bar)

	_round_badge = _label("第 1 回合", 15, INK_PRIMARY)
	_round_badge.name = "RoundBadge"
	_rb_panel = PanelContainer.new()
	_rb_panel.mouse_filter = Control.MOUSE_FILTER_PASS
	_rb_panel.add_theme_stylebox_override("panel", _mist_style(XUAN_MIST, BRD_CELADON, 10, 1, 12.0, 10.0, 5.0, 5.0))
	_rb_panel.anchor_left = 1.0
	_rb_panel.anchor_right = 1.0
	_rb_panel.offset_left = -384
	_rb_panel.offset_right = -14
	_rb_panel.offset_top = 42
	_rb_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	var rb_row := HBoxContainer.new()
	rb_row.mouse_filter = Control.MOUSE_FILTER_PASS
	rb_row.add_theme_constant_override("separation", 6)
	_rb_panel.add_child(rb_row)
	rb_row.add_child(_round_badge)
	_momentum_pill = PanelContainer.new()
	_momentum_pill.name = "HudBattleMomentumPill"
	_momentum_pill.visible = false
	_momentum_pill.add_theme_stylebox_override("panel", _mist_style(ROSE_MIST, BRD_ROSE, 8, 1, 6.0, 6.0, 2.0, 2.0))
	_momentum_lbl = _label("破势 0 · 合击 0", 11, INK_VERMILION)
	_momentum_pill.add_child(_momentum_lbl)
	rb_row.add_child(_momentum_pill)
	_auto_btn = Button.new()
	_auto_btn.name = "HudAutoPilotButton"
	_auto_btn.focus_mode = Control.FOCUS_NONE
	_auto_btn.text = "▶ 自动 [B]"
	_auto_btn.custom_minimum_size = Vector2(84, 28)
	_auto_btn.tooltip_text = "开启/暂停回合战棋自动托管，保留完整战棋界面与技能特效（快捷键 B）"
	_auto_btn.add_theme_font_size_override("font_size", 14)
	_apply_pill_btn_skin(_auto_btn, false)
	_auto_btn.pressed.connect(func() -> void:
		if controller != null and controller.has_method("toggle_auto_pilot"):
			controller.call("toggle_auto_pilot")
	)
	rb_row.add_child(_auto_btn)
	_speed_btn = Button.new()
	_speed_btn.name = "HudSpeedButton"
	_speed_btn.focus_mode = Control.FOCUS_NONE
	_speed_btn.text = "0.5x 慢 [X]"
	_speed_btn.custom_minimum_size = Vector2(92, 28)
	_speed_btn.tooltip_text = "切换演武演出倍速（0.5x 慢速 / 1x 常速 / 2x 疾速 / 3x 极速 · 快捷键 X）"
	_speed_btn.add_theme_font_size_override("font_size", 14)
	_apply_pill_btn_skin(_speed_btn, false)
	_speed_btn.pressed.connect(func() -> void:
		if controller != null:
			controller.call("toggle_battle_speed")
	)
	rb_row.add_child(_speed_btn)
	_tools_toggle_btn = Button.new()
	_tools_toggle_btn.name = "HudToolsToggleButton"
	_tools_toggle_btn.focus_mode = Control.FOCUS_NONE
	_tools_toggle_btn.text = "◆ 战局"
	_tools_toggle_btn.custom_minimum_size = Vector2(68, 28)
	_tools_toggle_btn.tooltip_text = "展开危域 [T] · 战诀 [H] · 重开 [R] 战局工具"
	_tools_toggle_btn.add_theme_font_size_override("font_size", 14)
	_apply_pill_btn_skin(_tools_toggle_btn, false)
	_tools_toggle_btn.pressed.connect(func() -> void:
		if is_instance_valid(_tools_popover):
			_tools_popover.visible = not _tools_popover.visible
	)
	rb_row.add_child(_tools_toggle_btn)
	add_child(_rb_panel)

	_tools_popover = PanelContainer.new()
	_tools_popover.name = "HudToolsPopover"
	_tools_popover.visible = false
	_tools_popover.z_index = 32
	_tools_popover.mouse_filter = Control.MOUSE_FILTER_STOP
	_tools_popover.add_theme_stylebox_override("panel", _mist_style(XUAN_MIST_POPOVER, BRD_CELADON, 10, 1, 10.0, 10.0, 8.0, 8.0))
	_tools_popover.anchor_left = 1.0
	_tools_popover.anchor_right = 1.0
	_tools_popover.offset_left = -168
	_tools_popover.offset_right = -14
	_tools_popover.offset_top = 82
	var tools_col := VBoxContainer.new()
	tools_col.add_theme_constant_override("separation", 5)
	_tools_popover.add_child(tools_col)
	_threat_btn = Button.new()
	_threat_btn.name = "HudThreatToggleButton"
	_threat_btn.focus_mode = Control.FOCUS_NONE
	_threat_btn.text = "危域 [T]"
	_threat_btn.custom_minimum_size = Vector2(136, 30)
	_threat_btn.tooltip_text = "高亮全体敌方下回合可攻击范围（快捷键 T）"
	_threat_btn.add_theme_font_size_override("font_size", 14)
	_apply_pill_btn_skin(_threat_btn, false)
	_threat_btn.pressed.connect(func() -> void:
		if is_instance_valid(_tools_popover):
			_tools_popover.visible = false
		if controller != null:
			controller.call("toggle_all_threat")
	)
	tools_col.add_child(_threat_btn)
	_help_btn = Button.new()
	_help_btn.name = "HudHelpToggleButton"
	_help_btn.focus_mode = Control.FOCUS_NONE
	_help_btn.text = "战诀 [H]"
	_help_btn.custom_minimum_size = Vector2(136, 30)
	_help_btn.tooltip_text = "展开或收起战棋操作与招式要诀（快捷键 H）"
	_help_btn.add_theme_font_size_override("font_size", 14)
	_apply_pill_btn_skin(_help_btn, false)
	_help_btn.pressed.connect(func() -> void:
		if is_instance_valid(_tools_popover):
			_tools_popover.visible = false
		toggle_tactical_guide()
	)
	tools_col.add_child(_help_btn)
	_restart_btn = Button.new()
	_restart_btn.name = "HudRestartButton"
	_restart_btn.focus_mode = Control.FOCUS_NONE
	_restart_btn.text = "重开 [R]"
	_restart_btn.custom_minimum_size = Vector2(136, 30)
	_restart_btn.tooltip_text = "立即从首回合重新开打本场战局（快捷键 R）"
	_restart_btn.add_theme_font_size_override("font_size", 14)
	_apply_pill_btn_skin(_restart_btn, true, INK_VERMILION, INK_VERMILION)
	_restart_btn.pressed.connect(func() -> void:
		if is_instance_valid(_tools_popover):
			_tools_popover.visible = false
		restart_battle_requested.emit()
	)
	tools_col.add_child(_restart_btn)
	add_child(_tools_popover)

	_terrain_panel = PanelContainer.new()
	_terrain_panel.name = "TerrainRulePanel"
	_terrain_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_terrain_panel.visible = false
	_terrain_panel.add_theme_stylebox_override("panel", _mist_style(Color(0.93, 0.96, 0.94, 0.76), Color(0.54, 0.69, 0.63, 0.62), 10, 1, 14.0, 14.0, 6.0, 6.0))
	_terrain_panel.anchor_left = 0.0
	_terrain_panel.anchor_right = 0.0
	_terrain_panel.offset_left = 12
	_terrain_panel.offset_top = 82
	_terrain_lbl = _label("", 13, Color("#1c4738"))
	_terrain_lbl.name = "TerrainRuleBadge"
	_terrain_panel.add_child(_terrain_lbl)
	add_child(_terrain_panel)

	_touch_cam_panel = PanelContainer.new()
	_touch_cam_panel.name = "TouchCamControls"
	_touch_cam_panel.mouse_filter = Control.MOUSE_FILTER_PASS
	_touch_cam_panel.add_theme_stylebox_override("panel", _mist_style(XUAN_MIST, BRD_CELADON, 10, 1, 6.0, 6.0, 4.0, 4.0))
	_touch_cam_panel.anchor_left = 0.0
	_touch_cam_panel.anchor_top = 0.0
	_touch_cam_panel.offset_left = 12
	_touch_cam_panel.offset_top = 46
	var cam_row := HBoxContainer.new()
	cam_row.mouse_filter = Control.MOUSE_FILTER_PASS
	cam_row.add_theme_constant_override("separation", 4)
	_touch_cam_panel.add_child(cam_row)
	for cam_spec: Array in [
		["+ 放大", "TouchCamZoomInBtn", "nudge_zoom_step", 0.84],
		["- 缩小", "TouchCamZoomOutBtn", "nudge_zoom_step", 1.18],
		["◇ 归位", "TouchCamResetBtn", "reset_camera_view", null],
	]:
		var cam_btn := Button.new()
		cam_btn.name = str(cam_spec[1])
		cam_btn.text = str(cam_spec[0])
		cam_btn.focus_mode = Control.FOCUS_NONE
		cam_btn.custom_minimum_size = Vector2(54, 28)
		cam_btn.add_theme_font_size_override("font_size", 14)
		_apply_pill_btn_skin(cam_btn, false)
		var cam_method := str(cam_spec[2])
		var cam_arg: Variant = cam_spec[3]
		cam_btn.pressed.connect(func() -> void: _call_stage_cam(cam_method, cam_arg))
		cam_row.add_child(cam_btn)
	add_child(_touch_cam_panel)

	_intent_panel = PanelContainer.new()
	_intent_panel.name = "EnemyIntentStrip"
	_intent_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_intent_panel.visible = false
	_intent_panel.add_theme_stylebox_override("panel", _mist_style(XUAN_MIST, Color(0.76, 0.64, 0.52, 0.62), 12, 1, 14.0, 14.0, 6.0, 6.0))
	_intent_panel.anchor_left = 1.0
	_intent_panel.anchor_right = 1.0
	_intent_panel.offset_left = -316
	_intent_panel.offset_right = -14
	_intent_panel.offset_top = 82
	_intent_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_intent_box = VBoxContainer.new()
	_intent_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_intent_box.add_theme_constant_override("separation", 2)
	_intent_panel.add_child(_intent_box)
	add_child(_intent_panel)

	_impact_flash_rect = ColorRect.new()
	_impact_flash_rect.name = "ImpactVignetteFlash"
	_impact_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_impact_flash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_impact_flash_rect.color = Color(1.0, 0.84, 0.42, 0.0)
	_impact_flash_rect.visible = false
	add_child(_impact_flash_rect)

	_ink_domain_veil = ColorRect.new()
	_ink_domain_veil.name = "XuanInkDomainVeil"
	_ink_domain_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ink_domain_veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ink_domain_veil.color = Color.WHITE
	_ink_domain_veil.z_index = 38
	_ink_domain_veil.visible = false
	if _xuan_ink_domain_shader == null:
		_xuan_ink_domain_shader = Shader.new()
		_xuan_ink_domain_shader.code = XUAN_INK_DOMAIN_SHADER_CODE
	_ink_domain_mat = ShaderMaterial.new()
	_ink_domain_mat.shader = _xuan_ink_domain_shader
	_ink_domain_mat.set_shader_parameter("progress", 0.0)
	_ink_domain_mat.set_shader_parameter("alpha_env", 0.0)
	_ink_domain_veil.material = _ink_domain_mat
	add_child(_ink_domain_veil)

	# Left-bottom: light translucent Song Xuan-paper portrait card
	_portrait_card = PanelContainer.new()
	_portrait_card.name = "HeroPortraitCard"
	_portrait_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait_card.add_theme_stylebox_override("panel", _mist_style(XUAN_MIST, Color(0.64, 0.70, 0.65, 0.64), 10, 1, 10.0, 12.0, 8.0, 8.0))
	_portrait_card.anchor_top = 1.0
	_portrait_card.anchor_bottom = 1.0
	_portrait_card.offset_left = 12
	_portrait_card.offset_top = -128
	_portrait_card.offset_right = 352
	_portrait_card.offset_bottom = -12
	add_child(_portrait_card)
	var pc_row := HBoxContainer.new()
	pc_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc_row.add_theme_constant_override("separation", 6)
	_portrait_card.add_child(pc_row)
	_portrait_wrap = Control.new()
	_portrait_wrap.name = "HeroPortraitFrameWrap"
	_portrait_wrap.custom_minimum_size = Vector2(74, 74)
	_portrait_wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_portrait_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc_row.add_child(_portrait_wrap)
	_portrait_rect = TextureRect.new()
	_portrait_rect.name = "HeroPortrait"
	_portrait_rect.anchor_left = 0.0
	_portrait_rect.anchor_right = 1.0
	_portrait_rect.anchor_top = 0.0
	_portrait_rect.anchor_bottom = 1.0
	_portrait_rect.offset_left = 7
	_portrait_rect.offset_right = -7
	_portrait_rect.offset_top = 7
	_portrait_rect.offset_bottom = -7
	_portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_portrait_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait_wrap.add_child(_portrait_rect)
	var ring_tex := _ui_tex(TEX_AVATAR_FRAME)
	if ring_tex != null:
		var ring_rect := TextureRect.new()
		ring_rect.name = "HeroPortraitJadeRing"
		ring_rect.texture = ring_tex
		ring_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		ring_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ring_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ring_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ring_rect.z_index = 1
		_portrait_wrap.add_child(ring_rect)
	var pc_v := VBoxContainer.new()
	pc_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pc_v.add_theme_constant_override("separation", 3)
	pc_row.add_child(pc_v)
	var name_row := HBoxContainer.new()
	name_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	name_row.add_theme_constant_override("separation", 4)
	pc_v.add_child(name_row)
	_name_lbl = _label("", 13, SUMI_INK)
	_name_lbl.name = "HeroNameLabel"
	_name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name_lbl.clip_text = true
	name_row.add_child(_name_lbl)
	_hero_mood_badge = PanelContainer.new()
	_hero_mood_badge.name = "HeroMoodBadge"
	_hero_mood_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hero_mood_badge.size_flags_horizontal = Control.SIZE_SHRINK_END
	_hero_mood_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_hero_mood_badge.add_theme_stylebox_override("panel", _mist_style(Color(0.89, 0.96, 0.92, 0.90), BRD_JADE, 6, 1, 6.0, 6.0, 2.0, 2.0))
	_hero_mood_lbl = _label("微笑·从容", 10, INK_JADE)
	_hero_mood_lbl.name = "HeroMoodLabel"
	_hero_mood_badge.add_child(_hero_mood_lbl)
	name_row.add_child(_hero_mood_badge)
	var hp_row := HBoxContainer.new()
	hp_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hp_row.alignment = BoxContainer.ALIGNMENT_CENTER
	hp_row.add_child(_label("气血 ", 12, VERMILION_INK))
	_hp_bar = _bar(Color("#d24a3a"), 102, "hp")
	_hp_bar.custom_minimum_size.y = 12
	hp_row.add_child(_hp_bar)
	_hp_lbl = _label("", 12, SUMI_INK)
	hp_row.add_child(_hp_lbl)
	pc_v.add_child(hp_row)
	var qi_row := HBoxContainer.new()
	qi_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	qi_row.alignment = BoxContainer.ALIGNMENT_CENTER
	qi_row.add_child(_label("真气 ", 12, JADE_INK))
	_qi_bar = _bar(Color("#5ad8ff"), 102, "qi")
	_qi_bar.custom_minimum_size.y = 12
	_qi_bar.max_value = 100
	qi_row.add_child(_qi_bar)
	_qi_lbl = _label("", 12, SUMI_INK)
	qi_row.add_child(_qi_lbl)
	pc_v.add_child(qi_row)
	_gongti_lbl = _label("", 11, Color("#594426"))
	_gongti_lbl.name = "GongtiLabel"
	_gongti_lbl.clip_text = true
	pc_v.add_child(_gongti_lbl)
	_status_row = HFlowContainer.new()
	_status_row.name = "HeroStatusRow"
	_status_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status_row.add_theme_constant_override("h_separation", 4)
	pc_v.add_child(_status_row)
	_relic_row = HFlowContainer.new()
	_relic_row.name = "HudRelicPassiveRow"
	_relic_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_relic_row.add_theme_constant_override("h_separation", 4)
	_relic_row.add_theme_constant_override("v_separation", 2)
	pc_v.add_child(_relic_row)

	# Bottom-center: skill dock
	_dock_panel = PanelContainer.new()
	_dock_panel.name = "SkillDockPanel"
	_dock_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dock_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_dock_panel.anchor_left = 0.5
	_dock_panel.anchor_right = 0.5
	_dock_panel.anchor_top = 1.0
	_dock_panel.anchor_bottom = 1.0
	_dock_panel.offset_top = -132
	_dock_panel.offset_bottom = -10
	_dock_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_dock_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	add_child(_dock_panel)
	var dock_v := VBoxContainer.new()
	dock_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dock_v.alignment = BoxContainer.ALIGNMENT_END
	dock_v.add_theme_constant_override("separation", 4)
	_dock_panel.add_child(dock_v)
	_practice_bar = HBoxContainer.new()
	_practice_bar.name = "PracticeArtsBar"
	_practice_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	_practice_bar.add_theme_constant_override("separation", 6)
	_practice_bar.visible = false
	dock_v.add_child(_practice_bar)
	_tianshu_bar = HBoxContainer.new()
	_tianshu_bar.name = "TianshuBar"
	_tianshu_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	_tianshu_bar.add_theme_constant_override("separation", 6)
	_tianshu_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dock_v.add_child(_tianshu_bar)
	_forecast_lbl = _label("", 12, SUMI_INK)
	_forecast_lbl.name = "HudForecastLabel"
	_forecast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_forecast_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_forecast_lbl.custom_minimum_size.x = 460
	_forecast_panel = PanelContainer.new()
	_forecast_panel.name = "HudForecastPanel"
	_forecast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_forecast_panel.add_theme_stylebox_override("panel", _mist_style(Color(0.97, 0.95, 0.91, 0.76), BRD_CELADON, 8, 1, 8.0, 8.0, 4.0, 4.0))
	_forecast_panel.add_child(_forecast_lbl)
	dock_v.add_child(_forecast_panel)
	_skill_dock = HBoxContainer.new()
	_skill_dock.name = "SkillDock"
	_skill_dock.alignment = BoxContainer.ALIGNMENT_CENTER
	_skill_dock.add_theme_constant_override("separation", 10)
	_skill_dock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dock_v.add_child(_skill_dock)

	# Right-bottom: Song scroll & jade pill actions
	_action_box = VBoxContainer.new()
	_action_box.name = "HudActionBox"
	_action_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_action_box.add_theme_constant_override("separation", 5)
	_action_box.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_action_box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_action_box.anchor_left = 1.0
	_action_box.anchor_right = 1.0
	_action_box.anchor_top = 1.0
	_action_box.anchor_bottom = 1.0
	_action_box.offset_left = -348
	_action_box.offset_right = -14
	_action_box.offset_top = -156
	_action_box.offset_bottom = -12
	_action_box.alignment = BoxContainer.ALIGNMENT_END
	add_child(_action_box)
	_elixir_menu = VBoxContainer.new()
	_elixir_menu.name = "HudElixirMenu"
	_elixir_menu.visible = false
	_elixir_menu.add_theme_constant_override("separation", 3)
	_action_box.add_child(_elixir_menu)
	_util_row = HBoxContainer.new()
	_util_row.name = "HudUtilityRow"
	_util_row.alignment = BoxContainer.ALIGNMENT_END
	_util_row.add_theme_constant_override("separation", 4)
	_undo_btn = _diamond_button("撤步[Z]", "HudUndoMoveButton", func() -> void:
		if controller != null:
			controller.call("undo_hero_move")
	)
	_undo_btn.custom_minimum_size = Vector2(68, 28)
	_undo_btn.add_theme_font_size_override("font_size", 13)
	_apply_pill_btn_skin(_undo_btn, false)
	_util_row.add_child(_undo_btn)
	_undo_turn_btn = _diamond_button("重拍", "HudUndoTurnButton", func() -> void:
		if controller != null:
			controller.call("undo_turn_snapshot")
	)
	_undo_turn_btn.custom_minimum_size = Vector2(56, 28)
	_undo_turn_btn.add_theme_font_size_override("font_size", 13)
	_undo_turn_btn.tooltip_text = "回退至本回合起手状态重新走位出招（快捷键 Backspace / Shift+Z）"
	_apply_pill_btn_skin(_undo_turn_btn, false)
	_util_row.add_child(_undo_turn_btn)
	_facing_btn = _diamond_button("转向[Q]", "HudFacingButton", func() -> void:
		if controller != null:
			controller.call("_flip_active_hero_facing")
	)
	_facing_btn.custom_minimum_size = Vector2(68, 28)
	_facing_btn.add_theme_font_size_override("font_size", 13)
	_apply_pill_btn_skin(_facing_btn, false)
	_util_row.add_child(_facing_btn)
	_weapon_swap_btn = _diamond_button("换兵[E]", "HudWeaponSwapButton", func() -> void:
		if controller != null and controller.has_method("toggle_active_heroine_weapon"):
			controller.call("toggle_active_heroine_weapon")
	)
	_weapon_swap_btn.custom_minimum_size = Vector2(76, 28)
	_weapon_swap_btn.add_theme_font_size_override("font_size", 13)
	_weapon_swap_btn.tooltip_text = "切换当前女侠主战兵刃套路（快捷键 E）"
	_weapon_swap_btn.visible = false
	_apply_pill_btn_skin(_weapon_swap_btn, true)
	_util_row.add_child(_weapon_swap_btn)
	_action_box.add_child(_util_row)
	_elixir_btn = _diamond_button("服药 [7/8/9]", "HudElixirButton", func() -> void:
		_elixir_menu.visible = not _elixir_menu.visible
	)
	_elixir_btn.custom_minimum_size = Vector2(200, 34)
	_elixir_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
	_elixir_btn.add_theme_font_size_override("font_size", 14)
	_apply_scroll_btn_skin(_elixir_btn, false)
	_action_box.add_child(_elixir_btn)
	_meditate_btn = _diamond_button("调息 [Space]", "HudMeditateButton", func() -> void:
		if controller != null:
			controller.call("end_hero_turn_with_meditation")
	)
	_meditate_btn.custom_minimum_size = Vector2(200, 42)
	_meditate_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
	_apply_scroll_btn_skin(_meditate_btn, true)
	_action_box.add_child(_meditate_btn)

	# Hover inspector
	_hover_card = PanelContainer.new()
	_hover_card.name = "HoverInspectCard"
	_hover_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hover_card.add_theme_stylebox_override("panel", _mist_style(Color(0.97, 0.95, 0.91, 0.84), BRD_CELADON, 10, 1, 12.0, 12.0, 8.0, 8.0))
	_hover_card.anchor_left = 1.0
	_hover_card.anchor_right = 1.0
	_hover_card.offset_left = -270
	_hover_card.offset_right = -14
	_hover_card.offset_top = 96
	_hover_card.visible = false
	var hov_row := HBoxContainer.new()
	hov_row.name = "HoverCardRow"
	hov_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hov_row.add_theme_constant_override("separation", 8)
	_hover_card.add_child(hov_row)
	_hover_portrait = TextureRect.new()
	_hover_portrait.name = "HoverUnitPortrait"
	_hover_portrait.custom_minimum_size = Vector2(52, 56)
	_hover_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_hover_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_hover_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hover_portrait.visible = false
	hov_row.add_child(_hover_portrait)
	_hover_lbl = _label("", 13, INK_PRIMARY)
	_hover_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hover_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hov_row.add_child(_hover_lbl)
	add_child(_hover_card)

	# Mid-top collapsible tactical guide panel [H]
	_guide_panel = PanelContainer.new()
	_guide_panel.name = "BattleTacticalGuideCard"
	_guide_panel.visible = false
	_guide_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_guide_panel.anchor_left = 0.5
	_guide_panel.anchor_right = 0.5
	_guide_panel.offset_left = -300
	_guide_panel.offset_right = 300
	_guide_panel.offset_top = 92
	_guide_panel.z_index = 26
	_guide_panel.add_theme_stylebox_override("panel", _mist_style(Color(0.97, 0.95, 0.91, 0.90), Color("#bfa05a"), 12, 1, 14.0, 14.0, 12.0, 12.0))
	var gv := VBoxContainer.new()
	gv.add_theme_constant_override("separation", 6)
	_guide_panel.add_child(gv)
	var g_hdr := HBoxContainer.new()
	var g_title := _label("战棋要诀与快捷键", 16, Color("#75511b"))
	g_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g_hdr.add_child(g_title)
	var g_close := Button.new()
	g_close.name = "HudHelpCloseButton"
	g_close.text = "收起 [H]"
	g_close.focus_mode = Control.FOCUS_NONE
	g_close.custom_minimum_size = Vector2(76, 26)
	g_close.add_theme_font_size_override("font_size", 14)
	_apply_pill_btn_skin(g_close, false)
	g_close.pressed.connect(toggle_tactical_guide)
	g_hdr.add_child(g_close)
	gv.add_child(g_hdr)
	_guide_lbl = _label("", 13, Color("#252c28"))
	_guide_lbl.name = "BattleTacticalGuideLabel"
	_guide_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	gv.add_child(_guide_lbl)
	add_child(_guide_panel)

	# Top-mid turn transition banner (placed cleanly below TurnOrderBar)
	_turn_banner = PanelContainer.new()
	_turn_banner.name = "TurnBanner"
	_turn_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_turn_banner.visible = false
	_turn_banner.anchor_left = 0.5
	_turn_banner.anchor_right = 0.5
	_turn_banner.offset_top = 108
	_turn_banner.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_turn_banner.add_theme_stylebox_override("panel", _mist_style(Color(0.97, 0.95, 0.91, 0.88), BRD_OCHRE, 10, 1, 12.0, 12.0, 6.0, 6.0))
	_turn_banner_lbl = _label("", 15, INK_JADE)
	_turn_banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_turn_banner_lbl.custom_minimum_size.x = 240
	_turn_banner.add_child(_turn_banner_lbl)
	add_child(_turn_banner)

	_puzzle_banner = PanelContainer.new()
	_puzzle_banner.name = "PuzzleGoalBanner"
	_puzzle_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_puzzle_banner.visible = false
	_puzzle_banner.anchor_left = 0.5
	_puzzle_banner.anchor_right = 0.5
	_puzzle_banner.offset_left = -310
	_puzzle_banner.offset_right = 310
	_puzzle_banner.offset_top = 108
	_puzzle_banner.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_puzzle_banner.add_theme_stylebox_override("panel", _mist_style(Color(0.99, 0.95, 0.86, 0.86), BRD_OCHRE, 10, 1, 10.0, 10.0, 5.0, 5.0))
	_puzzle_banner_lbl = _label("", 12, INK_OCHRE)
	_puzzle_banner_lbl.name = "PuzzleGoalLabel"
	_puzzle_banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_puzzle_banner_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_puzzle_banner.add_child(_puzzle_banner_lbl)
	add_child(_puzzle_banner)

	_coach_banner = PanelContainer.new()
	_coach_banner.name = "FirstBattleCoachBanner"
	_coach_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_coach_banner.visible = false
	_coach_banner.anchor_left = 0.5
	_coach_banner.anchor_right = 0.5
	_coach_banner.offset_left = -310
	_coach_banner.offset_right = 310
	_coach_banner.offset_top = 148
	_coach_banner.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_coach_banner.add_theme_stylebox_override("panel", _mist_style(Color(0.98, 0.96, 0.89, 0.90), BRD_JADE, 10, 1, 12.0, 10.0, 5.0, 5.0))
	var coach_row := HBoxContainer.new()
	coach_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coach_row.add_theme_constant_override("separation", 10)
	_coach_banner.add_child(coach_row)
	_coach_banner_lbl = _label("", 12, INK_JADE)
	_coach_banner_lbl.name = "FirstBattleCoachLabel"
	_coach_banner_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_coach_banner_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	coach_row.add_child(_coach_banner_lbl)
	_coach_dismiss_btn = Button.new()
	_coach_dismiss_btn.name = "FirstBattleCoachDismissBtn"
	_coach_dismiss_btn.text = "不再提示"
	_coach_dismiss_btn.focus_mode = Control.FOCUS_NONE
	_coach_dismiss_btn.custom_minimum_size = Vector2(68, 24)
	_coach_dismiss_btn.add_theme_font_size_override("font_size", 13)
	_apply_pill_btn_skin(_coach_dismiss_btn, false, INK_OCHRE, INK_VERMILION)
	_coach_dismiss_btn.pressed.connect(func() -> void:
		if controller != null and is_instance_valid(controller) and controller.has_method("dismiss_first_battle_coach"):
			controller.call("dismiss_first_battle_coach")
	)
	coach_row.add_child(_coach_dismiss_btn)
	add_child(_coach_banner)

	_dual_boss_bar = PanelContainer.new()
	_dual_boss_bar.name = "DualBossPhaseBar"
	_dual_boss_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dual_boss_bar.visible = false
	_dual_boss_bar.anchor_left = 0.5
	_dual_boss_bar.anchor_right = 0.5
	_dual_boss_bar.offset_left = -335
	_dual_boss_bar.offset_right = 335
	_dual_boss_bar.offset_top = 86
	_dual_boss_bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_dual_boss_bar.add_theme_stylebox_override("panel", _mist_style(ROSE_MIST, BRD_ROSE, 10, 1, 10.0, 10.0, 5.0, 5.0))
	_dual_boss_lbl = _label("", 12, INK_VERMILION)
	_dual_boss_lbl.name = "DualBossPhaseLabel"
	_dual_boss_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dual_boss_bar.add_child(_dual_boss_lbl)
	add_child(_dual_boss_bar)

	_break_stamp = PanelContainer.new()
	_break_stamp.name = "BreakImpactStamp"
	_break_stamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_break_stamp.visible = false
	_break_stamp.z_index = 42
	_break_stamp.anchor_left = 0.5
	_break_stamp.anchor_right = 0.5
	_break_stamp.anchor_top = 0.5
	_break_stamp.anchor_bottom = 0.5
	_break_stamp.offset_left = -210
	_break_stamp.offset_right = 210
	_break_stamp.offset_top = -188
	_break_stamp.offset_bottom = -96
	_break_stamp.add_theme_stylebox_override("panel", _panel_style(Color(0.20, 0.05, 0.05, 0.94), Color("#ffe27a"), 10, 2, 10))
	var bs_row := HBoxContainer.new()
	bs_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bs_row.alignment = BoxContainer.ALIGNMENT_CENTER
	bs_row.add_theme_constant_override("separation", 10)
	_break_stamp.add_child(bs_row)
	_break_target_portrait = TextureRect.new()
	_break_target_portrait.name = "BreakTargetPortrait"
	_break_target_portrait.custom_minimum_size = Vector2(46, 46)
	_break_target_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_break_target_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_break_target_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_break_target_portrait.visible = false
	bs_row.add_child(_break_target_portrait)
	var bsv := VBoxContainer.new()
	bsv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bsv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bsv.alignment = BoxContainer.ALIGNMENT_CENTER
	bsv.add_theme_constant_override("separation", 3)
	bs_row.add_child(bsv)
	_break_stamp_title = _label("破招断势！", 26, Color("#ffe48a"))
	_break_stamp_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_break_stamp_title.add_theme_color_override("font_shadow_color", Color(0.02, 0.02, 0.02, 0.92))
	_break_stamp_title.add_theme_constant_override("shadow_offset_x", 2)
	_break_stamp_title.add_theme_constant_override("shadow_offset_y", 2)
	bsv.add_child(_break_stamp_title)
	_break_stamp_sub = _label("", 13, Color("#ffd6c8"))
	_break_stamp_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bsv.add_child(_break_stamp_sub)
	add_child(_break_stamp)

	_banter_bubble = PanelContainer.new()
	_banter_bubble.name = "BattleBanterBubble"
	_banter_bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banter_bubble.visible = false
	_banter_bubble.z_index = 38
	_banter_bubble.anchor_left = 0.5
	_banter_bubble.anchor_right = 0.5
	_banter_bubble.offset_left = -260
	_banter_bubble.offset_right = 260
	_banter_bubble.offset_top = 104
	_banter_bubble.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_banter_bubble.add_theme_stylebox_override("panel", _mist_style(Color(0.98, 0.95, 0.89, 0.94), Color(0.76, 0.62, 0.34, 0.86), 10, 2, 12.0, 12.0, 8.0, 8.0))
	var b_row := HBoxContainer.new()
	b_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b_row.add_theme_constant_override("separation", 10)
	_banter_bubble.add_child(b_row)
	_banter_portrait = TextureRect.new()
	_banter_portrait.name = "BattleBanterPortrait"
	_banter_portrait.custom_minimum_size = Vector2(48, 48)
	_banter_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_banter_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_banter_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b_row.add_child(_banter_portrait)
	var b_col := VBoxContainer.new()
	b_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_col.add_theme_constant_override("separation", 3)
	b_row.add_child(b_col)
	var b_hdr := HBoxContainer.new()
	b_hdr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b_hdr.add_theme_constant_override("separation", 6)
	b_col.add_child(b_hdr)
	_banter_speaker_lbl = _label("", 12, INK_VERMILION)
	_banter_speaker_lbl.name = "BattleBanterSpeakerLabel"
	_banter_speaker_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_banter_speaker_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b_hdr.add_child(_banter_speaker_lbl)
	_banter_mood_badge = PanelContainer.new()
	_banter_mood_badge.name = "BattleBanterMoodBadge"
	_banter_mood_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banter_mood_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_banter_mood_badge.add_theme_stylebox_override("panel", _mist_style(Color(0.98, 0.90, 0.87, 0.92), BRD_ROSE, 6, 1, 6.0, 6.0, 1.0, 1.0))
	_banter_mood_lbl = _label("正色", 11, INK_VERMILION)
	_banter_mood_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banter_mood_badge.add_child(_banter_mood_lbl)
	b_hdr.add_child(_banter_mood_badge)
	_banter_body_lbl = _label("", 13, SUMI_INK)
	_banter_body_lbl.name = "BattleBanterBodyLabel"
	_banter_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_banter_body_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b_col.add_child(_banter_body_lbl)
	add_child(_banter_bubble)

	# Mid-top companion combo cut-in banner (floating above central fighters)
	_cutin_panel = PanelContainer.new()
	_cutin_panel.name = "ComboCutinOverlay"
	_cutin_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cutin_panel.visible = false
	_cutin_panel.z_index = 41
	_cutin_panel.anchor_left = 0.5
	_cutin_panel.anchor_right = 0.5
	_cutin_panel.anchor_top = 0.0
	_cutin_panel.anchor_bottom = 0.0
	_cutin_panel.offset_left = -280
	_cutin_panel.offset_right = 280
	_cutin_panel.offset_top = 136
	_cutin_panel.offset_bottom = 232
	_cutin_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.16, 0.08, 0.14, 0.88), Color("#ffe48a"), 12, 2, 10))
	var cut_row := HBoxContainer.new()
	cut_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cut_row.add_theme_constant_override("separation", 12)
	_cutin_panel.add_child(cut_row)
	_cutin_hero_rect = TextureRect.new()
	_cutin_hero_rect.custom_minimum_size = Vector2(72, 84)
	_cutin_hero_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cutin_hero_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_cutin_hero_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cut_row.add_child(_cutin_hero_rect)
	var cut_mid := VBoxContainer.new()
	cut_mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cut_mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cut_mid.alignment = BoxContainer.ALIGNMENT_CENTER
	cut_row.add_child(cut_mid)
	_cutin_title = _label("", 22, Color("#ffe596"))
	_cutin_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cut_mid.add_child(_cutin_title)
	_cutin_sub = _label("", 13, Color("#fff4d2"))
	_cutin_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cutin_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cut_mid.add_child(_cutin_sub)
	_cutin_ally_rect = TextureRect.new()
	_cutin_ally_rect.custom_minimum_size = Vector2(72, 84)
	_cutin_ally_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cutin_ally_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_cutin_ally_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cut_row.add_child(_cutin_ally_rect)
	add_child(_cutin_panel)

	# Mid-top Calligraphy Skill Cut-In Banner (non-blocking)
	_skill_banner = PanelContainer.new()
	_skill_banner.name = "SkillCalligraphyBanner"
	_skill_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_skill_banner.visible = false
	_skill_banner.anchor_left = 0.5
	_skill_banner.anchor_right = 0.5
	_skill_banner.anchor_top = 0.0
	_skill_banner.offset_left = -220
	_skill_banner.offset_right = 220
	_skill_banner.offset_top = 128
	_skill_banner.offset_bottom = 188
	_skill_banner.add_theme_stylebox_override("panel", _mist_style(XUAN_MIST_POPOVER, BRD_OCHRE, 10, 1, 10.0, 10.0, 6.0, 6.0))
	var srow := HBoxContainer.new()
	srow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	srow.add_theme_constant_override("separation", 10)
	_skill_banner.add_child(srow)
	_skill_banner_seal = _label("剑", 18, Color("#fff8e4"))
	var seal_box := PanelContainer.new()
	seal_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	seal_box.add_theme_stylebox_override("panel", _panel_style(Color("#9a3024"), Color("#d8b668"), 6, 1, 6))
	seal_box.add_child(_skill_banner_seal)
	srow.add_child(seal_box)
	_skill_banner_portrait = TextureRect.new()
	_skill_banner_portrait.name = "SkillBannerPortrait"
	_skill_banner_portrait.custom_minimum_size = Vector2(44, 44)
	_skill_banner_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_skill_banner_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_skill_banner_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_skill_banner_portrait.visible = false
	srow.add_child(_skill_banner_portrait)
	var stxt := VBoxContainer.new()
	stxt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stxt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	srow.add_child(stxt)
	_skill_banner_actor = _label("", 12, INK_SECONDARY)
	stxt.add_child(_skill_banner_actor)
	_skill_banner_title = _label("", 22, INK_PRIMARY)
	stxt.add_child(_skill_banner_title)
	add_child(_skill_banner)

	# Upper-sky Song-Ink Water-Wash Scroll Cut-in Overlay (above central fighters)
	_dramatic_panel = PanelContainer.new()
	_dramatic_panel.name = "DramaticCutinOverlay"
	_dramatic_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dramatic_panel.visible = false
	_dramatic_panel.z_index = 40
	_dramatic_panel.anchor_left = 0.16
	_dramatic_panel.anchor_right = 0.84
	_dramatic_panel.anchor_top = 0.0
	_dramatic_panel.anchor_bottom = 0.0
	_dramatic_panel.offset_left = 0
	_dramatic_panel.offset_right = 0
	_dramatic_panel.offset_top = 136
	_dramatic_panel.offset_bottom = 240
	_dramatic_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.05, 0.07, 0.08, 0.84), Color("#d8b668"), 12, 2, 0))
	var dram_v := VBoxContainer.new()
	dram_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dram_v.add_theme_constant_override("separation", 0)
	_dramatic_panel.add_child(dram_v)

	_dramatic_top_rule = ColorRect.new()
	_dramatic_top_rule.name = "CutinTopRule"
	_dramatic_top_rule.custom_minimum_size = Vector2(0, 2)
	_dramatic_top_rule.color = Color("#ffe38a")
	_dramatic_top_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dram_v.add_child(_dramatic_top_rule)

	var dram_mid_margin := MarginContainer.new()
	dram_mid_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dram_mid_margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dram_mid_margin.add_theme_constant_override("margin_left", 20)
	dram_mid_margin.add_theme_constant_override("margin_right", 20)
	dram_mid_margin.add_theme_constant_override("margin_top", 4)
	dram_mid_margin.add_theme_constant_override("margin_bottom", 4)
	dram_v.add_child(dram_mid_margin)

	var dram_row := HBoxContainer.new()
	dram_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dram_row.alignment = BoxContainer.ALIGNMENT_CENTER
	dram_row.add_theme_constant_override("separation", 14)
	dram_mid_margin.add_child(dram_row)

	_dramatic_left_rect = TextureRect.new()
	_dramatic_left_rect.name = "CutinLeftPortrait"
	_dramatic_left_rect.custom_minimum_size = Vector2(84, 92)
	_dramatic_left_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_dramatic_left_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_dramatic_left_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dram_row.add_child(_dramatic_left_rect)

	_dramatic_seal_box = PanelContainer.new()
	_dramatic_seal_box.name = "CutinSealFrame"
	_dramatic_seal_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dramatic_seal_box.custom_minimum_size = Vector2(46, 46)
	_dramatic_seal_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_dramatic_seal_box.rotation_degrees = -6.0
	_dramatic_seal_box.add_theme_stylebox_override("panel", _panel_style(Color("#9e241b"), Color("#ffe18c"), 8, 2, 6))
	_dramatic_seal_lbl = _label("天书", 17, Color("#fff5d6"))
	_dramatic_seal_lbl.name = "CutinSealLabel"
	_dramatic_seal_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dramatic_seal_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_dramatic_seal_box.add_child(_dramatic_seal_lbl)
	dram_row.add_child(_dramatic_seal_box)

	var dram_col := VBoxContainer.new()
	dram_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dram_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dram_col.alignment = BoxContainer.ALIGNMENT_CENTER
	dram_col.add_theme_constant_override("separation", 2)
	dram_row.add_child(dram_col)

	_dramatic_eyebrow_lbl = _label("【天书绝学 · 蜀山真诀】", 12, Color("#d4ccb8"))
	_dramatic_eyebrow_lbl.name = "CutinEyebrowLabel"
	_dramatic_eyebrow_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dram_col.add_child(_dramatic_eyebrow_lbl)

	_dramatic_title_lbl = _label("", 25, Color("#fff2bd"))
	_dramatic_title_lbl.name = "CutinTitleLabel"
	_dramatic_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dramatic_title_lbl.add_theme_color_override("font_shadow_color", Color(0.02, 0.02, 0.02, 0.90))
	_dramatic_title_lbl.add_theme_constant_override("shadow_offset_x", 2)
	_dramatic_title_lbl.add_theme_constant_override("shadow_offset_y", 2)
	dram_col.add_child(_dramatic_title_lbl)

	_dramatic_brush_rule = ColorRect.new()
	_dramatic_brush_rule.name = "CutinBrushRule"
	_dramatic_brush_rule.custom_minimum_size = Vector2(240, 2)
	_dramatic_brush_rule.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_dramatic_brush_rule.color = Color("#ffe38a")
	_dramatic_brush_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dram_col.add_child(_dramatic_brush_rule)

	_dramatic_sub_lbl = _label("", 13, Color("#ebe3cf"))
	_dramatic_sub_lbl.name = "CutinSubLabel"
	_dramatic_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dramatic_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dram_col.add_child(_dramatic_sub_lbl)

	_dramatic_right_rect = TextureRect.new()
	_dramatic_right_rect.name = "CutinRightPortrait"
	_dramatic_right_rect.custom_minimum_size = Vector2(84, 92)
	_dramatic_right_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_dramatic_right_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_dramatic_right_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dram_row.add_child(_dramatic_right_rect)

	_dramatic_bot_rule = ColorRect.new()
	_dramatic_bot_rule.name = "CutinBottomRule"
	_dramatic_bot_rule.custom_minimum_size = Vector2(0, 2)
	_dramatic_bot_rule.color = Color("#ffe38a")
	_dramatic_bot_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dram_v.add_child(_dramatic_bot_rule)

	add_child(_dramatic_panel)

	# Visual Post-Battle Settlement Scroll (破阵捷报 / 暂退复盘)
	_settlement_panel = PanelContainer.new()
	_settlement_panel.name = "BattleSettlementScroll"
	_settlement_panel.visible = false
	_settlement_panel.z_index = 45
	_settlement_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_settlement_panel.anchor_left = 0.5
	_settlement_panel.anchor_top = 0.5
	_settlement_panel.anchor_right = 0.5
	_settlement_panel.anchor_bottom = 0.5
	_settlement_panel.offset_left = -380
	_settlement_panel.offset_right = 380
	_settlement_panel.offset_top = -184
	_settlement_panel.offset_bottom = 184
	_settlement_panel.add_theme_stylebox_override("panel", _tex_style(TEX_VICTORY_SCROLL, 200, 96, 36, 36, 174, 48, 24, 24, Color.WHITE, Color(0.08, 0.13, 0.11, 0.96), GOLD_BRIGHT, 12))
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 10)
	_settlement_panel.add_child(sv)

	var s_hdr := HBoxContainer.new()
	s_hdr.add_theme_constant_override("separation", 12)
	sv.add_child(s_hdr)
	_settlement_grade_box = PanelContainer.new()
	_settlement_grade_box.custom_minimum_size = Vector2(64, 52)
	_settlement_grade_box.add_theme_stylebox_override("panel", _panel_style(Color("#9e2b22"), Color("#ffd87d"), 8, 2, 6))
	_settlement_grade_lbl = _label("甲上", 22, Color("#fff5d8"))
	_settlement_grade_lbl.name = "SettlementGradeSeal"
	_settlement_grade_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_settlement_grade_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_settlement_grade_box.add_child(_settlement_grade_lbl)
	s_hdr.add_child(_settlement_grade_box)

	var s_title_col := VBoxContainer.new()
	s_title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s_title_col.alignment = BoxContainer.ALIGNMENT_CENTER
	s_title_col.add_theme_constant_override("separation", 2)
	s_hdr.add_child(s_title_col)
	_settlement_title_lbl = _label("破阵捷报", 22, SUMI_INK)
	_settlement_title_lbl.name = "SettlementTitleLabel"
	s_title_col.add_child(_settlement_title_lbl)
	_settlement_sub_lbl = _label("", 13, INK_MUTED)
	_settlement_sub_lbl.name = "SettlementSubLabel"
	_settlement_sub_lbl.clip_text = true
	s_title_col.add_child(_settlement_sub_lbl)

	_settlement_vitals_row = HBoxContainer.new()
	_settlement_vitals_row.name = "SettlementVitalsRow"
	_settlement_vitals_row.add_theme_constant_override("separation", 10)
	sv.add_child(_settlement_vitals_row)

	_settlement_stats_row = HBoxContainer.new()
	_settlement_stats_row.name = "SettlementStatsRow"
	_settlement_stats_row.add_theme_constant_override("separation", 8)
	sv.add_child(_settlement_stats_row)

	_settlement_challenges_row = HBoxContainer.new()
	_settlement_challenges_row.name = "SettlementChallengesRow"
	_settlement_challenges_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_settlement_challenges_row.add_theme_constant_override("separation", 10)
	sv.add_child(_settlement_challenges_row)

	if is_instance_valid(_courtyard_tip) or _wentian_trial:
		_mentor_review_jump = Button.new()
		_mentor_review_jump.name = "SettlementKeyBeat"
		_mentor_review_jump.custom_minimum_size.y = 44
		_mentor_review_jump.add_theme_font_size_override("font_size", 17)
		_apply_pill_btn_skin(_mentor_review_jump, false)
		_mentor_review_jump.pressed.connect(battle_view.open_wentian_moment if _wentian_trial else battle_view.open_mentor_moment)
		sv.add_child(_mentor_review_jump)

	var s_btn_row := HBoxContainer.new()
	s_btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	s_btn_row.add_theme_constant_override("separation", 10)
	sv.add_child(s_btn_row)
	var dismiss_b := Button.new()
	dismiss_b.name = "SettlementDismissBtn"
	dismiss_b.text = "观战复盘"
	dismiss_b.focus_mode = Control.FOCUS_NONE
	dismiss_b.custom_minimum_size = Vector2(114, 44)
	dismiss_b.add_theme_font_size_override("font_size", 16)
	_apply_scroll_btn_skin(dismiss_b, false)
	dismiss_b.pressed.connect(hide_battle_settlement)
	s_btn_row.add_child(dismiss_b)

	var leave_b := Button.new()
	leave_b.name = "SettlementLeaveBtn"
	leave_b.text = "收剑结算"
	leave_b.focus_mode = Control.FOCUS_NONE
	leave_b.custom_minimum_size = Vector2(128, 44)
	leave_b.add_theme_font_size_override("font_size", 17)
	_apply_scroll_btn_skin(leave_b, true)
	leave_b.pressed.connect(func() -> void:
		hide_battle_settlement()
		if controller != null and controller.has_method("request_leave_battle"):
			controller.call("request_leave_battle", true)
	)
	s_btn_row.add_child(leave_b)

	var rematch_b := Button.new()
	rematch_b.name = "SettlementRematchBtn"
	rematch_b.text = "再战此局"
	rematch_b.focus_mode = Control.FOCUS_NONE
	rematch_b.custom_minimum_size = Vector2(110, 44)
	rematch_b.add_theme_font_size_override("font_size", 16)
	_apply_pill_btn_skin(rematch_b, false)
	rematch_b.pressed.connect(func() -> void:
		hide_battle_settlement()
		if controller != null and controller.has_method("request_rematch_battle"):
			controller.call("request_rematch_battle", false)
	)
	s_btn_row.add_child(rematch_b)

	var build_rematch_b := Button.new()
	build_rematch_b.name = "SettlementBuildRematchBtn"
	build_rematch_b.text = "配装再战"
	build_rematch_b.focus_mode = Control.FOCUS_NONE
	build_rematch_b.custom_minimum_size = Vector2(110, 38)
	build_rematch_b.add_theme_font_size_override("font_size", 16)
	_apply_pill_btn_skin(build_rematch_b, false)
	build_rematch_b.pressed.connect(func() -> void:
		hide_battle_settlement()
		if controller != null and controller.has_method("request_rematch_battle"):
			controller.call("request_rematch_battle", true)
	)
	s_btn_row.add_child(build_rematch_b)
	add_child(_settlement_panel)

	if not resized.is_connected(_apply_responsive_hud):
		resized.connect(_apply_responsive_hud)
	_apply_responsive_hud()


func _apply_responsive_hud() -> void:
	if not is_instance_valid(_portrait_card):
		return
	var vp := get_viewport_rect().size
	var vp_w := size.x if size.x > 0.0 else vp.x
	var vp_h := size.y if size.y > 0.0 else vp.y
	var portrait := vp_w > 0.0 and vp_h > vp_w
	var narrow := (vp_w > 0.0 and vp_w < 1120.0) or (vp_h > 0.0 and vp_h < 520.0) or portrait or bool(SettingsStore.get_val("compact_hud", false))
	var half_bar := minf(310.0, maxf(184.0, vp_w * 0.46)) if vp_w > 0.0 else 310.0
	var half_guide := minf(260.0 if narrow else 300.0, maxf(188.0, vp_w * 0.46)) if vp_w > 0.0 else (260.0 if narrow else 300.0)
	var half_settle := minf(380.0, maxf(196.0, vp_w * 0.47)) if vp_w > 0.0 else 380.0
	if is_instance_valid(_dual_boss_bar):
		_dual_boss_bar.offset_left = -half_bar
		_dual_boss_bar.offset_right = half_bar
		_dual_boss_bar.offset_top = 114 if portrait else 86
	if is_instance_valid(_puzzle_banner):
		_puzzle_banner.offset_left = -half_bar
		_puzzle_banner.offset_right = half_bar
		_puzzle_banner.offset_top = 114 if portrait else 86
	if is_instance_valid(_coach_banner):
		_coach_banner.offset_left = -half_bar
		_coach_banner.offset_right = half_bar
	if is_instance_valid(_guide_panel):
		_guide_panel.offset_left = -half_guide
		_guide_panel.offset_right = half_guide
		_guide_panel.offset_top = 116 if portrait else 92
	if is_instance_valid(_settlement_panel):
		_settlement_panel.offset_left = -half_settle
		_settlement_panel.offset_right = half_settle
	if portrait:
		_touch_cam_needed = true
		if is_instance_valid(_touch_cam_panel):
			_touch_cam_panel.offset_left = 8
			_touch_cam_panel.offset_top = 40
			_touch_cam_panel.visible = _hud_was_shown and _touch_cam_needed
		_terrain_panel.offset_left = 8
		_terrain_panel.offset_top = 114
		_top_panel.offset_top = 74
		_rb_panel.offset_left = -336
		_rb_panel.offset_right = -8
		_rb_panel.offset_top = 40
		_speed_btn.custom_minimum_size = Vector2(58, 28)
		if is_instance_valid(_auto_btn):
			_auto_btn.custom_minimum_size = Vector2(68, 28)
		if is_instance_valid(_tools_toggle_btn):
			_tools_toggle_btn.custom_minimum_size = Vector2(58, 28)
		if is_instance_valid(_tools_popover):
			_tools_popover.offset_top = 74
		_dock_panel.offset_top = -124
		_dock_panel.offset_bottom = -8
		_forecast_lbl.custom_minimum_size.x = minf(340.0, maxf(210.0, vp_w - 40.0))
		_skill_dock.add_theme_constant_override("separation", 6)
		_portrait_card.offset_left = 8
		_portrait_card.offset_right = minf(226.0, vp_w * 0.56) if vp_w > 0.0 else 218.0
		_portrait_card.offset_bottom = -132
		_portrait_card.offset_top = -238
		if is_instance_valid(_portrait_wrap):
			_portrait_wrap.custom_minimum_size = Vector2(54, 54)
		_hp_bar.custom_minimum_size = Vector2(72, 12)
		_qi_bar.custom_minimum_size = Vector2(72, 12)
		_name_lbl.add_theme_font_size_override("font_size", 16)
		_action_box.offset_left = -(minf(142.0, vp_w * 0.37) if vp_w > 0.0 else 142.0)
		_action_box.offset_right = -8
		_action_box.offset_bottom = -132
		_action_box.offset_top = -270
	elif narrow:
		_touch_cam_needed = (vp_w < 960.0)
		if is_instance_valid(_touch_cam_panel):
			_touch_cam_panel.offset_left = 8
			_touch_cam_panel.offset_top = 40
			_touch_cam_panel.visible = _hud_was_shown and _touch_cam_needed
		_terrain_panel.offset_left = 8
		_terrain_panel.offset_top = 76 if _touch_cam_needed else 44
		_portrait_card.offset_left = 8
		_portrait_card.offset_right = 246
		_portrait_card.offset_top = -124
		_portrait_card.offset_bottom = -8
		if is_instance_valid(_portrait_wrap):
			_portrait_wrap.custom_minimum_size = Vector2(64, 64)
		_hp_bar.custom_minimum_size = Vector2(78, 12)
		_qi_bar.custom_minimum_size = Vector2(78, 12)
		_name_lbl.add_theme_font_size_override("font_size", 16)
		_dock_panel.offset_top = -116
		_dock_panel.offset_bottom = -8
		_forecast_lbl.custom_minimum_size.x = minf(340.0, maxf(220.0, vp_w - 480.0))
		_skill_dock.add_theme_constant_override("separation", 6)
		_action_box.offset_left = -320
		_action_box.offset_right = -8
		_action_box.offset_top = -152
		_action_box.offset_bottom = -8
		_top_panel.offset_top = 38
		_rb_panel.offset_left = -346
		_rb_panel.offset_right = -8
		_rb_panel.offset_top = 40
		_speed_btn.custom_minimum_size = Vector2(82, 28)
		if is_instance_valid(_auto_btn):
			_auto_btn.custom_minimum_size = Vector2(76, 28)
		if is_instance_valid(_tools_toggle_btn):
			_tools_toggle_btn.custom_minimum_size = Vector2(64, 28)
		if is_instance_valid(_tools_popover):
			_tools_popover.offset_top = 74
	else:
		_touch_cam_needed = (vp_w > 0.0 and vp_w < 960.0)
		if is_instance_valid(_touch_cam_panel):
			_touch_cam_panel.offset_left = 12
			_touch_cam_panel.offset_top = 46
			_touch_cam_panel.visible = _hud_was_shown and _touch_cam_needed
		_terrain_panel.offset_left = 12
		_terrain_panel.offset_top = 82 if _touch_cam_needed else 46
		_portrait_card.offset_left = 12
		_portrait_card.offset_right = 318
		_portrait_card.offset_top = -128
		_portrait_card.offset_bottom = -12
		if is_instance_valid(_portrait_wrap):
			_portrait_wrap.custom_minimum_size = Vector2(74, 74)
		_hp_bar.custom_minimum_size = Vector2(102, 12)
		_qi_bar.custom_minimum_size = Vector2(102, 12)
		_name_lbl.add_theme_font_size_override("font_size", 17)
		_dock_panel.offset_top = -142
		_dock_panel.offset_bottom = -10
		_forecast_lbl.custom_minimum_size.x = 460
		_skill_dock.add_theme_constant_override("separation", 10)
		_action_box.offset_left = -348
		_action_box.offset_right = -14
		_action_box.offset_top = -156
		_action_box.offset_bottom = -12
		_top_panel.offset_top = 40
		_rb_panel.offset_left = -384
		_rb_panel.offset_right = -14
		_rb_panel.offset_top = 42
		_speed_btn.custom_minimum_size = Vector2(92, 28)
		if is_instance_valid(_auto_btn):
			_auto_btn.custom_minimum_size = Vector2(84, 28)
		if is_instance_valid(_tools_toggle_btn):
			_tools_toggle_btn.custom_minimum_size = Vector2(68, 28)
		if is_instance_valid(_tools_popover):
			_tools_popover.offset_top = 82
	if is_instance_valid(_elixir_btn):
		_elixir_btn.custom_minimum_size = Vector2(138, 40) if portrait else (Vector2(172, 34) if narrow else Vector2(182, 32))
	if is_instance_valid(_meditate_btn):
		_meditate_btn.custom_minimum_size = Vector2(138, 40) if portrait else (Vector2(172, 40) if narrow else Vector2(182, 40))
	if narrow != _is_narrow:
		_is_narrow = narrow
		if controller != null and is_instance_valid(controller):
			refresh()
	if is_instance_valid(_dramatic_panel):
		_dramatic_panel.anchor_left = 0.03 if portrait else (0.07 if narrow else 0.16)
		_dramatic_panel.anchor_right = 0.97 if portrait else (0.93 if narrow else 0.84)
		_dramatic_panel.offset_top = 124 if portrait else (98 if narrow else 136)
		_dramatic_panel.offset_bottom = 212 if portrait else (186 if narrow else 240)
		var p_sz := Vector2(58, 66) if portrait else (Vector2(66, 74) if narrow else Vector2(84, 92))
		if is_instance_valid(_dramatic_left_rect):
			_dramatic_left_rect.custom_minimum_size = p_sz
		if is_instance_valid(_dramatic_right_rect):
			_dramatic_right_rect.custom_minimum_size = p_sz
		if is_instance_valid(_dramatic_seal_box):
			_dramatic_seal_box.custom_minimum_size = Vector2(34, 34) if portrait else (Vector2(38, 38) if narrow else Vector2(46, 46))
		if is_instance_valid(_dramatic_seal_lbl):
			_dramatic_seal_lbl.add_theme_font_size_override("font_size", 15 if portrait else (16 if narrow else 19))
		if is_instance_valid(_dramatic_eyebrow_lbl):
			_dramatic_eyebrow_lbl.add_theme_font_size_override("font_size", 12 if portrait else (12 if narrow else 14))
		if is_instance_valid(_dramatic_title_lbl):
			_dramatic_title_lbl.add_theme_font_size_override("font_size", 19 if portrait else (19 if narrow else 25))
		if is_instance_valid(_dramatic_sub_lbl):
			_dramatic_sub_lbl.add_theme_font_size_override("font_size", 12 if portrait else (13 if narrow else 15))
		if is_instance_valid(_dramatic_brush_rule):
			_dramatic_brush_rule.custom_minimum_size = Vector2(110, 2) if portrait else (Vector2(160, 2) if narrow else Vector2(240, 2))
	if is_instance_valid(_cutin_panel):
		_cutin_panel.offset_left = -180 if portrait else -280
		_cutin_panel.offset_right = 180 if portrait else 280
		_cutin_panel.offset_top = 124 if portrait else (98 if narrow else 136)
		_cutin_panel.offset_bottom = 212 if portrait else (186 if narrow else 232)


func show_turn_banner(title: String, is_enemy := false) -> void:
	# The persistent round badge and lock card already identify the turn on the altar.
	if _wentian_trial:
		return
	if not is_instance_valid(_turn_banner) or not is_instance_valid(_turn_banner_lbl):
		return
	var col := INK_VERMILION if is_enemy else INK_JADE
	var brd := BRD_ROSE if is_enemy else BRD_OCHRE
	var bg := Color(0.98, 0.91, 0.89, 0.88) if is_enemy else Color(0.97, 0.95, 0.91, 0.88)
	_turn_banner.add_theme_stylebox_override("panel", _mist_style(bg, brd, 10, 1, 12.0, 12.0, 6.0, 6.0))
	_turn_banner_lbl.add_theme_color_override("font_color", col)
	_turn_banner_lbl.text = title
	_turn_banner.visible = true
	_turn_banner.modulate = Color(1, 1, 1, 1)
	if not is_inside_tree():
		return
	if _turn_banner_tween != null and _turn_banner_tween.is_valid():
		_turn_banner_tween.kill()
	_turn_banner_tween = create_tween()
	_turn_banner_tween.tween_interval(0.75)
	_turn_banner_tween.tween_property(_turn_banner, "modulate:a", 0.0, 0.35)
	_turn_banner_tween.tween_callback(func() -> void:
		if is_instance_valid(_turn_banner):
			_turn_banner.visible = false
	)


func flash_impact(col := Color("#ffd66b"), peak_alpha := 0.24, duration := 0.24) -> void:
	if not is_instance_valid(_impact_flash_rect):
		return
	_impact_flash_rect.color = Color(col.r, col.g, col.b, peak_alpha)
	_impact_flash_rect.visible = true
	if not is_inside_tree():
		return
	if _impact_flash_tween != null and _impact_flash_tween.is_valid():
		_impact_flash_tween.kill()
	_impact_flash_tween = create_tween()
	_impact_flash_tween.tween_property(_impact_flash_rect, "color:a", 0.0, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_impact_flash_tween.tween_callback(func() -> void:
		if is_instance_valid(_impact_flash_rect):
			_impact_flash_rect.visible = false
	)


static func heroine_duet_style(ally_id: String) -> String:
	if ally_id in ["chuxi", "fellow_chuxi"]:
		return "lotus_duet"
	if ally_id in ["hongying", "fellow_hongying"]:
		return "phoenix_duet"
	return ""


func show_combo_cutin(ally_id: String, title: String, subtitle: String) -> void:
	if not is_instance_valid(_cutin_panel):
		return
	_last_combo_cutin_ms = Time.get_ticks_msec()
	var yr_tier := int(_last_snapshot.get("year_bond_tier", 0))
	if yr_tier >= 2:
		flash_impact(Color("#ffdf73"), 0.28, 0.30)
	else:
		flash_impact(Color("#d8a6ff"), 0.22, 0.26)
	_cutin_hero_rect.texture = _texture_for("jiang", "fierce")
	_cutin_ally_rect.texture = _texture_for(ally_id if PORTRAITS.has(ally_id) else "tinglan", "fierce")
	var boosted := bool(_last_snapshot.get("bond_boosted", false))
	var yr_suffix := " · 四季情义共鸣" if yr_tier >= 2 else ""
	var duet := heroine_duet_style(ally_id)
	var duet_prefix := ""
	if duet == "lotus_duet":
		duet_prefix = "天心伞剑 · 听雨合璧 · "
		flash_impact(Color("#7ee8d4"), 0.26, 0.30)
	elif duet == "phoenix_duet":
		duet_prefix = "赤卫枪刀 · 烈火破阵 · "
		flash_impact(Color("#ff8a4a"), 0.28, 0.30)
	_cutin_title.text = duet_prefix + ("★ %s ★" % title.replace("★", "")) + (" · 情义倍增" if boosted else "") + yr_suffix
	var prefix_sub := "★ 蜀山四季同修情义加成！ " if yr_tier >= 2 else ("★ 同门机缘连携强化！ " if boosted else "")
	_cutin_sub.text = prefix_sub + subtitle
	if duet == "lotus_duet":
		_cutin_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.05, 0.18, 0.17, 0.95), Color("#f2a8c0"), 12, 2, 10))
	elif duet == "phoenix_duet":
		_cutin_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.24, 0.06, 0.04, 0.96), Color("#f4be42"), 12, 2, 10))
	elif boosted:
		_cutin_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.24, 0.08, 0.12, 0.96), Color("#ffdf73"), 12, 2, 10))
	else:
		_cutin_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.14, 0.09, 0.16, 0.95), Color("#b892ff"), 12, 2, 10))
	if _wentian_trial:
		_banter_bubble.hide()
		_dramatic_panel.hide()
		_break_stamp.hide()
	var duet_ink_col := Color("#7ee8d4") if duet == "lotus_duet" else (Color("#ff8a4a") if duet == "phoenix_duet" else Color("#ffdf73"))
	play_xuan_ink_domain_cutin(duet_ink_col, 1.80)
	_cutin_panel.visible = true
	if is_instance_valid(_skill_banner):
		if _skill_banner_tween != null and _skill_banner_tween.is_valid():
			_skill_banner_tween.kill()
		_skill_banner.visible = false
	_sync_coach_banner_visibility()
	_cutin_panel.modulate = Color(1, 1, 1, 1)
	if not is_inside_tree():
		return
	if _cutin_tween != null and _cutin_tween.is_valid():
		_cutin_tween.kill()
	_cutin_panel.pivot_offset = _cutin_panel.size * 0.5
	_cutin_panel.scale = Vector2(0.88, 0.88)
	_cutin_tween = create_tween()
	_cutin_tween.set_parallel(true)
	_cutin_tween.tween_property(_cutin_panel, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_cutin_tween.chain().tween_interval(1.05 if boosted else 0.88)
	_cutin_tween.chain().tween_property(_cutin_panel, "modulate:a", 0.0, 0.35)
	_cutin_tween.tween_callback(func() -> void:
		if is_instance_valid(_cutin_panel):
			_cutin_panel.visible = false
			_sync_coach_banner_visibility()
	)


func is_xuan_ink_domain_active() -> bool:
	return is_instance_valid(_ink_domain_veil) and _ink_domain_veil.visible


func play_xuan_ink_domain_cutin(accent_col: Color, duration_sec := 1.80) -> void:
	if not is_instance_valid(_ink_domain_veil) or _ink_domain_mat == null:
		return
	_ink_domain_mat.set_shader_parameter("accent_col", Vector3(accent_col.r, accent_col.g, accent_col.b))
	_ink_domain_mat.set_shader_parameter("progress", 0.0)
	_ink_domain_mat.set_shader_parameter("alpha_env", 1.0)
	_ink_domain_veil.visible = true
	if not is_inside_tree():
		return
	if _ink_domain_tween != null and _ink_domain_tween.is_valid():
		_ink_domain_tween.kill()
	var sweep_t := clampf(duration_sec * 0.42, 0.35, 0.85)
	var hold_t := clampf(duration_sec * 0.36, 0.35, 0.72)
	var fade_t := maxf(0.24, duration_sec - sweep_t - hold_t)
	_ink_domain_tween = create_tween()
	_ink_domain_tween.tween_method(func(v: float) -> void:
		if _ink_domain_mat != null:
			_ink_domain_mat.set_shader_parameter("progress", v)
	, 0.0, 1.0, sweep_t).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_ink_domain_tween.tween_interval(hold_t)
	_ink_domain_tween.tween_method(func(v: float) -> void:
		if _ink_domain_mat != null:
			_ink_domain_mat.set_shader_parameter("alpha_env", v)
	, 1.0, 0.0, fade_t).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_ink_domain_tween.tween_callback(func() -> void:
		if is_instance_valid(_ink_domain_veil):
			_ink_domain_veil.visible = false
	)


func show_dramatic_cutin(mode: String, actor_id: String, title: String, subtitle: String, seal_text := "天书") -> void:
	if not is_instance_valid(_dramatic_panel):
		return
	# Let a just-fired duet combo own the screen first; queue the dramatic banner right after it.
	var since_combo := Time.get_ticks_msec() - _last_combo_cutin_ms
	if since_combo < COMBO_CUTIN_HOLD_MS and is_inside_tree():
		get_tree().create_timer(float(COMBO_CUTIN_HOLD_MS - since_combo) / 1000.0).timeout.connect(
			show_dramatic_cutin.bind(mode, actor_id, title, subtitle, seal_text))
		return
	var is_dual_boss := mode == "dual_boss"
	flash_impact(Color("#ff785a") if mode in ["boss_awaken", "rival_sig", "dual_boss"] else Color("#ffd66b"), 0.28 if is_dual_boss else 0.25, 0.30 if is_dual_boss else 0.28)
	var is_boss := mode == "boss_awaken" or is_dual_boss
	var is_rival := mode == "rival_sig"
	var is_enemy_cutin := is_boss or is_rival
	var is_style_sig := mode == "style_sig"
	var is_ult_art := mode == "ultimate_art"
	if is_style_sig or is_ult_art or mode == "combo_super":
		var ink_acc := Color(str(_last_snapshot.get("style_accent_hex", "#d8b464"))) if is_style_sig else Color("#d8b464")
		play_xuan_ink_domain_cutin(ink_acc, 1.80)
	var bg_col := Color(0.96, 0.93, 0.86, 0.95) if is_ult_art else (Color(0.16, 0.04, 0.05, 0.94) if is_dual_boss else (Color(0.14, 0.04, 0.05, 0.93) if is_enemy_cutin else (Color(str(_last_snapshot.get("style_banner_bg", "#163b2f"))).darkened(0.20) if is_style_sig else Color(0.04, 0.11, 0.09, 0.93))))
	bg_col.a = 0.94 if is_ult_art else 0.92
	var border_col := Color("#b8893a") if is_ult_art else ((Color("#ffcf6b") if is_dual_boss else (Color("#ff6e54") if is_boss else Color("#ff8e58"))) if is_enemy_cutin else (Color(str(_last_snapshot.get("style_accent_hex", "#ffe27a"))) if is_style_sig else Color("#ffe27a")))
	var seal_bg := Color("#9a2e22") if is_ult_art else ((Color("#8a1812") if is_boss else Color("#9e381c")) if is_enemy_cutin else (Color(str(_last_snapshot.get("style_banner_bg", "#163b2f"))) if is_style_sig else Color("#a6291f")))
	var title_col := Color("#231b14") if is_ult_art else (Color("#ffe6b8") if is_dual_boss else (Color("#ffd6c8") if is_enemy_cutin else Color("#fff4c4")))
	var eyebrow_txt := "【同行绝学 · 水墨齐鸣】" if is_ult_art else ("【中原终战 · 双宗师合阵】" if is_dual_boss else ("【首领觉醒 · 二阶真章】" if is_boss else ("【强敌绝招 · 剑招来袭】" if is_rival else ("【流派绝招 · 剑路真意】" if is_style_sig else ("【双剑合璧 · 情义连携】" if mode == "combo_super" else "【天书绝学 · 蜀山真诀】")))))

	_dramatic_panel.add_theme_stylebox_override("panel", _panel_style(bg_col, border_col, 12, 2, 0))
	if is_instance_valid(_dramatic_top_rule):
		_dramatic_top_rule.color = border_col
	if is_instance_valid(_dramatic_bot_rule):
		_dramatic_bot_rule.color = border_col
	if is_instance_valid(_dramatic_brush_rule):
		_dramatic_brush_rule.color = border_col
	if is_instance_valid(_dramatic_seal_box):
		_dramatic_seal_box.add_theme_stylebox_override("panel", _panel_style(seal_bg, border_col, 8, 2, 8))
	if is_instance_valid(_dramatic_seal_lbl):
		_dramatic_seal_lbl.text = seal_text if not seal_text.is_empty() else ("双宗" if is_dual_boss else ("觉醒" if is_boss else ("绝招" if is_rival else "天书")))
	if is_instance_valid(_dramatic_eyebrow_lbl):
		_dramatic_eyebrow_lbl.text = eyebrow_txt
		_dramatic_eyebrow_lbl.add_theme_color_override("font_color", Color("#8a2f24") if is_ult_art else (Color("#ffb7a8") if is_enemy_cutin else Color("#b6e6d0")))
	if is_instance_valid(_dramatic_title_lbl):
		_dramatic_title_lbl.text = title
		_dramatic_title_lbl.add_theme_color_override("font_color", title_col)
	if is_instance_valid(_dramatic_sub_lbl):
		_dramatic_sub_lbl.text = subtitle
		_dramatic_sub_lbl.add_theme_color_override("font_color", Color("#514234") if is_ult_art else Color("#fff4d2"))

	if is_dual_boss:
		var pair := actor_id.split("|")
		var lid := pair[0] if pair.size() > 0 and not pair[0].is_empty() else "ch2_cangyuan_boss"
		var rid := pair[1] if pair.size() > 1 and not pair[1].is_empty() else "ch2_guantao_master"
		var ltex := _texture_for(lid, "fierce")
		var rtex := _texture_for(rid, "fierce")
		if is_instance_valid(_dramatic_left_rect):
			_dramatic_left_rect.visible = ltex != null
			_dramatic_left_rect.texture = ltex
		if is_instance_valid(_dramatic_right_rect):
			_dramatic_right_rect.visible = rtex != null
			_dramatic_right_rect.texture = rtex
	else:
		var tex := _texture_for(actor_id, "fierce")
		if is_instance_valid(_dramatic_left_rect):
			_dramatic_left_rect.visible = not is_enemy_cutin and tex != null
			_dramatic_left_rect.texture = tex if not is_enemy_cutin else null
		if is_instance_valid(_dramatic_right_rect):
			_dramatic_right_rect.visible = is_enemy_cutin and tex != null
			_dramatic_right_rect.texture = tex if is_enemy_cutin else null

	if _wentian_trial:
		_banter_bubble.hide()
		_cutin_panel.hide()
		if _break_stamp.visible:
			_dramatic_sub_lbl.text = _break_stamp_title.text
			_break_stamp.hide()
	_dramatic_panel.visible = true
	if is_instance_valid(_skill_banner):
		if _skill_banner_tween != null and _skill_banner_tween.is_valid():
			_skill_banner_tween.kill()
		_skill_banner.visible = false
	_sync_coach_banner_visibility()
	_dramatic_panel.modulate = Color(1, 1, 1, 1)
	if is_instance_valid(_dramatic_seal_box):
		_dramatic_seal_box.scale = Vector2.ONE
	if is_instance_valid(_dramatic_brush_rule):
		_dramatic_brush_rule.scale = Vector2.ONE

	if not is_inside_tree():
		return
	if _dramatic_tween != null and _dramatic_tween.is_valid():
		_dramatic_tween.kill()

	_dramatic_panel.modulate = Color(1, 1, 1, 0.78)
	_dramatic_tween = create_tween()
	_dramatic_tween.set_parallel(true)
	_dramatic_tween.tween_property(_dramatic_panel, "modulate:a", 1.0, 0.07).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if is_instance_valid(_dramatic_seal_box):
		_dramatic_seal_box.pivot_offset = _dramatic_seal_box.size * 0.5
		_dramatic_seal_box.scale = Vector2(1.85, 1.85)
		_dramatic_tween.tween_property(_dramatic_seal_box, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if is_instance_valid(_dramatic_brush_rule):
		_dramatic_brush_rule.pivot_offset = Vector2(_dramatic_brush_rule.custom_minimum_size.x * 0.5, 1.0)
		_dramatic_brush_rule.scale = Vector2(0.06, 1.0)
		_dramatic_tween.tween_property(_dramatic_brush_rule, "scale:x", 1.0, 0.24).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	if is_dual_boss:
		for port: TextureRect in [_dramatic_left_rect, _dramatic_right_rect]:
			if is_instance_valid(port) and port.visible:
				port.modulate.a = 0.0
				_dramatic_tween.tween_property(port, "modulate:a", 1.0, 0.20).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	else:
		var active_port := _dramatic_right_rect if is_enemy_cutin else _dramatic_left_rect
		if is_instance_valid(active_port) and active_port.visible:
			active_port.modulate.a = 0.0
			_dramatic_tween.tween_property(active_port, "modulate:a", 1.0, 0.18).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	var hold_dramatic := 1.24 if (is_style_sig or is_ult_art or mode == "combo_super") else (1.10 if is_dual_boss else 0.85)
	_dramatic_tween.chain().tween_interval(hold_dramatic)
	_dramatic_tween.chain().tween_property(_dramatic_panel, "modulate:a", 0.0, 0.34 if (is_style_sig or is_ult_art) else 0.24).set_trans(Tween.TRANS_SINE)
	_dramatic_tween.tween_callback(func() -> void:
		if is_instance_valid(_dramatic_panel):
			_dramatic_panel.visible = false
			_sync_coach_banner_visibility()
	)


func _is_top_banner_busy() -> bool:
	return (
		(is_instance_valid(_skill_banner) and _skill_banner.visible)
		or (is_instance_valid(_dramatic_panel) and _dramatic_panel.visible)
		or (is_instance_valid(_cutin_panel) and _cutin_panel.visible)
		or (is_instance_valid(_banter_bubble) and _banter_bubble.visible)
	)


func _sync_coach_banner_visibility() -> void:
	if is_instance_valid(_coach_banner):
		_coach_banner.visible = _hud_was_shown and not _settlement_visible and _coach_wanted and not _is_top_banner_busy()


func show_battle_banter_bubble(speaker_id: String, speaker_name: String, text: String, mood_hint: String = "") -> void:
	if not is_instance_valid(_banter_bubble):
		return
	if _wentian_trial and (_is_top_banner_busy() or _break_stamp.visible):
		return
	var banter_mood := mood_hint if mood_hint in ["smile", "fierce", "worried"] else ""
	if banter_mood.is_empty():
		banter_mood = "fierce"
		for kw: String in ["痛", "碎", "破相", "裂", "叹", "悲", "焦土", "错", "遗孤", "退", "险", "断", "潮", "惊"]:
			if kw in text:
				banter_mood = "worried"
				break
		if banter_mood == "fierce":
			for kw: String in ["笑", "戏", "赏脸", "趣", "好戏", "面具", "客气", "指教", "茶", "酒", "请", "妙", "琴", "好剑"]:
				if kw in text:
					banter_mood = "smile"
					break
	var tex := _texture_for(speaker_id, banter_mood, speaker_name)
	if is_instance_valid(_banter_portrait):
		_banter_portrait.texture = tex
		_banter_portrait.visible = (tex != null)
		if tex != null and is_inside_tree():
			if _banter_pop_tween != null and _banter_pop_tween.is_valid():
				_banter_pop_tween.kill()
			_banter_portrait.pivot_offset = _banter_portrait.size * 0.5
			_banter_portrait.scale = Vector2(1.14, 1.14)
			_banter_pop_tween = create_tween()
			_banter_pop_tween.tween_property(_banter_portrait, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if is_instance_valid(_banter_mood_badge) and is_instance_valid(_banter_mood_lbl):
		_banter_mood_lbl.text = "微笑" if banter_mood == "smile" else ("微惊" if banter_mood == "worried" else "正色")
		var bm_bg := Color(0.89, 0.96, 0.92, 0.92) if banter_mood == "smile" else (Color(0.98, 0.94, 0.85, 0.92) if banter_mood == "worried" else Color(0.98, 0.90, 0.87, 0.92))
		var bm_brd := BRD_JADE if banter_mood == "smile" else (BRD_OCHRE if banter_mood == "worried" else BRD_ROSE)
		var bm_col := INK_JADE if banter_mood == "smile" else (INK_OCHRE if banter_mood == "worried" else INK_VERMILION)
		_banter_mood_badge.add_theme_stylebox_override("panel", _mist_style(bm_bg, bm_brd, 6, 1, 6.0, 6.0, 1.0, 1.0))
		_banter_mood_lbl.add_theme_color_override("font_color", bm_col)
	if is_instance_valid(_banter_speaker_lbl):
		_banter_speaker_lbl.text = "【阵前交锋 · %s】" % speaker_name
	if is_instance_valid(_banter_body_lbl):
		_banter_body_lbl.text = text
	trigger_combat_mood(speaker_id, speaker_name, false, banter_mood, "阵前交锋", 1.95)
	_banter_bubble.visible = true
	_sync_coach_banner_visibility()
	_banter_bubble.modulate = Color(1, 1, 1, 1)
	if not is_inside_tree():
		return
	if _banter_tween != null and _banter_tween.is_valid():
		_banter_tween.kill()
	_banter_bubble.modulate = Color(1, 1, 1, 0.0)
	_banter_tween = create_tween()
	_banter_tween.tween_property(_banter_bubble, "modulate:a", 1.0, 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_banter_tween.tween_interval(3.1)
	_banter_tween.tween_property(_banter_bubble, "modulate:a", 0.0, 0.35).set_trans(Tween.TRANS_SINE)
	_banter_tween.tween_callback(func() -> void:
		if is_instance_valid(_banter_bubble):
			_banter_bubble.visible = false
			_sync_coach_banner_visibility()
	)


func show_break_stamp(kind: String, target_name: String, detail: String, target_id: String = "") -> void:
	if not is_instance_valid(_break_stamp):
		return
	var accent := Color("#ff7b64") if kind == "both" else (Color("#ffe27a") if kind == "shatter" else Color("#7ef2d4"))
	var ttl := "破罡断招！" if kind == "both" else ("剑罡碎裂！" if kind == "shatter" else "破招断势！")
	_break_stamp.add_theme_stylebox_override("panel", _panel_style(Color(0.18, 0.05, 0.06, 0.94), accent, 10, 2, 10))
	if is_instance_valid(_break_target_portrait):
		var bt_tex := _texture_for(target_id, "worried", target_name)
		_break_target_portrait.texture = bt_tex
		_break_target_portrait.visible = (bt_tex != null)
	if is_instance_valid(_break_stamp_title):
		_break_stamp_title.text = ttl
		_break_stamp_title.add_theme_color_override("font_color", accent)
	if is_instance_valid(_break_stamp_sub):
		_break_stamp_sub.text = "%s · %s" % [target_name, detail]
	flash_impact(accent, 0.24, 0.22)
	if _wentian_trial:
		_banter_bubble.hide()
		_skill_banner.hide()
		if _dramatic_panel.visible:
			_dramatic_sub_lbl.text = ttl
			return
		if _cutin_panel.visible:
			_cutin_panel.hide()
	_break_stamp.visible = true
	_break_stamp.modulate = Color(1, 1, 1, 1)
	if not is_inside_tree():
		return
	if _break_stamp_tween != null and _break_stamp_tween.is_valid():
		_break_stamp_tween.kill()
	_break_stamp.pivot_offset = _break_stamp.size * 0.5
	_break_stamp.scale = Vector2(1.42, 1.42)
	_break_stamp_tween = create_tween()
	_break_stamp_tween.set_parallel(true)
	_break_stamp_tween.tween_property(_break_stamp, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_break_stamp_tween.chain().tween_interval(0.75)
	_break_stamp_tween.chain().tween_property(_break_stamp, "modulate:a", 0.0, 0.30)
	_break_stamp_tween.tween_callback(func() -> void:
		if is_instance_valid(_break_stamp):
			_break_stamp.visible = false
	)


func show_skill_calligraphy(actor_name: String, skill_label: String, is_hero := true, actor_id: String = "") -> void:
	if not is_instance_valid(_skill_banner):
		return
	if (is_instance_valid(_dramatic_panel) and _dramatic_panel.visible) or (is_instance_valid(_cutin_panel) and _cutin_panel.visible):
		return
	if _wentian_trial:
		if _break_stamp.visible:
			return
		_banter_bubble.hide()
	var s_seal := str(_last_snapshot.get("style_seal_text", "剑"))
	_skill_banner_seal.text = (s_seal.substr(0, 1) if (is_hero and not s_seal.is_empty()) else ("剑" if is_hero else "敌"))
	if is_instance_valid(_skill_banner_portrait):
		var sp_id := actor_id if not actor_id.is_empty() else (str((_last_snapshot.get("hero", {}) as Dictionary).get("id", "jiang")) if is_hero else "")
		var sp_tex := _texture_for(sp_id, "fierce", actor_name)
		_skill_banner_portrait.texture = sp_tex
		_skill_banner_portrait.visible = (sp_tex != null)
	_skill_banner_actor.text = "%s · 施展招式" % actor_name
	_skill_banner_title.text = skill_label + "！"
	_skill_banner_title.add_theme_color_override("font_color", INK_JADE if is_hero else INK_VERMILION)
	_skill_banner.add_theme_stylebox_override(
		"panel",
		_mist_style(XUAN_MIST_POPOVER if is_hero else ROSE_MIST, BRD_JADE if is_hero else BRD_ROSE, 10, 1, 10.0, 10.0, 6.0, 6.0)
	)
	_skill_banner.visible = true
	_sync_coach_banner_visibility()
	_skill_banner.modulate = Color(1, 1, 1, 1)
	if not is_inside_tree():
		return
	if _skill_banner_tween != null and _skill_banner_tween.is_valid():
		_skill_banner_tween.kill()
	_skill_banner_tween = create_tween()
	_skill_banner_tween.tween_interval(0.48)
	_skill_banner_tween.tween_property(_skill_banner, "modulate:a", 0.0, 0.32)
	_skill_banner_tween.tween_callback(func() -> void:
		if is_instance_valid(_skill_banner):
			_skill_banner.visible = false
			_sync_coach_banner_visibility()
	)


func _diamond_button(txt: String, node_name: String, cb: Callable) -> Button:
	var b := Button.new()
	b.name = node_name
	b.text = "◆ " + txt
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(132, 36)
	b.add_theme_font_size_override("font_size", 16)
	_apply_pill_btn_skin(b, false)
	b.pressed.connect(cb)
	return b


static var _static_portrait_cache: Dictionary = {}


static func _resolve_unit_id(id: String, unit_name: String = "") -> String:
	var lookup := id.strip_edges()
	if not PORTRAITS.has(lookup) and lookup.begins_with("ch2_"):
		var trimmed := lookup.trim_prefix("ch2_")
		if PORTRAITS.has(trimmed):
			lookup = trimmed
	if PORTRAITS.has(lookup):
		return lookup
	var src := (lookup + " " + unit_name).to_lower()
	if "xuanxiao" in src or "玄霄" in unit_name:
		return "boss_xuanxiao"
	if "cangyuan" in src or "苍玄" in unit_name:
		return "ch2_cangyuan_boss"
	if "lu_chenzhou" in src or "chenzhou" in src or "陆沉舟" in unit_name:
		return "ch2_lu_chenzhou"
	if "qingqiu" in src or "清秋" in unit_name:
		return "ch2_xie_qingqiu"
	if "su_ahe" in src or "苏阿禾" in unit_name or "安和" in unit_name:
		return "su_ahe"
	if "luo_songnian" in src or "罗松年" in unit_name:
		return "luo_songnian"
	if "uncle_liu" in src or "柳叔" in unit_name or "柳记" in unit_name:
		return "uncle_liu"
	if "tea_doctor" in src or "茶博士" in unit_name or "清溪" in unit_name or "bamboo_scholar" in src:
		return "tea_doctor"
	if "fellow_tinglan" in src or "tinglan" in src or "沈听岚" in unit_name or "听岚" in unit_name:
		return "fellow_tinglan"
	if "fellow_xiaotang" in src or "xiaotang" in src or "唐小棠" in unit_name or "小棠" in unit_name:
		return "fellow_xiaotang"
	if "fellow_yunzhou" in src or "yunzhou" in src or "顾云舟" in unit_name or "云舟" in unit_name:
		return "fellow_yunzhou"
	if "fellow_chuxi" in src or "chuxi" in src or "林楚汐" in unit_name or "楚汐" in unit_name:
		return "fellow_chuxi"
	if "fellow_hongying" in src or "hongying" in src or "祝红缨" in unit_name or "红缨" in unit_name:
		return "fellow_hongying"
	if "guantao" in src or "观涛" in unit_name:
		return "ch2_guantao_master"
	if "moxiaosheng" in src or "莫笑生" in unit_name or "残戏客" in unit_name:
		return "boss_moxiaosheng"
	if "xiaozhige" in src or "萧止戈" in unit_name or "天衡尊者" in unit_name:
		return "boss_xiaozhige"
	if "ye_zhixian" in src or "yezhixian" in src or "mentor" in src or "叶知闲" in unit_name:
		return "ye_zhixian"
	if "situ_qingmo" in src or "司徒清墨" in unit_name:
		return "situ_qingmo"
	if "li_cangya" in src or "厉苍崖" in unit_name:
		return "li_cangya"
	if "canglan_ke" in src or "苍澜客" in unit_name:
		return "canglan_ke"
	if "chisong_zi" in src or "赤松子" in unit_name:
		return "chisong_zi"
	if "hua_qianluo" in src or "花千络" in unit_name:
		return "hua_qianluo"
	if "pei_qingci" in src or "裴清辞" in unit_name:
		return "pei_qingci"
	if "liu_qianshang" in src or "柳千盏" in unit_name:
		return "liu_qianshang"
	if "shen_qiushui" in src or "沈秋水" in unit_name:
		return "shen_qiushui"
	if "musician" in src or "flute" in src or "琴剑" in unit_name:
		return "xihu_flute_scholar"
	if "archer" in src or "神射手" in unit_name:
		return "jinjiang_archer"
	if "guardian" in src:
		return "wentian_guardian"
	if "artificer" in src:
		return "chengdu_artificer"
	if "altar_guard" in src:
		return "ch2_altar_guard"
	if "rival" in src:
		return "shushan_rival"
	if "jiang" in src or "江砚秋" in unit_name or "砚秋" in unit_name:
		return "jiang"
	return lookup


func _portrait_tex(u: Dictionary, state_mood: String = "smile") -> Texture2D:
	var uid := str(u.get("id", "jiang"))
	var uname := str(u.get("name", ""))
	var hp := float(u.get("hp", 100))
	var mhp := maxf(1.0, float(u.get("max_hp", 100)))
	var resolved_mood := "worried" if (hp / mhp <= 0.45) else state_mood
	var r_id := _resolve_unit_id(uid, uname)
	if r_id.is_empty():
		r_id = "jiang"
	return _texture_for(r_id, resolved_mood, uname)


static func resolve_portrait_texture(id: String, mood: String = "smile", unit_name: String = "") -> Texture2D:
	var lookup := _resolve_unit_id(id, unit_name)
	var bust_cid := ""
	if lookup == "jiang":
		bust_cid = "jiang"
	elif lookup in ["tinglan", "fellow_tinglan"]:
		bust_cid = "tinglan"
	elif lookup in ["xiaotang", "fellow_xiaotang"]:
		bust_cid = "xiaotang"
	elif lookup in ["yunzhou", "fellow_yunzhou"]:
		bust_cid = "yunzhou"
	elif lookup in ["chuxi", "fellow_chuxi"]:
		bust_cid = "chuxi"
	elif lookup in ["hongying", "fellow_hongying"]:
		bust_cid = "hongying"
	elif lookup in ["moxiaosheng", "boss_moxiaosheng", "ally_moxiaosheng"]:
		bust_cid = "moxiaosheng"
	elif lookup in ["xiaozhige", "boss_xiaozhige", "ally_xiaozhige"]:
		bust_cid = "xiaozhige"
	elif lookup in ["ye_zhixian", "mentor_ye", "mentor", "yezhixian"]:
		bust_cid = "yezhixian"
	elif lookup in ["guantao", "fellow_guantao", "uncle_guantao", "ch2_guantao_master"]:
		bust_cid = "guantao"
	elif lookup in ["lu_chenzhou", "ch2_lu_chenzhou", "lu", "fellow_lu", "north_iron_general"]:
		bust_cid = "luchenzhou"
	elif lookup in ["xie_qingqiu", "ch2_xie_qingqiu", "xie", "fellow_xie"]:
		bust_cid = "xieqingqiu"
	elif lookup in ["boss_xuanxiao", "xuanxiao"]:
		bust_cid = "xuanxiao"
	elif lookup in ["ch2_cangyuan_boss", "boss_cangyuan", "cangyuan"]:
		bust_cid = "cangyuan"
	elif lookup in ["jinjiang_archer", "ch2_chengdu_archer"]:
		bust_cid = "jinjiang_archer"
	elif lookup in ["xihu_flute_scholar", "xihu_musician", "court_corrupt_envoy"]:
		bust_cid = "xihu_musician"
	elif lookup == "su_ahe":
		bust_cid = "su_ahe"
	elif lookup == "luo_songnian":
		bust_cid = "luo_songnian"
	elif lookup == "uncle_liu":
		bust_cid = "uncle_liu"
	elif lookup in ["tea_doctor", "fellow_bamboo_scholar"]:
		bust_cid = "tea_doctor"
	elif lookup in ["situ_qingmo", "li_cangya", "canglan_ke", "chisong_zi", "hua_qianluo", "pei_qingci", "liu_qianshang", "shen_qiushui"]:
		bust_cid = lookup
	elif lookup.begins_with("ally_"):
		var stripped_ally := lookup.substr(5)
		if stripped_ally in ["situ_qingmo", "li_cangya", "canglan_ke", "chisong_zi", "hua_qianluo", "pei_qingci", "liu_qianshang", "shen_qiushui"]:
			bust_cid = stripped_ally
	var path := ""
	var fallback_path := str(PORTRAITS.get(lookup, PORTRAITS["jiang"] if lookup == "" else ""))
	if not bust_cid.is_empty():
		var mkey := mood if mood in ["smile", "fierce", "worried"] else "smile"
		path = str(BUST_MOOD_PORTRAITS.get("%s_%s" % [bust_cid, mkey], ""))
		if not path.is_empty() and not ResourceLoader.exists(path):
			for alt_m: String in ["smile", "fierce", "worried"]:
				var alt_p := str(BUST_MOOD_PORTRAITS.get("%s_%s" % [bust_cid, alt_m], ""))
				if not alt_p.is_empty() and ResourceLoader.exists(alt_p):
					path = alt_p
					break
			if not ResourceLoader.exists(path):
				path = fallback_path
	if path.is_empty():
		path = fallback_path
	if path.is_empty():
		return null
	if _static_portrait_cache.has(path):
		return _static_portrait_cache[path]
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		tex = load(path) as Texture2D
		_static_portrait_cache[path] = tex
	return tex


func _texture_for(id: String, mood: String = "smile", unit_name: String = "") -> Texture2D:
	return resolve_portrait_texture(id, mood, unit_name)


func _active_mood_override(unit_id: String, unit_name: String = "") -> Dictionary:
	var now_ms := Time.get_ticks_msec()
	for k: String in [unit_id.strip_edges(), _resolve_unit_id(unit_id, unit_name)]:
		if not k.is_empty() and _unit_mood_overrides.has(k):
			var rec := _unit_mood_overrides[k] as Dictionary
			if int(rec.get("until_ms", 0)) >= now_ms:
				return rec
			_unit_mood_overrides.erase(k)
	return {}


static func resolve_mood_feel_profile(mood: String, reason: String) -> Dictionary:
	if ("破势" in reason) or ("破罡" in reason) or ("碎" in reason):
		return {
			"tier": "break_shatter",
			"hold_sec": 2.15,
			"freeze_sec": 0.078,
			"peak_scale": Vector2(0.89, 0.93) if mood == "worried" else Vector2(1.17, 1.17),
			"shake_amp": 7.0,
			"brace_x": 0.0,
			"lift_y": 0.0,
			"recover_sec": 0.26,
			"flash_alpha": 0.18,
		}
	if ("绝招" in reason) or ("天书" in reason) or ("觉醒" in reason) or ("强招" in reason):
		return {
			"tier": "heavy_ult",
			"hold_sec": 1.85,
			"freeze_sec": 0.085,
			"peak_scale": Vector2(1.16, 1.16),
			"shake_amp": 0.0,
			"brace_x": 0.0,
			"lift_y": -4.0,
			"recover_sec": 0.26,
			"flash_alpha": 0.12,
		}
	if ("格挡" in reason) or (("凝防" in reason) and mood != "worried") or ("卸劲" in reason) or ("横兵" in reason):
		return {
			"tier": "parry_brace",
			"hold_sec": 1.45,
			"freeze_sec": 0.042,
			"peak_scale": Vector2(1.09, 1.05),
			"shake_amp": 0.0,
			"brace_x": 4.0,
			"lift_y": 0.0,
			"recover_sec": 0.18,
			"flash_alpha": 0.0,
		}
	if mood == "worried":
		return {
			"tier": "hit_recoil",
			"hold_sec": 1.75,
			"freeze_sec": 0.055,
			"peak_scale": Vector2(0.91, 0.95),
			"shake_amp": 6.0,
			"brace_x": 0.0,
			"lift_y": 0.0,
			"recover_sec": 0.22,
			"flash_alpha": 0.14,
		}
	return {
		"tier": "calm_flow",
		"hold_sec": 1.80 if (("合击" in reason) or ("克敌" in reason)) else 1.40,
		"freeze_sec": 0.025,
		"peak_scale": Vector2(1.10, 1.10),
		"shake_amp": 0.0,
		"brace_x": 0.0,
		"lift_y": -4.0,
		"recover_sec": 0.24,
		"flash_alpha": 0.0,
	}


func trigger_combat_mood(unit_id: String, unit_name: String, _is_ally: bool, mood: String, reason: String = "", hold_sec: float = 1.4) -> void:
	var m := mood if mood in ["smile", "fierce", "worried"] else "smile"
	var prof := resolve_mood_feel_profile(m, reason)
	_last_mood_feel_tier = str(prof.get("tier", "calm_flow"))
	var eff_hold := hold_sec if hold_sec < 0.5 else maxf(hold_sec, float(prof.get("hold_sec", 1.4)))
	var until_ms := Time.get_ticks_msec() + int(maxf(0.15, eff_hold) * 1000.0)
	var rec := {"mood": m, "reason": reason, "until_ms": until_ms, "tier": _last_mood_feel_tier}
	var rk := _resolve_unit_id(unit_id, unit_name)
	if not unit_id.strip_edges().is_empty():
		_unit_mood_overrides[unit_id.strip_edges()] = rec
	if not rk.is_empty():
		_unit_mood_overrides[rk] = rec
	if not _last_snapshot.is_empty() and is_instance_valid(_portrait_rect):
		var hero_d: Dictionary = _last_snapshot.get("hero", {}) as Dictionary
		if not hero_d.is_empty():
			var h_res := _resolve_unit_id(str(hero_d.get("id", "")), str(hero_d.get("name", "")))
			if rk == h_res or unit_id.strip_edges() == str(hero_d.get("id", "")):
				var h_hp := float(hero_d.get("hp", 100))
				var h_max := maxf(1.0, float(hero_d.get("max_hp", 100)))
				var applied_m := "worried" if (m == "smile" and h_hp / h_max <= 0.45) else m
				_portrait_rect.texture = _texture_for(h_res, applied_m, str(hero_d.get("name", "")))
				_apply_hero_mood_badge(applied_m, reason)
				_animate_portrait_mood_pop(applied_m, reason)
	_mood_expire_seq += 1
	var my_seq := _mood_expire_seq
	if is_inside_tree():
		get_tree().create_timer(maxf(0.15, eff_hold) + 0.05).timeout.connect(func() -> void:
			if my_seq == _mood_expire_seq and controller != null and is_instance_valid(controller):
				refresh()
		)


func _animate_portrait_mood_pop(mood: String, reason: String = "") -> void:
	if not is_inside_tree() or not is_instance_valid(_portrait_wrap):
		return
	if _portrait_pop_tween != null and _portrait_pop_tween.is_valid():
		_portrait_pop_tween.kill()
	var prof := resolve_mood_feel_profile(mood, reason)
	var freeze_s := float(prof.get("freeze_sec", 0.025))
	var rec_s := float(prof.get("recover_sec", 0.22))
	var amp := float(prof.get("shake_amp", 0.0))
	var brace_x := float(prof.get("brace_x", 0.0))
	var lift_y := float(prof.get("lift_y", 0.0))
	_portrait_wrap.pivot_offset = _portrait_wrap.size * 0.5
	_portrait_wrap.scale = prof.get("peak_scale", Vector2(1.12, 1.12)) as Vector2
	_portrait_wrap.position = Vector2(-amp if amp > 0.0 else brace_x, lift_y)
	_portrait_pop_tween = create_tween()
	if freeze_s > 0.0:
		_portrait_pop_tween.tween_interval(freeze_s)
	_portrait_pop_tween.tween_property(_portrait_wrap, "scale", Vector2.ONE, rec_s).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if amp > 0.0:
		_portrait_pop_tween.parallel().tween_property(_portrait_wrap, "position", Vector2.ZERO, rec_s).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	else:
		_portrait_pop_tween.parallel().tween_property(_portrait_wrap, "position", Vector2.ZERO, rec_s).set_trans(Tween.TRANS_CUBIC)
	if is_instance_valid(_hero_mood_badge):
		if _badge_pop_tween != null and _badge_pop_tween.is_valid():
			_badge_pop_tween.kill()
		_hero_mood_badge.pivot_offset = _hero_mood_badge.size * 0.5
		_hero_mood_badge.scale = Vector2(1.16, 1.16)
		_badge_pop_tween = create_tween()
		if freeze_s > 0.0:
			_badge_pop_tween.tween_interval(freeze_s * 0.65)
		_badge_pop_tween.tween_property(_hero_mood_badge, "scale", Vector2.ONE, rec_s * 0.85).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _apply_hero_mood_badge(mood: String, reason: String = "") -> void:
	if not is_instance_valid(_hero_mood_badge) or not is_instance_valid(_hero_mood_lbl):
		return
	var base_tag := "微笑" if mood == "smile" else ("正色" if mood == "fierce" else "微惊")
	var sub_tag := reason if not reason.is_empty() else ("从容" if mood == "smile" else ("蓄势" if mood == "fierce" else "守势"))
	_hero_mood_lbl.text = "%s·%s" % [base_tag, sub_tag]
	if mood == "fierce":
		_hero_mood_badge.add_theme_stylebox_override("panel", _mist_style(Color(0.98, 0.90, 0.87, 0.92), BRD_ROSE, 6, 1, 6.0, 6.0, 2.0, 2.0))
		_hero_mood_lbl.add_theme_color_override("font_color", INK_VERMILION)
	elif mood == "worried":
		_hero_mood_badge.add_theme_stylebox_override("panel", _mist_style(Color(0.98, 0.94, 0.85, 0.92), BRD_OCHRE, 6, 1, 6.0, 6.0, 2.0, 2.0))
		_hero_mood_lbl.add_theme_color_override("font_color", INK_OCHRE)
	else:
		_hero_mood_badge.add_theme_stylebox_override("panel", _mist_style(Color(0.89, 0.96, 0.92, 0.92), BRD_JADE, 6, 1, 6.0, 6.0, 2.0, 2.0))
		_hero_mood_lbl.add_theme_color_override("font_color", INK_JADE)


func _pill(txt: String, col: Color) -> PanelContainer:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := Color(0.96, 0.94, 0.90, 0.84).lerp(Color(col.r, col.g, col.b, 0.84), 0.22)
	var brd := Color(col.r, col.g, col.b, 0.72)
	p.add_theme_stylebox_override("panel", _panel_style(bg, brd, 8, 1, 3))
	p.add_child(_label(txt, 12, INK_PRIMARY))
	return p


func _status_color(txt: String) -> Color:
	if txt.begins_with("破绽"):
		return Color("#e0a040")
	if txt.begins_with("内伤"):
		return Color("#b04a6a")
	if txt.begins_with("麻痹"):
		return Color("#6aa84f")
	if txt.begins_with("失明"):
		return Color("#6a6a9a")
	if txt.begins_with("聚气"):
		return Color("#d05030")
	if txt.begins_with("护体"):
		return Color("#5fc4a8")
	return Color("#c8a040")


func toggle_tactical_guide() -> void:
	_guide_visible = not _guide_visible
	_sync_guide_panel(_last_snapshot)


func _sync_guide_panel(st: Dictionary) -> void:
	if is_instance_valid(_help_btn):
		_help_btn.text = "战诀开 [H]" if _guide_visible else "战诀 [H]"
		_apply_pill_btn_skin(_help_btn, false, INK_OCHRE if _guide_visible else INK_JADE, Color("#122a22"))
		if _guide_visible:
			_help_btn.add_theme_stylebox_override("normal", _mist_style(IVORY_ACTIVE, Color("#c49746"), 14, 2, 12.0, 12.0, 4.0, 4.0))
	if not is_instance_valid(_guide_panel):
		return
	_guide_panel.visible = _guide_visible and visible
	if not _guide_visible or not is_instance_valid(_guide_lbl):
		return
	var r_notes: Array[String] = []
	for rp_v: Variant in (st.get("active_relic_passives", []) as Array):
		if rp_v is Dictionary:
			var rp := rp_v as Dictionary
			r_notes.append("%s（%s）" % [str(rp.get("name", "")), str(rp.get("desc", ""))])
	var c_rel: Dictionary = st.get("companion_relic", {}) as Dictionary
	if not c_rel.is_empty():
		r_notes.append("传兵·%s（%s）" % [str(c_rel.get("passive_name", "")), str(c_rel.get("effect_desc", ""))])
	var relic_line := "；".join(r_notes) if not r_notes.is_empty() else "暂未佩带名器特技（战前按 [K] 配装）"
	_guide_lbl.text = (
		"【战棋博弈】地面朱砂红框为敌方锁格杀招：走位脱框令敌落空露破绽、回澜震退拆锁、破势/绕背打断，或把其他敌兵踹入红框触发借刀误伤！\n"
		+ "【破背合璧】震退撞壁/撞碑/撞人追加伤害并强制翻转敌背（下击必出+35%背袭）；两仪夹击触发同门0耗气专属合璧，相邻并肩增伤回气并自动护翼反刺。\n"
		+ "【快捷键】[1-6] 招式 · [F] 绝招 · [0] 合击 · [7/8/9] 服药 · [Q] 转向 · [Z] 撤步 · [T] 危域 · [X] 倍速 · [B] 自动 · [H] 战诀 · [Space] 调息 ｜ 名器：" + relic_line
	)


func _set_combat_hud_visible(show_hud: bool) -> void:
	var became_visible := show_hud and not _hud_was_shown
	_hud_was_shown = show_hud
	for node: Control in [_top_panel, _rb_panel, _terrain_panel, _portrait_card, _dock_panel, _action_box]:
		if is_instance_valid(node):
			node.visible = show_hud
	if is_instance_valid(_touch_cam_panel):
		_touch_cam_panel.visible = show_hud and _touch_cam_needed
	if became_visible and is_inside_tree():
		if _hud_fade_tween != null and _hud_fade_tween.is_valid():
			_hud_fade_tween.kill()
		modulate.a = 0.0
		_hud_fade_tween = create_tween()
		_hud_fade_tween.tween_property(self, "modulate:a", 1.0, 0.20).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	elif show_hud:
		modulate.a = 1.0
	if not show_hud:
		if is_instance_valid(_courtyard_tip):
			_courtyard_tip.hide()
		_coach_wanted = false
		if is_instance_valid(_tools_popover):
			_tools_popover.visible = false
		if is_instance_valid(_puzzle_banner):
			_puzzle_banner.visible = false
		if is_instance_valid(_coach_banner):
			_coach_banner.visible = false
		if is_instance_valid(_dual_boss_bar):
			_dual_boss_bar.visible = false
		if is_instance_valid(_intent_panel):
			_intent_panel.visible = false
		if is_instance_valid(_guide_panel):
			_guide_panel.visible = false
		if is_instance_valid(_hover_card):
			_hover_card.visible = false
		if is_instance_valid(_elixir_menu):
			_elixir_menu.visible = false


func show_battle_settlement(summary: Dictionary) -> void:
	if not is_instance_valid(_settlement_panel):
		return
	var won := bool(summary.get("won", false))
	var rounds := maxi(1, int(summary.get("rounds", 1)))
	var total_dmg := int(summary.get("total_damage", 0))
	var sig_casts := int(summary.get("sig_casts", 0)) + int(summary.get("style_triggers", 0)) + int(summary.get("pos_duets", 0))
	var breaks := int(summary.get("charge_breaks", 0)) + int(summary.get("lock_dodges", 0)) + int(summary.get("collision_chains", 0)) + int(summary.get("friendly_fire_tricks", 0))
	var hp_ratio := clampf(float(summary.get("hp_ratio", 0.0)), 0.0, 1.0)
	var grade := "再战"
	if won:
		if hp_ratio >= 0.80 and rounds <= 5:
			grade = "甲上"
		elif hp_ratio >= 0.55:
			grade = "上品"
		elif hp_ratio >= 0.30:
			grade = "中品"
		else:
			grade = "稳胜"

	var scroll_path := TEX_VICTORY_SCROLL if won else TEX_DEFEAT_SCROLL
	var pad_left_sc := 92 if _is_narrow else 174
	_settlement_panel.add_theme_stylebox_override("panel", _tex_style(scroll_path, 200, 96, 36, 36, pad_left_sc, 48, 24, 24, Color.WHITE, Color(0.97, 0.95, 0.91, 0.95), Color("#c49746"), 12))
	var seal_bg := Color("#9e2b22") if won else Color("#4a5568")
	var border_col := Color("#ffe596") if won else Color("#9aa8b8")
	if is_instance_valid(_settlement_grade_box):
		_settlement_grade_box.add_theme_stylebox_override("panel", _panel_style(seal_bg, border_col, 8, 2, 6))
	if is_instance_valid(_settlement_grade_lbl):
		_settlement_grade_lbl.text = grade
	if is_instance_valid(_settlement_title_lbl):
		_settlement_title_lbl.text = "大捷 · 论剑获胜" if won else "力战不敌 · 须当精进"
		_settlement_title_lbl.add_theme_color_override("font_color", SUMI_INK if won else Color("#fff8e8"))
	if is_instance_valid(_settlement_sub_lbl):
		var st_ttl := str(summary.get("stage_title", ""))
		var tr_ttl := str(summary.get("terrain_title", ""))
		var s_base := ("%s · %s" % [st_ttl, tr_ttl]) if not tr_ttl.is_empty() else st_ttl
		var eq_t_sum := str(summary.get("equipped_title", ""))
		_settlement_sub_lbl.text = (s_base + " · 称号「%s」" % eq_t_sum) if not eq_t_sum.is_empty() else s_base
		_settlement_sub_lbl.add_theme_color_override("font_color", INK_MUTED if won else Color("#d4ccb8"))

	var card_bg := Color(0.97, 0.94, 0.87, 0.88) if won else Color(0.14, 0.16, 0.15, 0.84)
	var card_brd := Color("#b59c6c") if won else Color("#6e7a72")
	var card_txt := SUMI_INK if won else Color("#fff8e8")
	var tile_num_col := VERMILION_INK if won else Color("#ffe596")
	var tile_cap_col := INK_MUTED if won else Color("#c8c2b4")

	if is_instance_valid(_settlement_vitals_row):
		for ch: Node in _settlement_vitals_row.get_children():
			_settlement_vitals_row.remove_child(ch)
			ch.queue_free()
		for al_v: Variant in (summary.get("allies", []) as Array):
			if not (al_v is Dictionary):
				continue
			var al := al_v as Dictionary
			var card := PanelContainer.new()
			card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			card.add_theme_stylebox_override("panel", _panel_style(card_bg, card_brd, 8, 1, 8))
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 8)
			card.add_child(row)
			var cur_hp := maxi(0, int(al.get("hp", 0)))
			var max_hp := maxi(1, int(al.get("max_hp", 1)))
			var port := TextureRect.new()
			port.name = "SettlementUnitPortrait"
			port.custom_minimum_size = Vector2(40, 40)
			port.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			port.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			var settle_mood := "smile" if (won and cur_hp > 0) else "worried"
			port.texture = _texture_for(str(al.get("id", "jiang")), settle_mood, str(al.get("name", "")))
			row.add_child(port)
			var vcol := VBoxContainer.new()
			vcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			vcol.alignment = BoxContainer.ALIGNMENT_CENTER
			vcol.add_theme_constant_override("separation", 3)
			row.add_child(vcol)
			vcol.add_child(_label("%s  %d/%d" % [str(al.get("name", "")), cur_hp, max_hp], 13, card_txt))
			var hpb := _bar(Color("#47c985") if cur_hp > 0 else Color("#7d4040"), 110, "hp")
			hpb.max_value = max_hp
			hpb.value = cur_hp
			vcol.add_child(hpb)
			_settlement_vitals_row.add_child(card)

	if is_instance_valid(_settlement_stats_row):
		for ch: Node in _settlement_stats_row.get_children():
			_settlement_stats_row.remove_child(ch)
			ch.queue_free()
		for metric: Array in [
			["破阵回合", str(rounds)],
			["累计伤敌", str(total_dmg)],
			["绝招合击", str(sig_casts)],
			["破势触发", str(breaks)],
		]:
			var tile := PanelContainer.new()
			tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			tile.add_theme_stylebox_override("panel", _panel_style(card_bg, card_brd, 8, 1, 8))
			var tv := VBoxContainer.new()
			tv.alignment = BoxContainer.ALIGNMENT_CENTER
			tv.add_theme_constant_override("separation", 2)
			tile.add_child(tv)
			var num_l := _label(str(metric[1]), 22, tile_num_col)
			num_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			tv.add_child(num_l)
			var cap_l := _label(str(metric[0]), 12, tile_cap_col)
			cap_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			tv.add_child(cap_l)
			_settlement_stats_row.add_child(tile)

	if is_instance_valid(_settlement_challenges_row):
		for ch: Node in _settlement_challenges_row.get_children():
			_settlement_challenges_row.remove_child(ch)
			ch.queue_free()
		var ch_list: Array = summary.get("challenges", []) as Array
		_settlement_challenges_row.visible = not ch_list.is_empty()
		for ch_v: Variant in ch_list:
			if not (ch_v is Dictionary):
				continue
			var ch_d := ch_v as Dictionary
			var done := bool(ch_d.get("done", false))
			var star_txt := ("★ %s" if done else "〇 %s") % str(ch_d.get("title", ""))
			var pill := PanelContainer.new()
			pill.add_theme_stylebox_override("panel", _panel_style(Color("#362b16") if done else card_bg, Color("#e2b857") if done else card_brd, 8, 1, 6))
			var sl := _label(star_txt, 13, Color("#ffe48c") if done else tile_cap_col)
			pill.tooltip_text = str(ch_d.get("desc", ""))
			pill.add_child(sl)
			_settlement_challenges_row.add_child(pill)
		var s_rew: Dictionary = summary.get("star_reward", {}) as Dictionary
		var rew_lbl := str(s_rew.get("label", ""))
		if not rew_lbl.is_empty():
			var rew_pill := PanelContainer.new()
			rew_pill.name = "SettlementStarRewardPill"
			rew_pill.add_theme_stylebox_override("panel", _panel_style(Color("#4a3512"), Color("#ffd966"), 8, 1, 6))
			var rl := _label(rew_lbl, 13, Color("#ffe99a"))
			rew_pill.add_child(rl)
			_settlement_challenges_row.add_child(rew_pill)
			_settlement_challenges_row.visible = true

	if is_instance_valid(_mentor_review_jump):
		var fact: Dictionary = controller.get_parent().call("wentian_review_fact" if _wentian_trial else "mentor_review_fact")
		var labels := _sanctum_results_table() if _wentian_trial else {"guard": "护翼", "together": "并肩", "flank": "夹击", "gate": "破栅", "friendly_fire": "借刀", "dodge": "避招"}
		var label := str(labels.get(fact.get("kind", ""), "交手"))
		var beat := int(fact.get("beat", 0))
		_mentor_review_jump.visible = beat > 0
		_mentor_review_jump.text = "回看第 %d 拍 · %s%s" % [beat, label, " · 可带回问剑" if won and not _wentian_trial else ""]
	_settlement_visible = true
	visible = true
	_set_combat_hud_visible(false)
	_settlement_panel.visible = true
	_settlement_panel.modulate.a = 1.0
	if is_inside_tree():
		if _settlement_tween != null and _settlement_tween.is_valid():
			_settlement_tween.kill()
		_settlement_panel.modulate.a = 0.0
		_settlement_tween = create_tween()
		_settlement_tween.tween_property(_settlement_panel, "modulate:a", 1.0, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func hide_battle_settlement() -> void:
	_settlement_visible = false
	if is_instance_valid(_settlement_panel):
		_settlement_panel.visible = false
	var phase := str(_last_snapshot.get("phase", "idle"))
	var active := bool(_last_snapshot.get("manual", false)) and phase != "idle"
	if not active:
		visible = false


func _sanctum_results_table() -> Dictionary:
	match _sanctum_trial_kind:
		"chengdu_arena": return CHENGDU_ARENA_RESULTS
		"hangzhou_pavilion": return HANGZHOU_PAVILION_RESULTS
		"cangxuan_altar": return CANGXUAN_ALTAR_RESULTS
		"tianheng_summit": return TIANHENG_SUMMIT_RESULTS
		"north_pass": return NORTH_PASS_RESULTS
		_: return WENTIAN_RESULTS


func _wentian_hint(w: Dictionary, skills: Array) -> String:
	var res_tbl := _sanctum_results_table()
	var skey := _sanctum_trial_kind if SANCTUM_HUD_SPECS.has(_sanctum_trial_kind) else ("chengdu_arena" if _chengdu_arena_trial else "wentian")
	var spec: Dictionary = SANCTUM_HUD_SPECS[skey] as Dictionary
	var ap_tail := "｜托管中按 [B] 可随时接手" if bool(_last_snapshot.get("auto_pilot", false)) else ""
	var title := str(spec["p1"]) if int(w.phase) == 1 else str(spec["p2"])
	if w.protected:
		title += " · 本回合守至%d血" % int(w.get("floor_hp", 0))
	else:
		title += " · 可破阵"
	var line := str(res_tbl.get(w.result, "趁势出剑"))
	var mech_fmt := str(spec["mech"])
	var stone_hint := (mech_fmt % int(w.stones)) if "%d" in mech_fmt else mech_fmt
	var tip := stone_hint if int(w.stones) > 0 else str(spec["mech_done"])
	if w.locked:
		line = "%s · 红格%d伤" % [w.label, w.damage]
		if w.in_danger:
			line += " · 并肩减4" if w.guarded else " · 走出红格"
			tip = (str(spec["dodge"]) + stone_hint) if int(w.stones) > 0 else "相邻可减4，绕背出招可截势"
			for skill: Dictionary in skills:
				if skill.usable and skill.id in ["tiaoyue_break", "tinglan_seal"]:
					tip += "\n%s命中%s也能破势" % [skill.label, str(spec["boss"])]
					break
		elif w.occupant < 0:
			line += " · 已让开"
			tip = "红格仍在，别让同门踏进去"
		else:
			line += " · 格中有人"
			tip = "重锋随格落，尽快断招或移开"
		tip += ap_tail
	return "%s\n%s\n%s" % [title, line, tip]


func refresh() -> void:
	if controller == null or not is_instance_valid(controller):
		return
	var st: Dictionary = controller.call("hud_state")
	_last_snapshot = st
	var phase := str(st.get("phase", "idle"))
	var active := bool(st.get("manual", false)) and phase != "idle"
	if active and _settlement_visible:
		_settlement_visible = false
		if is_instance_valid(_settlement_panel):
			_settlement_panel.visible = false
	visible = active or _settlement_visible
	if not active:
		_last_banner_key = ""
		_set_combat_hud_visible(false)
		return
	_set_combat_hud_visible(true)
	if is_instance_valid(_courtyard_tip):
		_courtyard_tip.text = str(st.get("courtyard_tip", ""))
		_courtyard_tip.visible = not _courtyard_tip.text.is_empty()
	_round_badge.text = "第 %d 回合" % int(st.get("round", 1))
	if is_instance_valid(_momentum_pill) and is_instance_valid(_momentum_lbl):
		var brk_n := int(st.get("charge_breaks", 0)) + int(st.get("lock_dodges", 0)) + int(st.get("friendly_fire_tricks", 0)) + int(st.get("collision_chains", 0))
		var cmb_n := int(st.get("combo_casts", 0)) + int(st.get("pos_duets", 0))
		var star_done := 0
		var ch_live: Array = st.get("challenges", []) as Array
		for ch_lv: Variant in ch_live:
			if ch_lv is Dictionary and bool((ch_lv as Dictionary).get("done", false)):
				star_done += 1
		var show_star := (not ch_live.is_empty()) and str(st.get("puzzle_banner", "")).is_empty()
		_momentum_pill.visible = (brk_n > 0 or cmb_n > 0 or show_star)
		if _momentum_pill.visible:
			if brk_n > 0 or cmb_n > 0:
				_momentum_lbl.text = "巧破 %d · 合璧 %d%s" % [brk_n, cmb_n, (" · ★%d/3" % star_done) if show_star else ""]
			else:
				_momentum_lbl.text = "★侠道 %d/3" % star_done
	if is_instance_valid(_auto_btn):
		var ap_on := bool(st.get("auto_pilot", false))
		_auto_btn.text = "■ 托管 [B]" if ap_on else "▶ 自动 [B]"
		_apply_pill_btn_skin(_auto_btn, false, Color("#7d4b14") if ap_on else INK_JADE, Color("#5c350c") if ap_on else Color("#122a22"))
		if ap_on:
			_auto_btn.add_theme_stylebox_override("normal", _mist_style(IVORY_ACTIVE, Color("#c49746"), 14, 2, 12.0, 12.0, 4.0, 4.0))
	if is_instance_valid(_speed_btn):
		var spd := float(st.get("battle_speed", 0.5))
		if spd >= 2.5:
			_speed_btn.text = "3x 极 [X]"
			_apply_pill_btn_skin(_speed_btn, false, Color("#7d4b14"), Color("#5c350c"))
			_speed_btn.add_theme_stylebox_override("normal", _mist_style(IVORY_ACTIVE, Color("#c49746"), 14, 1, 12.0, 12.0, 4.0, 4.0))
		elif spd >= 1.5:
			_speed_btn.text = "2x 疾 [X]"
			_apply_pill_btn_skin(_speed_btn, false, Color("#7d4b14"), Color("#5c350c"))
			_speed_btn.add_theme_stylebox_override("normal", _mist_style(IVORY_ACTIVE, Color("#c49746"), 14, 1, 12.0, 12.0, 4.0, 4.0))
		elif spd >= 0.75:
			_speed_btn.text = "1x 常 [X]"
			_apply_pill_btn_skin(_speed_btn, false, INK_JADE, Color("#122a22"))
		else:
			_speed_btn.text = "0.5x 慢 [X]"
			_apply_pill_btn_skin(_speed_btn, false, INK_JADE, Color("#122a22"))
		_speed_btn.disabled = false
	if is_instance_valid(_threat_btn):
		var thr_on := bool(st.get("show_all_threat", false))
		_threat_btn.text = "危域开 [T]" if thr_on else "危域 [T]"
		_apply_pill_btn_skin(_threat_btn, thr_on, Color("#8f2b1f") if thr_on else INK_JADE, Color("#122a22"))
	_sync_guide_panel(st)
	var t_info: Dictionary = st.get("terrain", {}) as Dictionary
	if is_instance_valid(_terrain_panel) and is_instance_valid(_terrain_lbl):
		var wt: Dictionary = st.get("wentian", {})
		if _wentian_trial and not wt.is_empty():
			_terrain_panel.add_theme_stylebox_override("panel", _mist_style(IVORY_ACTIVE, BRD_JADE, 9, 1, 14.0, 14.0, 7.0, 7.0))
			_terrain_lbl.name = "WentianSwordHint"
			_terrain_lbl.add_theme_font_size_override("font_size", 18)
			_terrain_lbl.add_theme_color_override("font_color", VERMILION_INK if wt.locked and wt.occupant >= 0 else INK_JADE)
			_terrain_lbl.text = _wentian_hint(wt, st.get("skills", []))
			_terrain_panel.visible = true
		elif t_info.is_empty():
			_terrain_panel.visible = false
		else:
			_terrain_panel.add_theme_stylebox_override("panel", _mist_style(Color(0.93, 0.96, 0.94, 0.76), Color(0.54, 0.69, 0.63, 0.62), 10, 1, 14.0, 14.0, 6.0, 6.0))
			_terrain_lbl.add_theme_color_override("font_color", Color("#1c4738"))
			_terrain_lbl.text = "◆ %s：%s" % [str(t_info.get("title", "")), str(t_info.get("short_rule", ""))]
			_terrain_panel.visible = true
	if is_instance_valid(_intent_panel) and is_instance_valid(_intent_box):
		for ch_i: Node in _intent_box.get_children():
			_intent_box.remove_child(ch_i)
			ch_i.queue_free()
		var intents_arr: Array = st.get("enemies_intent", []) as Array
		if intents_arr.is_empty() or _settlement_visible:
			_intent_panel.visible = false
		else:
			_intent_box.add_child(_label("◆ 敌方意图" if _wentian_trial else "◆ 敌阵下回合意图", 11, VERMILION_INK))
			for idx_int: int in mini(3, intents_arr.size()):
				var itd_e := intents_arr[idx_int] as Dictionary
				var chg_flag := bool(itd_e.get("charging", false))
				var lock_flag := bool(itd_e.get("locked", false))
				var chg_tag := "【锁格·可避/可断】" if lock_flag else ("【蓄力·可断】" if chg_flag else "")
				var m_name_i := str(itd_e.get("mask_name", ""))
				var b_badge_i := str(itd_e.get("boss_badge", ""))
				var badge_str := m_name_i if not m_name_i.is_empty() else b_badge_i
				var m_prefix := ("[%s] " % badge_str) if not badge_str.is_empty() else ""
				var row_lbl := _label("%s%s%s → %s · %s (%d伤)" % [
					chg_tag,
					m_prefix,
					str(itd_e.get("name", "敌")),
					str(itd_e.get("target_name", "我方")),
					str(itd_e.get("label", "剑击")),
					int(itd_e.get("est_damage", 0)),
				], 11, Color("#a32116") if chg_flag else SUMI_INK)
				var e_id_i := str(itd_e.get("id", ""))
				var e_nm_i := str(itd_e.get("full_name", itd_e.get("name", "敌")))
				var e_hp_i := float(itd_e.get("hp", 100))
				var e_max_i := maxf(1.0, float(itd_e.get("max_hp", 100)))
				var e_ov := _active_mood_override(e_id_i, e_nm_i)
				var e_mood := str(e_ov.get("mood", ""))
				if e_mood.is_empty():
					if bool(itd_e.get("stunned", false)) or bool(itd_e.get("debuffed", false)) or (e_hp_i / e_max_i <= 0.45):
						e_mood = "worried"
					elif chg_flag or int(itd_e.get("est_damage", 0)) >= 6:
						e_mood = "fierce"
					else:
						e_mood = "smile"
				var hrow := HBoxContainer.new()
				hrow.name = "EnemyIntentRow_%d" % int(itd_e.get("index", idx_int))
				hrow.add_theme_constant_override("separation", 5)
				var av_tex := _texture_for(e_id_i, e_mood, e_nm_i)
				if av_tex != null:
					var e_av := TextureRect.new()
					e_av.name = "IntentUnitAvatar"
					e_av.custom_minimum_size = Vector2(24, 24)
					e_av.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
					e_av.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
					e_av.texture = av_tex
					hrow.add_child(e_av)
				if itd_e.has("mask_phase") and int(itd_e.get("mask_phase", -1)) >= 0:
					var m_icon := TextureRect.new()
					m_icon.name = "IntentMaskIcon"
					m_icon.custom_minimum_size = Vector2(22, 22)
					m_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
					m_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
					var m_at := AtlasTexture.new()
					m_at.atlas = TEX_MO_MASK_PHASES
					m_at.region = Rect2(clampi(int(itd_e["mask_phase"]), 0, 3) * 128, 0, 128, 128)
					m_icon.texture = m_at
					hrow.add_child(m_icon)
				hrow.add_child(row_lbl)
				_intent_box.add_child(hrow)
			_intent_panel.visible = true
	var pb_txt := str(st.get("puzzle_banner", ""))
	if is_instance_valid(_puzzle_banner) and is_instance_valid(_puzzle_banner_lbl):
		_puzzle_banner.visible = active and not pb_txt.is_empty() and not _settlement_visible
		if _puzzle_banner.visible:
			_puzzle_banner_lbl.text = pb_txt
	var db: Dictionary = st.get("dual_boss_hud", {}) as Dictionary
	if is_instance_valid(_dual_boss_bar) and is_instance_valid(_dual_boss_lbl):
		_dual_boss_bar.visible = active and not db.is_empty() and not (is_instance_valid(_puzzle_banner) and _puzzle_banner.visible) and not _settlement_visible
		if _dual_boss_bar.visible:
			var sh_tag := " · 剑罡×%d" % int(db.get("cang_shield", 0)) if int(db.get("cang_shield", 0)) > 0 else ""
			var chg_tag := " · [蓄力重招!]" if bool(db.get("guan_charging", false)) else ""
			_dual_boss_lbl.text = "【%s】苍玄 %d/%d%s ｜ 余观涛 %d/%d%s" % [
				str(db.get("phase_label", "双宗试剑")),
				int(db.get("cang_hp", 0)), int(db.get("cang_max", 40)), sh_tag,
				int(db.get("guan_hp", 0)), int(db.get("guan_max", 32)), chg_tag,
			]
	if is_instance_valid(_turn_banner):
		var sub_top := (is_instance_valid(_puzzle_banner) and _puzzle_banner.visible) or (is_instance_valid(_dual_boss_bar) and _dual_boss_bar.visible)
		_turn_banner.offset_top = 126 if sub_top else 86
	if is_instance_valid(_coach_banner) and is_instance_valid(_coach_banner_lbl):
		var c_step := int(st.get("first_battle_coach_step", 4))
		var c_done := bool(st.get("first_battle_coach_done", false)) or SettingsStore.is_first_battle_coach_done()
		var show_coach := active and phase == "player_input" and not bool(st.get("auto_pilot", false)) and not _settlement_visible and not c_done and c_step >= 1 and c_step <= 3 and not (is_instance_valid(_puzzle_banner) and _puzzle_banner.visible)
		_coach_wanted = show_coach and not _wentian_trial
		_sync_coach_banner_visibility()
		if show_coach:
			var sub_top_c := (is_instance_valid(_dual_boss_bar) and _dual_boss_bar.visible)
			_coach_banner.offset_top = 152 if sub_top_c else 118
			match c_step:
				1:
					_coach_banner_lbl.text = "【初阵指引 1/3】点击金色六角格走位，按 Z 撤步，也可直接选招"
				2:
					_coach_banner_lbl.text = "【初阵指引 2/3】点选底部招式圆盘（或按 1–6）锁定红色目标释放武学"
				3:
					_coach_banner_lbl.text = "【初阵指引 3/3】点右下「调息」结束行动，或按 B 托管"
	var bkey := "%d:%s:%d" % [int(st.get("round", 1)), phase, int(st.get("active_hero", -1))]
	if bkey != _last_banner_key and (phase == "player_input" or phase == "animating_enemy"):
		_last_banner_key = bkey
		if phase == "animating_enemy":
			show_turn_banner("第 %d 回合 · 敌方行动" % int(st.get("round", 1)), true)
		else:
			var h_now: Dictionary = st.get("hero", {})
			var h_disp := str(h_now.get("name", "我方行动"))
			var eq_t_ban := str(st.get("equipped_title", ""))
			if int(h_now.get("index", 0)) == 0 and not eq_t_ban.is_empty():
				h_disp = "「%s」%s" % [eq_t_ban, h_disp]
			show_turn_banner("第 %d 回合 · %s" % [int(st.get("round", 1)), h_disp], false)

	for ch: Node in _turn_bar.get_children():
		ch.queue_free()
	for e: Dictionary in st.get("turn_order", []):
		var team := int(e.get("team", 0))
		var is_act := bool(e.get("active", false))
		var is_dead := bool(e.get("dead", false))
		var txt := str(e.get("name", ""))
		if bool(e.get("charging", false)):
			txt += "蓄"
		var vert_chars: Array[String] = []
		for ci: int in mini(4, txt.length()):
			vert_chars.append(txt.substr(ci, 1))
		var vert_txt := "\n".join(vert_chars)
		var chip := PanelContainer.new()
		chip.name = "TurnChip_%d" % int(e.get("index", 0))
		chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chip.custom_minimum_size = Vector2(30, 62 if is_act else 56)
		var chip_bg := GLASS_DISABLED if is_dead else (IVORY_ACTIVE if (team == 0 and is_act) else (Color(0.92, 0.96, 0.93, 0.84) if team == 0 else Color(0.98, 0.92, 0.90, 0.84)))
		var chip_brd := Color(0.68, 0.68, 0.65, 0.40) if is_dead else (Color("#c49746") if (team == 0 and is_act) else (Color(0.48, 0.68, 0.59, 0.68) if team == 0 else Color(0.79, 0.48, 0.42, 0.68)))
		chip.add_theme_stylebox_override("panel", _mist_style(chip_bg, chip_brd, 10, 2 if is_act else 1, 5.0, 5.0, 6.0, 6.0))
		var chip_col := Color("#787c76") if is_dead else (Color("#694414") if (team == 0 and is_act) else (INK_JADE if team == 0 else INK_VERMILION))
		var clbl := _label(vert_txt, 10, chip_col)
		clbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		clbl.add_theme_constant_override("line_spacing", -3)
		if e.has("mask_phase") and int(e.get("mask_phase", -1)) >= 0 and not is_dead:
			var cvb := VBoxContainer.new()
			cvb.add_theme_constant_override("separation", 1)
			cvb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var m_tr := TextureRect.new()
			m_tr.name = "MaskPhaseBadge"
			m_tr.custom_minimum_size = Vector2(20, 20)
			m_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			m_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			m_tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var at_c := AtlasTexture.new()
			at_c.atlas = TEX_MO_MASK_PHASES
			at_c.region = Rect2(clampi(int(e["mask_phase"]), 0, 3) * 128, 0, 128, 128)
			m_tr.texture = at_c
			cvb.add_child(m_tr)
			cvb.add_child(clbl)
			chip.add_child(cvb)
		else:
			chip.add_child(clbl)
		var c_intent: Variant = e.get("intent", {})
		if team == 1 and c_intent is Dictionary and not (c_intent as Dictionary).is_empty():
			var itd := c_intent as Dictionary
			chip.tooltip_text = "%s · 下回合招式：%s（估 %d 伤 · %d格）" % [str(e.get("name", "")), str(itd.get("label", "")), int(itd.get("est_damage", 0)), int(itd.get("range", 1))]
		_turn_bar.add_child(chip)

	var hero: Dictionary = st.get("hero", {})
	_portrait_card.visible = not hero.is_empty()
	if not hero.is_empty():
		var h_id := str(hero.get("id", "jiang"))
		var h_nm := str(hero.get("name", ""))
		var h_ov := _active_mood_override(h_id, h_nm)
		var fc_preview := str(st.get("forecast", ""))
		var hud_mood := str(h_ov.get("mood", ""))
		var mood_reason := str(h_ov.get("reason", ""))
		if hud_mood.is_empty():
			var hp_r := float(hero.get("hp", 100)) / maxf(1.0, float(hero.get("max_hp", 100)))
			if hp_r <= 0.45 or bool(hero.get("debuffed", false)):
				hud_mood = "worried"
				mood_reason = "危血" if hp_r <= 0.45 else "受制"
			elif bool(hero.get("selected_skill_fierce", false)) or phase == "animating_player" or (phase == "player_input" and (fc_preview.begins_with("【出招预判】") or ("可斩敌" in fc_preview) or ("破招" in fc_preview) or int(hero.get("qi", 0)) >= 75)):
				hud_mood = "fierce"
				mood_reason = "绝招" if bool(hero.get("selected_skill_fierce", false)) else "蓄势"
			elif bool(hero.get("ward", false)):
				hud_mood = "smile"
				mood_reason = "凝盾"
			else:
				hud_mood = "smile"
				mood_reason = "从容"
		_portrait_rect.texture = _portrait_tex(hero, hud_mood)
		var final_hero_mood := "worried" if (float(hero.get("hp", 100)) / maxf(1.0, float(hero.get("max_hp", 100))) <= 0.45) else hud_mood
		_apply_hero_mood_badge(final_hero_mood, mood_reason)
		var mood_k := "%s:%s" % [_resolve_unit_id(h_id, h_nm), final_hero_mood]
		if mood_k != _last_hero_mood_key:
			_last_hero_mood_key = mood_k
			_animate_portrait_mood_pop(final_hero_mood)
		_name_lbl.text = "%s  ·  朝%s  ·  %s" % [str(hero.get("name", "")), str(hero.get("facing", "右")), ("已移动" if bool(hero.get("moved", false)) else "可走 %d 格" % int(hero.get("move_steps", 2)))]
		_hp_bar.max_value = maxi(1, int(hero.get("max_hp", 1)))
		_hp_bar.value = int(hero.get("hp", 0))
		_hp_lbl.text = " %d/%d" % [int(hero.get("hp", 0)), int(hero.get("max_hp", 1))]
		_qi_bar.value = int(hero.get("qi", 0))
		_qi_lbl.text = " %d/100" % int(hero.get("qi", 0))
		var style_tag := str(st.get("style_battle_tag", "松风正剑 · 稳守"))
		var style_desc := str(st.get("style_desc", ""))
		_gongti_lbl.text = "剑路 · %s｜功体 · %s" % [style_tag, str(st.get("gongti", ""))]
		var tip_parts: Array[String] = []
		if not style_desc.is_empty():
			tip_parts.append("【剑路】" + style_desc)
		var g_desc := str(st.get("gongti_desc", ""))
		if not g_desc.is_empty():
			tip_parts.append("【功体】" + g_desc)
		var t_name := str(st.get("talent_name", ""))
		if not t_name.is_empty():
			tip_parts.append("【命格】" + t_name)
		var eq_sum := str(st.get("equip_summary_text", ""))
		if not eq_sum.is_empty():
			tip_parts.append("【装备】" + eq_sum)
		var set_sum := str(st.get("set_summary_text", ""))
		if not set_sum.is_empty() and set_sum != "未成套":
			tip_parts.append("【套装】" + set_sum)
		_gongti_lbl.tooltip_text = "\n".join(tip_parts)
		for ch2: Node in _status_row.get_children():
			_status_row.remove_child(ch2)
			ch2.queue_free()
		for s_txt: String in hero.get("statuses", []):
			_status_row.add_child(_pill(s_txt, _status_color(s_txt)))
		if is_instance_valid(_relic_row):
			for ch_r: Node in _relic_row.get_children():
				_relic_row.remove_child(ch_r)
				ch_r.queue_free()
			var act_hero_idx := int(hero.get("index", 0))
			if act_hero_idx == 0:
				var eq_t_card := str(st.get("equipped_title", ""))
				if not eq_t_card.is_empty():
					var t_badge := _pill("「%s」" % eq_t_card, Color("#c85a3a"))
					t_badge.name = "HeroTitlePill"
					t_badge.tooltip_text = "当前功业碑佩戴称号：%s" % eq_t_card
					_relic_row.add_child(t_badge)
				for rp_v: Variant in (st.get("active_relic_passives", []) as Array):
					if rp_v is Dictionary:
						var rp := rp_v as Dictionary
						var rp_pill := _pill("★ " + str(rp.get("name", "")), Color(str(rp.get("color_hex", "#ffd970"))))
						rp_pill.name = "RelicPill_" + str(rp.get("id", ""))
						rp_pill.tooltip_text = "【名器战中特技】%s\n%s" % [str(rp.get("name", "")), str(rp.get("desc", ""))]
						_relic_row.add_child(rp_pill)
			else:
				var c_tier := str(st.get("companion_tier_label", ""))
				if not c_tier.is_empty():
					var t_pill := _pill(c_tier, Color("#6bb89e"))
					t_pill.name = "CompanionTierPill"
					_relic_row.add_child(t_pill)
				var c_rel: Dictionary = st.get("companion_relic", {}) as Dictionary
				if not c_rel.is_empty():
					var c_pill := _pill("★ " + str(c_rel.get("name", "")), Color(str(c_rel.get("color_hex", "#8ce8ff"))))
					c_pill.name = "RelicPill_" + str(c_rel.get("id", ""))
					c_pill.tooltip_text = "【同门传兵特技】%s\n%s" % [str(c_rel.get("passive_name", "")), str(c_rel.get("effect_desc", ""))]
					_relic_row.add_child(c_pill)

	var player_turn := phase == "player_input"
	for ch_pr: Node in _practice_bar.get_children():
		_practice_bar.remove_child(ch_pr)
		ch_pr.queue_free()
	var is_practice := bool(st.get("all_arts_practice", false))
	_practice_bar.visible = is_practice
	if is_practice:
		var style_short := str(st.get("practice_style_short", "松风"))
		var page_lbl := str(st.get("practice_page_label", "蜀山正剑 1/3"))
		var p_style_btn := Button.new()
		p_style_btn.name = "HudPracticeStyleBtn"
		p_style_btn.focus_mode = Control.FOCUS_NONE
		p_style_btn.text = "切派[T]：" + style_short
		p_style_btn.disabled = not player_turn
		p_style_btn.custom_minimum_size = Vector2(106, 26)
		p_style_btn.add_theme_font_size_override("font_size", 13)
		_apply_pill_btn_skin(p_style_btn, true)
		p_style_btn.pressed.connect(func() -> void:
			if controller != null and controller.has_method("cycle_hero_sword_style"):
				controller.call("cycle_hero_sword_style")
		)
		_practice_bar.add_child(p_style_btn)

		var p_art_btn := Button.new()
		p_art_btn.name = "HudPracticeArtsBtn"
		p_art_btn.focus_mode = Control.FOCUS_NONE
		p_art_btn.text = "换招[V]：" + page_lbl
		p_art_btn.disabled = not player_turn
		p_art_btn.custom_minimum_size = Vector2(138, 26)
		p_art_btn.add_theme_font_size_override("font_size", 13)
		_apply_pill_btn_skin(p_art_btn, false)
		p_art_btn.pressed.connect(func() -> void:
			if controller != null and controller.has_method("cycle_hero_martial_page"):
				controller.call("cycle_hero_martial_page")
		)
		_practice_bar.add_child(p_art_btn)

		var p_qi_btn := Button.new()
		p_qi_btn.name = "HudPracticeQiBtn"
		p_qi_btn.focus_mode = Control.FOCUS_NONE
		p_qi_btn.text = "满气清冷[G]"
		p_qi_btn.disabled = not player_turn
		p_qi_btn.custom_minimum_size = Vector2(98, 26)
		p_qi_btn.add_theme_font_size_override("font_size", 13)
		_apply_pill_btn_skin(p_qi_btn, false)
		p_qi_btn.pressed.connect(func() -> void:
			if controller != null and controller.has_method("refill_practice_qi"):
				controller.call("refill_practice_qi")
		)
		_practice_bar.add_child(p_qi_btn)

		var tier_lbl := str(st.get("practice_tier_label", "兔蛇轻练"))
		var p_tier_btn := Button.new()
		p_tier_btn.name = "HudPracticeTierBtn"
		p_tier_btn.focus_mode = Control.FOCUS_NONE
		p_tier_btn.text = "换靶[N]：" + tier_lbl
		p_tier_btn.disabled = not player_turn
		p_tier_btn.custom_minimum_size = Vector2(138, 26)
		p_tier_btn.add_theme_font_size_override("font_size", 13)
		_apply_pill_btn_skin(p_tier_btn, false)
		p_tier_btn.pressed.connect(func() -> void:
			if controller != null and controller.has_method("cycle_practice_tier"):
				controller.call("cycle_practice_tier")
		)
		_practice_bar.add_child(p_tier_btn)

		var p_duet_btn := Button.new()
		p_duet_btn.name = "HudPracticeDuetBtn"
		p_duet_btn.focus_mode = Control.FOCUS_NONE
		p_duet_btn.text = "合击试演[C]"
		p_duet_btn.tooltip_text = "搭档自动站到砚秋身旁、真气充满，立即对射程内敌人施放双人合击"
		p_duet_btn.disabled = not player_turn
		p_duet_btn.custom_minimum_size = Vector2(104, 26)
		p_duet_btn.add_theme_font_size_override("font_size", 13)
		_apply_pill_btn_skin(p_duet_btn, true)
		p_duet_btn.pressed.connect(func() -> void:
			if controller != null and controller.has_method("demo_duet_combo"):
				controller.call("demo_duet_combo")
		)
		_practice_bar.add_child(p_duet_btn)

	for ch_ts: Node in _tianshu_bar.get_children():
		_tianshu_bar.remove_child(ch_ts)
		ch_ts.queue_free()
	var tianshu_list: Array = st.get("tianshu", []) as Array
	_tianshu_bar.visible = not tianshu_list.is_empty()
	for td_v: Variant in tianshu_list:
		if td_v is Dictionary:
			var td := td_v as Dictionary
			var ts_id := str(td.get("id", ""))
			var ts_used := bool(td.get("used", false))
			var ts_usable := bool(td.get("usable", false)) and player_turn
			var ts_btn := Button.new()
			ts_btn.name = "HudTianshu_" + ts_id
			ts_btn.focus_mode = Control.FOCUS_NONE
			ts_btn.text = ("★ %s (%d气)" % [str(td.get("label", "")), int(td.get("cost", 25))]) if not ts_used else ("%s·已施" % str(td.get("label", "")))
			ts_btn.disabled = not ts_usable
			ts_btn.tooltip_text = str(td.get("desc", ""))
			ts_btn.custom_minimum_size = Vector2(118, 26)
			ts_btn.add_theme_font_size_override("font_size", 13)
			ts_btn.add_theme_stylebox_override("normal", _mist_style(IVORY_ACTIVE if ts_usable else GLASS_DISABLED, BRD_OCHRE if ts_usable else Color(0.58, 0.62, 0.58, 0.58), 10, 1, 6.0, 6.0, 3.0, 3.0))
			ts_btn.add_theme_stylebox_override("hover", _mist_style(Color(1.0, 0.97, 0.89, 0.92), Color("#c49746"), 10, 2, 6.0, 6.0, 3.0, 3.0))
			ts_btn.add_theme_stylebox_override("disabled", _mist_style(GLASS_DISABLED, Color(0.58, 0.62, 0.58, 0.58), 10, 1, 6.0, 6.0, 3.0, 3.0))
			ts_btn.add_theme_color_override("font_color", INK_OCHRE if ts_usable else Color("#505a54"))
			ts_btn.add_theme_color_override("font_hover_color", Color("#52360c"))
			ts_btn.add_theme_color_override("font_disabled_color", Color("#505a54"))
			ts_btn.pressed.connect(func() -> void:
				if controller != null:
					controller.call("cast_tianshu", ts_id)
			)
			_tianshu_bar.add_child(ts_btn)

	for ch3: Node in _skill_dock.get_children():
		_skill_dock.remove_child(ch3)
		ch3.queue_free()
	for sk: Dictionary in st.get("skills", []):
		_skill_dock.add_child(_skill_slot(sk, player_turn))
	var fc_txt := (str(st.get("forecast", "")) if player_turn else "敌方行动中……").strip_edges()
	while fc_txt.ends_with("|") or fc_txt.ends_with("｜"):
		fc_txt = fc_txt.left(fc_txt.length() - 1).strip_edges()
	_forecast_lbl.text = fc_txt
	if is_instance_valid(_forecast_panel):
		_forecast_panel.visible = not fc_txt.is_empty()
		if _forecast_panel.visible:
			if ("可斩敌" in fc_txt) or ("破招" in fc_txt):
				_forecast_panel.add_theme_stylebox_override("panel", _mist_style(IVORY_ACTIVE, BRD_ROSE, 8, 2, 8.0, 8.0, 4.0, 4.0))
				_forecast_lbl.add_theme_color_override("font_color", INK_VERMILION)
			elif fc_txt.begins_with("【出招预判】"):
				_forecast_panel.add_theme_stylebox_override("panel", _mist_style(ROSE_MIST, BRD_ROSE, 8, 1, 8.0, 8.0, 4.0, 4.0))
				_forecast_lbl.add_theme_color_override("font_color", INK_VERMILION)
			elif fc_txt.begins_with("【走位预判】"):
				if "路所指" in fc_txt:
					_forecast_panel.add_theme_stylebox_override("panel", _mist_style(IVORY_ACTIVE, BRD_OCHRE, 8, 1, 8.0, 8.0, 4.0, 4.0))
					_forecast_lbl.add_theme_color_override("font_color", INK_OCHRE)
				else:
					_forecast_panel.add_theme_stylebox_override("panel", _mist_style(CELADON_MIST, BRD_JADE, 8, 1, 8.0, 8.0, 4.0, 4.0))
					_forecast_lbl.add_theme_color_override("font_color", INK_JADE)
			else:
				_forecast_panel.add_theme_stylebox_override("panel", _mist_style(Color(0.97, 0.95, 0.91, 0.86), BRD_CELADON, 8, 1, 8.0, 8.0, 4.0, 4.0))
				_forecast_lbl.add_theme_color_override("font_color", INK_PRIMARY if player_turn else INK_SECONDARY)

	for ch4: Node in _elixir_menu.get_children():
		_elixir_menu.remove_child(ch4)
		ch4.queue_free()
	for el: Dictionary in st.get("elixirs", []):
		var cnt := int(el.get("count", 0))
		var eb := Button.new()
		eb.name = "HudElixir_" + str(el.get("id", ""))
		eb.text = "[%s]%s×%d" % [str(el.get("hk", "")), str(el.get("name", "")), cnt]
		eb.disabled = cnt <= 0 or not player_turn
		eb.focus_mode = Control.FOCUS_NONE
		eb.add_theme_font_size_override("font_size", 14)
		_apply_pill_btn_skin(eb, false)
		var eid := str(el.get("id", ""))
		eb.pressed.connect(func() -> void:
			if controller != null:
				controller.call("use_elixir", eid)
				_elixir_menu.visible = false
		)
		_elixir_menu.add_child(eb)
	var can_undo := bool(st.get("can_undo_move", false))
	var can_undo_turn := bool(st.get("can_undo_turn", false))
	for btn_b: Button in [_undo_btn, _undo_turn_btn, _facing_btn, _elixir_btn, _meditate_btn]:
		if is_instance_valid(btn_b):
			if btn_b == _undo_btn:
				btn_b.disabled = (not player_turn) or (not can_undo)
			elif btn_b == _undo_turn_btn:
				btn_b.disabled = (not player_turn) or (not can_undo_turn)
			else:
				btn_b.disabled = not player_turn
	if is_instance_valid(_weapon_swap_btn):
		var can_swap_w := bool(st.get("can_swap_weapon", false))
		_weapon_swap_btn.visible = can_swap_w
		_weapon_swap_btn.disabled = (not player_turn) or (not can_swap_w)
		if can_swap_w:
			_weapon_swap_btn.text = str(st.get("swap_weapon_label", "换兵[E]"))

	var hov: Dictionary = st.get("hover", {})
	var hov_t: Dictionary = st.get("hover_terrain", {}) as Dictionary
	_hover_card.visible = (not hov.is_empty()) or (not hov_t.is_empty())
	if _hover_card.visible:
		_hover_card.offset_top = (_intent_panel.offset_top + maxf(54.0, _intent_panel.size.y) + 8.0) if (is_instance_valid(_intent_panel) and _intent_panel.visible) else 86.0
	if not hov.is_empty():
		var hov_id := str(hov.get("id", ""))
		var hov_nm := str(hov.get("name", ""))
		var hov_hp_r := float(hov.get("hp", 100)) / maxf(1.0, float(hov.get("max_hp", 100)))
		var hov_ov := _active_mood_override(hov_id, hov_nm)
		var hov_mood := str(hov_ov.get("mood", ""))
		if hov_mood.is_empty():
			if bool(hov.get("stunned", false)) or hov_hp_r <= 0.45:
				hov_mood = "worried"
			elif bool(hov.get("charging", false)) or int(hov.get("qi", 0)) >= 75:
				hov_mood = "fierce"
			else:
				hov_mood = "smile"
		if is_instance_valid(_hover_portrait):
			var ht := _texture_for(hov_id, hov_mood, hov_nm)
			_hover_portrait.texture = ht
			_hover_portrait.visible = (ht != null)
		var h_m_tag := "微笑" if hov_mood == "smile" else ("正色" if hov_mood == "fierce" else "微惊")
		var lines := "%s%s（%s）\n气血 %d/%d · 朝%s" % [("【敌】" if int(hov.get("team", 0)) == 1 else "【我】"), hov_nm, h_m_tag, int(hov.get("hp", 0)), int(hov.get("max_hp", 1)), str(hov.get("facing", ""))]
		var sts: Array = hov.get("statuses", [])
		if not sts.is_empty():
			lines += "\n状态：" + "、".join(sts)
		if bool(hov.get("charging", false)):
			var hov_it_chk: Dictionary = hov.get("intent", {}) as Dictionary if hov.get("intent") is Dictionary else {}
			if bool(hov_it_chk.get("locked", false)):
				lines += "\n下回合：朱砂锁格杀招（避框落空 / 震退拆锁 / 破势断招）"
			else:
				lines += "\n下回合：蓄势重招！可用破招打断"
		if int(hov.get("team", 0)) == 1:
			var hov_intent: Variant = hov.get("intent", {})
			if hov_intent is Dictionary and not (hov_intent as Dictionary).is_empty():
				var hitd := hov_intent as Dictionary
				lines += "\n下回合招式：%s（估 %d 伤 · %d格 · %s）" % [str(hitd.get("label", "")), int(hitd.get("est_damage", 0)), int(hitd.get("range", 1)), str(hitd.get("hint", ""))]
				if not str(hitd.get("target_name", "")).is_empty():
					lines += "\n拟指目标：%s · 应对：%s" % [str(hitd.get("target_name", "")), str(hitd.get("counter_hint", ""))]
		if int(hov.get("team", 0)) == 1 and int(hov.get("threat_count", 0)) > 0:
			lines += "\n下回合威胁：%d 格（橙红威胁格）" % int(hov.get("threat_count", 0))
		_hover_lbl.text = lines
	elif not hov_t.is_empty():
		if is_instance_valid(_hover_portrait):
			_hover_portrait.visible = false
		_hover_lbl.text = "【地形玄机 · %s】\n%s\n步入此格即可触发场域地利" % [str(hov_t.get("title", "")), str(hov_t.get("short_rule", ""))]


func _skill_slot(sk: Dictionary, player_turn: bool) -> Button:
	var b := Button.new()
	b.name = "HudSkill_" + str(sk.get("id", ""))
	b.focus_mode = Control.FOCUS_NONE
	var vp_w_sk := get_viewport_rect().size.x if is_inside_tree() else 1440.0
	var ultra_narrow := _is_narrow and vp_w_sk > 0.0 and vp_w_sk < 430.0
	var slot_px := (62 if ultra_narrow else 64) if _is_narrow else 78
	b.custom_minimum_size = Vector2(slot_px, slot_px)
	b.text = ""
	var lbl := str(sk.get("label", "")).replace("★", "")
	var dot_pos := lbl.find("·")
	var short := lbl.substr(dot_pos + 1, 2) if (dot_pos >= 0 and dot_pos + 1 < lbl.length()) else lbl.substr(0, 2)
	var cost := int(sk.get("cost", 0))
	var cost_txt := ("+%d" % (-cost)) if cost < 0 else str(cost)
	var cd := int(sk.get("cd", 0))
	var is_counter := bool(sk.get("can_counter_charge", false)) and bool(sk.get("usable", false)) and player_turn
	b.tooltip_text = ("%s[%s] %s\n%s" % [("[破蓄] " if is_counter else ""), str(sk.get("hk", "")), lbl, str(sk.get("desc", ""))])
	var is_sig := bool(sk.get("style_sig", false))
	var is_sel := bool(sk.get("selected", false))
	var is_usable := bool(sk.get("usable", false)) and player_turn
	var is_combo := bool(sk.get("combo", false))
	var rad := int(slot_px / 2)

	var norm_bg := Color(0.97, 0.95, 0.91, 0.78)
	var norm_brd := Color(0.56, 0.66, 0.61, 0.66)
	var norm_bw := 1
	if is_counter:
		norm_bg = Color(0.99, 0.91, 0.87, 0.90)
		norm_brd = Color("#c96248")
		norm_bw = 2
	elif is_sel:
		norm_bg = Color(0.99, 0.96, 0.86, 0.90)
		norm_brd = Color("#c49746")
		norm_bw = 2
	elif is_combo:
		norm_bg = Color(0.95, 0.93, 0.98, 0.82)
		norm_brd = Color("#8f74b8")
	elif is_sig or bool(sk.get("ult", false)):
		norm_bg = Color(0.96, 0.95, 0.89, 0.82)
		norm_brd = Color("#b5985c")

	b.add_theme_stylebox_override("normal", _mist_style(norm_bg, norm_brd, rad, norm_bw, 4.0, 4.0, 4.0, 4.0))
	b.add_theme_stylebox_override("hover", _mist_style(Color(0.99, 0.97, 0.92, 0.90), Color("#bfa05a"), rad, 2, 4.0, 4.0, 4.0, 4.0))
	b.add_theme_stylebox_override("pressed", _mist_style(Color(0.96, 0.93, 0.84, 0.92), Color("#b5893a"), rad, 2, 4.0, 4.0, 4.0, 4.0))
	b.add_theme_stylebox_override("disabled", _mist_style(Color(0.92, 0.91, 0.89, 0.44), Color(0.68, 0.68, 0.65, 0.40), rad, 1, 4.0, 4.0, 4.0, 4.0))
	b.disabled = not is_usable

	var col_v := VBoxContainer.new()
	col_v.name = "SkillLabelBox"
	col_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col_v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	col_v.alignment = BoxContainer.ALIGNMENT_CENTER
	col_v.add_theme_constant_override("separation", -2 if _is_narrow else -1)
	b.add_child(col_v)

	var hk_str := str(sk.get("hk", ""))
	if not hk_str.is_empty():
		var hk_lbl := Label.new()
		hk_lbl.name = "SkillHotkeyBadge"
		hk_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hk_lbl.text = "[%s]" % hk_str
		hk_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hk_lbl.add_theme_font_size_override("font_size", 11 if _is_narrow else 12)
		hk_lbl.add_theme_color_override("font_color", Color("#85571a") if is_sel else (Color("#54645c") if is_usable else Color("#8b8e8a")))
		col_v.add_child(hk_lbl)

	var name_l := Label.new()
	name_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	name_l.text = short
	name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_l.add_theme_font_size_override("font_size", 15 if _is_narrow else 17)
	name_l.add_theme_color_override("font_color", Color("#8a2f1d") if is_sel else (Color("#1a211d") if is_usable else Color("#7d7b74")))
	name_l.add_theme_color_override("font_outline_color", Color(1.0, 0.99, 0.96, 0.55))
	name_l.add_theme_constant_override("outline_size", 1)
	col_v.add_child(name_l)

	var sub_l := Label.new()
	sub_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh_tag := str(sk.get("shape", "单"))
	sub_l.text = "隔%d" % cd if cd > 0 else ("格挡态" if sh_tag == "格" else ("%s·%s" % [cost_txt, sh_tag]))
	sub_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_l.add_theme_font_size_override("font_size", 12 if _is_narrow else 13)
	var sub_col := Color("#8a8880") if not is_usable else (Color("#a63324") if cd > 0 else (Color("#18664e") if cost < 0 else Color("#664b20")))
	sub_l.add_theme_color_override("font_color", sub_col)
	col_v.add_child(sub_l)

	var sid := str(sk.get("id", ""))
	b.pressed.connect(func() -> void:
		if controller != null:
			controller.call("select_skill", sid)
	)
	return b


func _unhandled_input(event: InputEvent) -> void:
	if is_inside_tree() and visible and _guide_visible and event is InputEventKey and event.pressed and not event.echo:
		if (event as InputEventKey).keycode == KEY_ESCAPE:
			var vp := get_viewport()
			if vp != null and vp.is_inside_tree():
				vp.set_input_as_handled()
			toggle_tactical_guide()
