extends Control
class_name XiakeCultivationStage

## 《侠客风云传》风全屏蜀山养成舞台：
##   Layer 1: 全屏水墨实景 + 深木窗框青松盆景 + 左上心情圆像/牌匾/精力金葫芦 + 右上红灯笼时辰 + 底部紫穗宣纸 8 图标指令卷轴
##   Layer 2: 练剑/调息/技艺时中央弹出宣纸木画架（Q版动态演练 + 数值涨落），底部卷轴自动翻为竖排墨笔属性条
##   Layer 3: 闲逛与同门/师父交谈时全屏前景大号 Q 版立绘同台 + 指向说话人的漫画圆角对白气泡

const SliceDirector := preload("res://scripts/chapter1/chapter1_slice_director.gd")
const JourneyDirector := preload("res://scripts/chapter1/chapter1_full_journey_director.gd")
const MonthDirector := preload("res://scripts/chapter1/xiake_month_director.gd")
const WuxiaUiSfx := preload("res://scripts/chapter1/wuxia_ui_sfx.gd")
const StrollEncountersScript := preload("res://scripts/chapter1/xiake_stroll_encounters.gd")
const XiakeCharacterActor := preload("res://scripts/chapter1/xiake_character_actor.gd")
const SeasonalWeather := preload("res://scripts/chapter1/xiake_seasonal_weather.gd")
const ScenicLivingLayer := preload("res://scripts/chapter1/xiake_scenic_living_layer.gd")
const ScenicWalkerCls := preload("res://scripts/chapter1/xiake_scenic_walker_layer.gd")
const VisualWidgets := preload("res://scripts/chapter1/wuxia_visual_widgets.gd")
const WestLakeTenViewsScript := preload("res://scripts/chapter1/westlake_ten_views_director.gd")
const ChengduBashuViewsScript := preload("res://scripts/chapter1/chengdu_bashu_views_director.gd")

const TEX_JIANG_STAND := preload("res://assets/art/chapter1_cast/jiang_standing.webp")
const TEX_XIAOTANG := preload("res://assets/art/chapter1_cast/disciple_xiaotang.webp")
const TEX_YUNZHOU := preload("res://assets/art/chapter1_cast/disciple_yunzhou.webp")
const TEX_GUANTAO := preload("res://assets/art/chapter1_cast/uncle_guantao.webp")
const TEX_TINGLAN := preload("res://assets/art/tinglan/back-mountain.webp")
const TEX_YE_ZHIXIAN := preload("res://assets/art/v2/ye-zhixian-v2.png")
const TEX_COMBAT_POSES := preload("res://assets/art/chapter1_cast/hd2d_combat_poses.webp")

const TEX_EASEL_SWORD := preload("res://assets/art/xiake_easel/easel_sword_practice.webp")
const TEX_EASEL_DAO := preload("res://assets/art/xiake_easel/easel_meditate_dao.webp")
const TEX_EASEL_TEA := preload("res://assets/art/xiake_easel/easel_stroll_tea.webp")
const TEX_EASEL_FORGE := preload("res://assets/art/xiake_easel/easel_forge_arts.webp")

const TEX_ICON_MARTIAL := preload("res://assets/art/xiake_ui/icon_martial.webp")
const TEX_ICON_DAO := preload("res://assets/art/xiake_ui/icon_dao.webp")
const TEX_ICON_ARTS := preload("res://assets/art/xiake_ui/icon_arts.webp")
const TEX_ICON_STROLL := preload("res://assets/art/xiake_ui/icon_stroll.webp")
const TEX_ICON_TRAVEL := preload("res://assets/art/xiake_ui/icon_travel.webp")
const TEX_ICON_REST := preload("res://assets/art/xiake_ui/icon_rest.webp")
const TEX_ICON_BUILD := preload("res://assets/art/xiake_ui/icon_build.webp")
const TEX_ICON_JOURNAL := preload("res://assets/art/xiake_ui/icon_journal.webp")
const TEX_UI_BONSAI := preload("res://assets/art/xiake_ui/ui_bonsai.webp")
const TEX_UI_LANTERN := preload("res://assets/art/xiake_ui/ui_lantern.webp")
const TEX_UI_GOURD := preload("res://assets/art/xiake_ui/ui_gourd.webp")
const TEX_UI_ROLLER := preload("res://assets/art/xiake_ui/ui_roller_end.webp")

const VERANDA_TEX_PREFIX := "res://assets/art/xiake_ui/"
const TEX_VERANDA_HERO_CARD := VERANDA_TEX_PREFIX + "veranda_hero_card.png"
const TEX_VERANDA_AVATAR_GOURD := VERANDA_TEX_PREFIX + "veranda_avatar_gourd.png"
const TEX_VERANDA_ATTR_TAG := VERANDA_TEX_PREFIX + "veranda_attr_tag.png"
const TEX_VERANDA_CALENDAR_PANEL := VERANDA_TEX_PREFIX + "veranda_calendar_panel.png"
const TEX_VERANDA_BTN_ADVANCE := VERANDA_TEX_PREFIX + "veranda_btn_advance_jade.png"
const TEX_VERANDA_BTN_OVERVIEW := VERANDA_TEX_PREFIX + "veranda_btn_overview_bamboo.png"
const TEX_VERANDA_SEASON_ACTIVE := VERANDA_TEX_PREFIX + "veranda_season_tab_active.png"
const TEX_VERANDA_SEASON_NORMAL := VERANDA_TEX_PREFIX + "veranda_season_tab_normal.png"
const TEX_VERANDA_BAMBOO_NORMAL := VERANDA_TEX_PREFIX + "veranda_bamboo_btn_normal.png"
const TEX_VERANDA_BAMBOO_HOVER := VERANDA_TEX_PREFIX + "veranda_bamboo_btn_hover.png"
const TEX_VERANDA_BAMBOO_ALERT := VERANDA_TEX_PREFIX + "veranda_bamboo_btn_alert.png"
const TEX_VERANDA_LANTERN := VERANDA_TEX_PREFIX + "veranda_lantern.png"
const TEX_VERANDA_YEAR_PLAQUE := VERANDA_TEX_PREFIX + "veranda_year_plaque.png"
const TEX_VERANDA_SCROLL_BAR := VERANDA_TEX_PREFIX + "veranda_scroll_bar.png"
const TEX_VERANDA_HOVER_RING := VERANDA_TEX_PREFIX + "veranda_hover_ring.png"
const TEX_VERANDA_SELECTED_RING := VERANDA_TEX_PREFIX + "veranda_selected_ring.png"
const TEX_VERANDA_VERTICAL_SLIP := VERANDA_TEX_PREFIX + "veranda_vertical_slip.png"
static var _vtex_cache: Dictionary = {}

const TEX_SUB_SWORD := preload("res://assets/art/xiake_ui/sub_sword.webp")
const TEX_SUB_QI := preload("res://assets/art/xiake_ui/sub_qi.webp")
const TEX_SUB_QINGGONG := preload("res://assets/art/xiake_ui/sub_qinggong.webp")
const TEX_SUB_SPAR := preload("res://assets/art/xiake_ui/sub_spar.webp")
const TEX_SUB_HERB := preload("res://assets/art/xiake_ui/sub_herb.webp")
const TEX_SUB_TEA := preload("res://assets/art/xiake_ui/sub_tea.webp")
const TEX_SUB_CHESS := preload("res://assets/art/xiake_ui/sub_chess.webp")
const TEX_SUB_FORGE := preload("res://assets/art/xiake_ui/sub_forge.webp")

const CMD_ICON_TEXTURES := {
	"martial": TEX_ICON_MARTIAL,
	"dao": TEX_ICON_DAO,
	"arts": TEX_ICON_ARTS,
	"stroll": TEX_ICON_STROLL,
	"travel": TEX_ICON_TRAVEL,
	"rest": TEX_ICON_REST,
	"build": TEX_ICON_BUILD,
	"journal": TEX_ICON_JOURNAL,
}

const INK := Color("#2a221b")
const MUTED_INK := Color("#665a4b")
const PAPER := Color("#f5ebd6")
const PAPER_LIGHT := Color("#fbf5e8")
const WOOD_DARK := Color("#2c1f16")
const WOOD_MID := Color("#4b3524")
const GOLD := Color("#c69a47")
const GOLD_BRIGHT := Color("#f4d685")
const JADE := Color("#2d6355")
const CINNABAR := Color("#9a3529")
const PURPLE_CORD := Color("#6e439c")

const BOTTOM_SCROLL_H := 118.0
const SLOT_NAMES: Array[String] = ["卯时", "辰时", "午时", "申时", "酉时", "夜时"]
const DAY_CHARS: Array[String] = ["一", "二", "三"]
const TRAVEL_ACTION_IDS: Array[String] = [
	"go_to_mountain", "go_to_mountain_gate", "return_to_corridor",
	"return_corridor_from_gate", "go_to_town", "return_from_town",
]

const CMD_TILES := [
	{"id": "martial", "label": "习武", "vlabel": "习\n武"},
	{"id": "dao", "label": "问道", "vlabel": "问\n道"},
	{"id": "arts", "label": "技艺", "vlabel": "技\n艺"},
	{"id": "stroll", "label": "闲逛", "vlabel": "闲\n逛"},
	{"id": "travel", "label": "远行", "vlabel": "远\n行"},
	{"id": "rest", "label": "歇息", "vlabel": "歇\n息"},
	{"id": "build", "label": "剑心", "vlabel": "剑\n心"},
	{"id": "journal", "label": "功课", "vlabel": "功\n课"},
]

const SHUSHAN_TOURNEY_TIERS: Array[Dictionary] = [
	{
		"id": "tourney_round_1",
		"round_label": "第一场 · 听雨初阵",
		"opponent": "外院剑客 · 演武棍童",
		"title_reward": "听雨剑锐",
		"reward_text": "称号「听雨剑锐」· 80文 · 剑术+2 · 感悟+1",
		"flag": "tourney_round_1_won",
		"req_flag": "",
	},
	{
		"id": "tourney_round_2",
		"round_label": "第二场 · 松崖长老试",
		"opponent": "余观涛师叔 · 执律棍师",
		"title_reward": "松崖剑宗",
		"reward_text": "称号「松崖剑宗」· 120文 · 攻击+1 · 气血+8",
		"flag": "tourney_round_2_won",
		"req_flag": "tourney_round_1_won",
	},
	{
		"id": "tourney_round_3",
		"round_label": "第三场 · 问天群侠榜",
		"opponent": "江南问剑客 · 青城少侠",
		"title_reward": "蜀山剑首",
		"reward_text": "称号「蜀山剑首」· 180文 · 攻击+1 · 初真气+15 · 感悟+1",
		"flag": "tourney_round_3_won",
		"req_flag": "tourney_round_2_won",
	},
]

const FELLOW_SPAR_ROSTER: Array[Dictionary] = [
	{
		"id": "spar_fellow_tinglan",
		"name": "沈听岚",
		"style": "寒霜剑法",
		"stage_tag": "蜀山松院",
		"reward_tag": "情义+18 · 剑术+3 · 55文",
		"flag": "spar_fellow_tinglan_won",
		"aff_key": "affinity_tinglan",
	},
	{
		"id": "spar_fellow_xiaotang",
		"name": "唐小棠",
		"style": "青囊飞针",
		"stage_tag": "百草药圃",
		"reward_tag": "情义+18 · 修为+3 · 55文",
		"flag": "spar_fellow_xiaotang_won",
		"aff_key": "affinity_xiaotang",
	},
	{
		"id": "spar_fellow_yunzhou",
		"name": "顾云舟",
		"style": "墨竹扇阵",
		"stage_tag": "墨竹棋亭",
		"reward_tag": "情义+18 · 理解+3 · 55文",
		"flag": "spar_fellow_yunzhou_won",
		"aff_key": "affinity_yunzhou",
	},
	{
		"id": "spar_fellow_guantao",
		"name": "余观涛师叔",
		"style": "松风沉劲",
		"stage_tag": "问天石坛",
		"reward_tag": "全情义+8 · 剑术+4 · 80文",
		"flag": "spar_fellow_guantao_won",
		"aff_key": "",
	},
]

var open_popover_id: String = ""
var active_sub_category: String = ""
var force_stats_scroll: bool = false
var slice_collapsed: bool = false

var _cb: Dictionary = {}
var _state: Dictionary = {}
var _pack: Dictionary = {}
var _actions: Array = []
var _profile: Dictionary = {}
var _prev_stats: Dictionary = {}
var _event_view: Dictionary = {}
var _show_locked: bool = false

var _bottom_cmd_row: Control
var _bottom_sub_row: HBoxContainer
var _bottom_stats_box: Control
var _sub_hover_pill: PanelContainer
var _sub_hover_lbl: Label
var _popover_panel: PanelContainer
var _popover_title: Label
var _popover_hint: Label
var _popover_cat_nodes: Dictionary = {}
var _popover_locked_btn: Button
var _header_top_row: HBoxContainer
var _stats_popup_panel: PanelContainer
var _slice_panel: Control
var _top_left_hud: Control
var _top_right_hud: Control
var _bottom_scroll_inner: MarginContainer
var _bottom_scroll_root: Control
var _backdrop_host: Control
var _wood_frame: _WoodFrameOverlay
var _weather_layer: SeasonalWeather
var _scenic_living_layer: ScenicLivingLayer
var _scenic_walker: XiakeScenicWalkerLayer
var _day1_micro_hint: PanelContainer
var _scenic_mode: bool = false
var _scenic_exit_btn: Button
var _desk_toast: PanelContainer
var _desk_toast_lbl: Label
var _is_compact_layout: bool = false
var _novice_guide_dismissed: bool = false


func _init() -> void:
	name = "XiakeCultivationStage"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_PASS


func get_header_top_row() -> HBoxContainer:
	return _header_top_row


func setup(params: Dictionary) -> void:
	for ch: Node in get_children():
		ch.queue_free()
	_popover_cat_nodes.clear()
	_state = (params.get("state", {}) as Dictionary).duplicate(true)
	_pack = (params.get("pack", {}) as Dictionary)
	_actions = (params.get("actions", []) as Array).duplicate(true)
	_profile = (params.get("profile", {}) as Dictionary).duplicate(true)
	_prev_stats = (params.get("prev_stats", {}) as Dictionary).duplicate(true)
	_event_view = (params.get("event_view", {}) as Dictionary).duplicate(true)
	_cb = (params.get("callbacks", {}) as Dictionary)
	open_popover_id = str(params.get("open_popover", ""))
	force_stats_scroll = bool(params.get("force_stats_scroll", false))
	slice_collapsed = bool(params.get("slice_collapsed", false))
	_show_locked = bool(params.get("show_locked", false))

	var scene_surface: Control = params.get("scene_surface") as Control
	var backdrop_host := Control.new()
	backdrop_host.name = "XiakeSceneBackdropHost"
	_backdrop_host = backdrop_host
	backdrop_host.anchor_left = 0.0
	backdrop_host.anchor_right = 1.0
	backdrop_host.anchor_top = 0.0
	backdrop_host.anchor_bottom = 1.0
	backdrop_host.offset_bottom = -(BOTTOM_SCROLL_H - 18.0)
	backdrop_host.clip_contents = true
	backdrop_host.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(backdrop_host)
	if scene_surface != null and is_instance_valid(scene_surface):
		if scene_surface.get_parent() != null:
			scene_surface.reparent(backdrop_host, false)
		else:
			backdrop_host.add_child(scene_surface)
		scene_surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var name_card := scene_surface.get_node_or_null("SceneNameCard") as Control
		if name_card != null:
			name_card.visible = false

	# Soft scenic living visuals aligned to veranda desk & mountains (light shafts, mist ribbons, censer smoke, teacup steam)
	_scenic_living_layer = ScenicLivingLayer.new()
	_scenic_living_layer.name = "XiakeScenicLivingLayer"
	_scenic_living_layer.anchor_left = 0.0
	_scenic_living_layer.anchor_right = 1.0
	_scenic_living_layer.anchor_top = 0.0
	_scenic_living_layer.anchor_bottom = 1.0
	_scenic_living_layer.offset_bottom = -(BOTTOM_SCROLL_H - 18.0)
	_scenic_living_layer.z_index = 14
	_scenic_living_layer.configure("cultivation_veranda", SeasonalWeather.season_for_state(_state), StrollEncountersScript.active_tod_id(_state, false), BOTTOM_SCROLL_H)
	add_child(_scenic_living_layer)

	# Soft atmospheric seasonal particles (上旬细雨 / 中旬秋枫 / 下旬霜夜 + 灯笼暖晕)
	_weather_layer = SeasonalWeather.new()
	_weather_layer.name = "XiakeSeasonalWeatherLayer"
	_weather_layer.anchor_left = 0.0
	_weather_layer.anchor_right = 1.0
	_weather_layer.anchor_top = 0.0
	_weather_layer.anchor_bottom = 1.0
	_weather_layer.offset_bottom = -(BOTTOM_SCROLL_H - 18.0)
	_weather_layer.z_index = 15
	_weather_layer.configure(SeasonalWeather.season_for_state(_state), 1.0, true)
	add_child(_weather_layer)

	var paper_glaze := XiakeCharacterActor.create_unified_paper_glaze(
		str(_state.get("scene", "tingyu_corridor")),
		StrollEncountersScript.active_tod_id(_state, false),
		SeasonalWeather.season_for_state(_state)
	)
	paper_glaze.z_index = 17
	add_child(paper_glaze)

	# Soft atmospheric vignette along outer frame
	var wood_frame := _WoodFrameOverlay.new()
	wood_frame.name = "XiakeWoodFrameOverlay"
	_wood_frame = wood_frame
	wood_frame.bottom_scroll_h = BOTTOM_SCROLL_H
	wood_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wood_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wood_frame.z_index = 18
	add_child(wood_frame)

	var phase := str(_state.get("phase", "ready"))
	if scene_surface != null and is_instance_valid(scene_surface):
		if phase == "event":
			for sc_ch: Node in scene_surface.get_children():
				var sn := str(sc_ch.name)
				if sn.begins_with("ActorPortrait_") or sn.begins_with("ActorButton_") or sn.begins_with("ActorMotion_") or sn.begins_with("CharacterCard_") or sn == "SceneForeground":
					if sc_ch is CanvasItem:
						(sc_ch as CanvasItem).visible = false
		elif phase == "ready":
			_attach_ready_stage_actor_expressions(scene_surface)
	var confirmation: Dictionary = params.get("confirmation", {}) as Dictionary

	if not confirmation.is_empty():
		var cnode: Control = params.get("confirmation_panel") as Control
		if cnode != null:
			cnode.z_index = 45
			cnode.anchor_left = 0.5
			cnode.anchor_right = 0.5
			cnode.anchor_top = 0.0
			cnode.anchor_bottom = 0.0
			cnode.offset_left = -220
			cnode.offset_right = 220
			cnode.offset_top = 74
			cnode.offset_bottom = 220
			add_child(cnode)

	_build_top_left_hud(params)
	_build_top_right_hud(params)
	_build_bottom_scroll(phase, params)
	if phase == "ready" and confirmation.is_empty():
		_build_desk_prop_hotspots()

	var pend_ser: Dictionary = params.get("pending_serendipity", {}) as Dictionary
	_scenic_walker = null
	_day1_micro_hint = null
	if phase == "ready" and confirmation.is_empty() and scene_surface != null and is_instance_valid(scene_surface):
		_scenic_walker = ScenicWalkerCls.new()
		_scenic_walker.configure(
			str(_state.get("scene", "tingyu_corridor")),
			scene_surface,
			_backdrop_host,
			params.get("walk_pos", null),
			bool(params.get("input_locked", false)),
			not open_popover_id.is_empty()
		)
		_scenic_walker.walk_pos_changed.connect(func(sid: String, npos: Vector2) -> void:
			_invoke_cb("on_walk_moved", [sid, npos])
		)
		_scenic_walker.npc_interact_requested.connect(func(cid: String) -> void:
			_invoke_cb("open_stroll_encounter", [cid if cid in ["tinglan", "xiaotang", "yunzhou"] else ""])
		)
		_scenic_walker.walk_started.connect(func() -> void:
			if is_instance_valid(_day1_micro_hint):
				_day1_micro_hint.visible = false
		)
		add_child(_scenic_walker)

	var is_early_month := MonthDirector.is_month_mode(_state) and MonthDirector.current_turn(_state) <= 2
	if phase == "ready" and confirmation.is_empty() and (int(_state.get("day", 1)) == 1 or is_early_month) and not _novice_guide_dismissed and open_popover_id.is_empty() and pend_ser.is_empty():
		var hint_card := PanelContainer.new()
		hint_card.name = "Day1WalkMicroHint"
		hint_card.mouse_filter = Control.MOUSE_FILTER_PASS
		hint_card.z_index = 27
		hint_card.anchor_left = 0.5
		hint_card.anchor_right = 0.5
		hint_card.anchor_top = 0.0
		hint_card.offset_left = -225.0
		hint_card.offset_right = 225.0
		hint_card.offset_top = 66.0
		hint_card.offset_bottom = 100.0
		hint_card.add_theme_stylebox_override("panel", _pill_style(Color(0.969, 0.941, 0.878, 0.94), Color("#c8933d")))
		var h_row := HBoxContainer.new()
		h_row.name = "NoviceStepGuideBanner"
		h_row.add_theme_constant_override("separation", 6)
		hint_card.add_child(h_row)
		var h_lbl := Label.new()
		h_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var is_early_month_g := MonthDirector.is_month_mode(_state) and MonthDirector.current_turn(_state) <= 2
		var is_journey_g := bool(params.get("journey_mode", false))
		var st_g := _stats()
		var fl_g := _flags()
		var guide_msg := "点击地面 / WASD 漫步 · E 交谈 · 底部习剑"
		if is_journey_g and not is_early_month_g:
			var route := "十章主线" if bool(fl_g.get("campaign_ten_chapter", false)) or bool(fl_g.get("ch0_completed", false)) else "七章速通"
			guide_msg = "%s · 点左侧金框推进 · 点地漫步 · 底部习武" % route
		elif is_early_month_g:
			if int(st_g.get("sword", 0)) < 2 and int(st_g.get("cultivation", 0)) < 2:
				guide_msg = "第1步 · 点底部【习武】练一式剑法，或点左侧【推进下月】"
			elif not bool(fl_g.get("tourney_round_1_won", false)):
				guide_msg = "第2步 · 剑意初成！去【习武】开启首场试锋小比"
			else:
				guide_msg = "第3步 · 点右上【支线录】直达双城总志，或推进至六月下山"
		h_lbl.text = guide_msg
		h_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		h_lbl.add_theme_font_size_override("font_size", 14)
		h_lbl.add_theme_color_override("font_color", Color("#2a221b"))
		h_row.add_child(h_lbl)
		var dis_b := Button.new()
		dis_b.name = "NoviceGuideDismissBtn"
		dis_b.text = "收起"
		dis_b.custom_minimum_size = Vector2(44, 24)
		dis_b.add_theme_font_size_override("font_size", 13)
		dis_b.add_theme_stylebox_override("normal", _pill_style(Color("#ebe0cb"), GOLD))
		dis_b.add_theme_color_override("font_color", INK)
		dis_b.pressed.connect(func() -> void:
			_novice_guide_dismissed = true
			if is_instance_valid(_day1_micro_hint):
				_day1_micro_hint.visible = false
		)
		h_row.add_child(dis_b)
		add_child(hint_card)
		_day1_micro_hint = hint_card

	if phase == "ready" and confirmation.is_empty() and not pend_ser.is_empty():
		var sb_ban := Button.new()
		sb_ban.name = "SerendipityCalloutBanner"
		sb_ban.text = "★ 偶感灵机 · 《%s》：%s（点击前往探查）" % [str(pend_ser.get("speaker", "")), str(pend_ser.get("place", ""))]
		sb_ban.anchor_left = 0.5
		sb_ban.anchor_right = 0.5
		sb_ban.anchor_top = 0.0
		sb_ban.offset_left = -255
		sb_ban.offset_right = 255
		sb_ban.offset_top = 18
		sb_ban.offset_bottom = 58
		sb_ban.add_theme_font_size_override("font_size", 15)
		sb_ban.add_theme_stylebox_override("normal", _pill_style(Color("#5c2614"), Color("#ffd87a")))
		sb_ban.add_theme_stylebox_override("hover", _pill_style(Color("#78321b"), Color("#fff0a8")))
		sb_ban.add_theme_color_override("font_color", Color("#fff8e4"))
		sb_ban.pressed.connect(func() -> void: _invoke_cb("open_serendipity_callout"))
		add_child(sb_ban)

	if phase == "ready":
		_build_action_popovers(params)
		if not open_popover_id.is_empty():
			_open_popover(open_popover_id, false)
	elif phase == "event":
		_build_event_theater()
	elif phase == "result" or phase == "performing":
		_build_training_easel(phase)

	if not resized.is_connected(_apply_responsive_layout):
		resized.connect(_apply_responsive_layout)
	_apply_responsive_layout()
	call_deferred("_apply_responsive_layout")


func _apply_responsive_layout() -> void:
	var vp := size if (size.x > 0.0 and size.y > 0.0) else (get_viewport_rect().size if is_inside_tree() else Vector2.ZERO)
	if vp.x <= 0.0:
		return
	var compact := vp.x < 1200.0
	var narrow := vp.x < 680.0
	_is_compact_layout = compact
	var scale_f := 1.0
	if vp.x < 960.0:
		scale_f = clampf(vp.x / 1120.0, 0.38, 0.86)
	elif compact:
		scale_f = clampf(vp.x / 1240.0, 0.78, 0.90)

	if is_instance_valid(_top_left_hud):
		_top_left_hud.pivot_offset = Vector2.ZERO
		_top_left_hud.scale = Vector2(scale_f, scale_f)
		_top_left_hud.offset_left = 6.0 if narrow else (10.0 if compact else 20.0)
		_top_left_hud.offset_top = 8.0 if narrow else (10.0 if compact else 18.0)

	if is_instance_valid(_top_right_hud):
		_top_right_hud.pivot_offset = Vector2(662.0, 0.0)
		_top_right_hud.scale = Vector2(scale_f, scale_f)
		_top_right_hud.offset_right = -6.0 if narrow else (-10.0 if compact else -18.0)
		_top_right_hud.offset_top = 8.0 if narrow else (10.0 if compact else 18.0)

	if is_instance_valid(_day1_micro_hint):
		var hw := minf(225.0, (vp.x - 16.0) * 0.5)
		_day1_micro_hint.offset_left = -hw
		_day1_micro_hint.offset_right = hw
		var top_y := 88.0 if vp.x < 960.0 else (72.0 if vp.x < 1560.0 else 18.0)
		_day1_micro_hint.offset_top = top_y
		_day1_micro_hint.offset_bottom = top_y + 34.0

	if is_instance_valid(_bottom_scroll_inner):
		var ml := 6 if narrow else (48 if compact else 64)
		_bottom_scroll_inner.add_theme_constant_override("margin_left", ml)
		_bottom_scroll_inner.add_theme_constant_override("margin_right", ml)

	if is_instance_valid(_bottom_cmd_row):
		if _bottom_cmd_row is HBoxContainer:
			(_bottom_cmd_row as HBoxContainer).add_theme_constant_override("separation", 2 if narrow else (4 if compact else 12))
		for ch: Node in _bottom_cmd_row.get_children():
			if ch is _CommandIconTile:
				var tile := ch as _CommandIconTile
				tile.left_gap = (2.0 if narrow else (8.0 if compact else 18.0)) if tile.tile_id == "stroll" else 0.0
				var tw := 43.0 if narrow else (78.0 if compact else 96.0)
				tile.custom_minimum_size = Vector2(tw + tile.left_gap, 86.0 if narrow else 94.0)

	if is_instance_valid(_bottom_sub_row):
		_bottom_sub_row.add_theme_constant_override("separation", 2 if narrow else (4 if compact else 12))
		for sch: Node in _bottom_sub_row.get_children():
			if sch is Button:
				var sb := sch as Button
				sb.custom_minimum_size.x = (60.0 if narrow else (80.0 if compact else 96.0)) if sb.name == "SubScrollBackBtn" else (56.0 if narrow else (76.0 if compact else 92.0))

	if is_instance_valid(_popover_panel) and _popover_panel.visible and not open_popover_id.is_empty():
		_resize_popover_for(open_popover_id, _popover_panel.get_meta("vis_cnt", 4))


func _stats() -> Dictionary:
	return _state.get("stats", {}) as Dictionary


func _flags() -> Dictionary:
	return _state.get("flags", {}) as Dictionary


func _slot_label() -> String:
	var slot_idx := clampi(int(_state.get("slot", 0)), 0, SLOT_NAMES.size() - 1)
	return SLOT_NAMES[slot_idx]


func _hero_title_text() -> String:
	var st := _stats()
	var fl := _flags()
	var sw := int(st.get("sword", 0))
	var cult := int(st.get("cultivation", 0))
	if bool(fl.get("wentian_boss_won", false)):
		return "问天剑传"
	if bool(fl.get("spar_duo_masters_won", false)):
		return "双璧破锋"
	if bool(fl.get("tourney_round_3_won", false)):
		return "蜀山剑首"
	if bool(fl.get("tourney_round_2_won", false)):
		return "松崖剑宗"
	if bool(fl.get("tourney_round_1_won", false)):
		return "听雨剑锐"
	if sw >= 10 or cult >= 10:
		return "松风剑侠"
	if bool(fl.get("morning_lesson_done", false)) or sw >= 4:
		return "青松剑徒"
	return "初入蜀山"


func _build_top_left_hud(params: Dictionary) -> void:
	var box := Control.new()
	box.name = "XiakeTopLeftHud"
	_top_left_hud = box
	box.anchor_left = 0.0
	box.anchor_top = 0.0
	box.offset_left = 20
	box.offset_top = 18
	box.offset_right = 446
	box.offset_bottom = 390
	box.mouse_filter = Control.MOUSE_FILTER_PASS
	box.oversampling_with_scale = CanvasItem.OVERSAMPLING_WITH_SCALE_ENABLED
	box.z_index = 26
	add_child(box)

	var st := _stats()
	var energy := int(st.get("energy", 0))
	var mood := int(st.get("mood", 60))

	# Song-parchment & celadon-rimmed Title & Name Plaque extending right of medallion
	var plaque := PanelContainer.new()
	plaque.name = "TitleNamePlaque"
	plaque.position = Vector2(56, 8)
	plaque.custom_minimum_size = Vector2(396, 72)
	plaque.add_theme_stylebox_override("panel", _vtex_style(TEX_VERANDA_HERO_CARD, 28, 28, 22, 22, 54, 34, 10, 10))
	box.add_child(plaque)

	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 3)
	plaque.add_child(pv)

	var top_r := HBoxContainer.new()
	top_r.add_theme_constant_override("separation", 6)
	pv.add_child(top_r)
	var t_lbl := _lbl(_hero_title_text(), 15, Color("#2b2118"))
	top_r.add_child(t_lbl)
	var style_lbl := _lbl("· " + str(_profile.get("style_name", "松风正剑")), 15, Color("#1e4a3b"), false, "StyleQuickLabel")
	style_lbl.tooltip_text = "%s\n已习武学 %d/%d 式（%s）｜%s" % [
		str(_profile.get("style_desc", "")),
		int(_profile.get("unlocked_skill_count", 1)),
		int(_profile.get("total_skill_count", 10)),
		str(_profile.get("martial_realm", "初涉剑途")),
		str(_profile.get("next_skill_hint", "")),
	]
	top_r.add_child(style_lbl)
	var g_lbl := _lbl("功体：" + str(_profile.get("gongti_name", "无名吐纳")), 15, Color("#24362e"), false, "GongtiQuickLabel")
	g_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	top_r.add_child(g_lbl)

	var sep := ColorRect.new()
	sep.color = Color(0.54, 0.45, 0.34, 0.36)
	sep.custom_minimum_size.y = 1
	pv.add_child(sep)

	var bot_r := HBoxContainer.new()
	bot_r.add_theme_constant_override("separation", 10)
	pv.add_child(bot_r)
	bot_r.add_child(_lbl("江砚秋", 18, Color("#1c150f")))
	var sil_lbl := _lbl("钱文  %d 文" % int(st.get("silver", 0)), 15, Color("#472f0e"), false, "SilverLabel")
	sil_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sil_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	bot_r.add_child(sil_lbl)

	# Celadon cloud-tag sub-bar below plaque: affinities + quick Build button
	var sub_bar := PanelContainer.new()
	sub_bar.position = Vector2(96, 82)
	sub_bar.add_theme_stylebox_override("panel", _vtex_style(TEX_VERANDA_ATTR_TAG, 26, 26, 8, 8, 28, 28, 5, 5))
	box.add_child(sub_bar)

	var sub_h := HBoxContainer.new()
	sub_h.add_theme_constant_override("separation", 8)
	sub_bar.add_child(sub_h)

	var aff_row := HBoxContainer.new()
	aff_row.name = "AffinityRow"
	aff_row.add_theme_constant_override("separation", 6)
	for ap: Array in [["听岚", "affinity_tinglan"], ["小棠", "affinity_xiaotang"], ["云舟", "affinity_yunzhou"]]:
		var av := int(st.get(str(ap[1]), 0))
		var mark := "★" if av >= 60 else "·"
		var al := _lbl("%s%s%d" % [str(ap[0]), mark, av], 14, CINNABAR if av >= 60 else Color("#182921"), false, "Affinity_" + str(ap[1]))
		aff_row.add_child(al)
	sub_h.add_child(aff_row)

	var avail_pts := int(_profile.get("insight_available", 0))
	var qb := Button.new()
	qb.name = "LeftQuickBuildButton"
	qb.text = ("经脉+%d" % avail_pts) if avail_pts > 0 else "行囊[K]"
	qb.focus_mode = Control.FOCUS_ALL
	qb.add_theme_font_size_override("font_size", 14)
	var qb_tex: String = TEX_VERANDA_BTN_ADVANCE if avail_pts > 0 else TEX_VERANDA_BTN_OVERVIEW
	qb.add_theme_stylebox_override("normal", _vtex_style(qb_tex, 14, 14, 8, 8, 9, 9, 2, 2))
	qb.add_theme_stylebox_override("hover", _vtex_style(qb_tex, 14, 14, 8, 8, 9, 9, 2, 2, Color(1.06, 1.04, 0.96, 1.0)))
	qb.add_theme_color_override("font_color", Color("#1b3128") if avail_pts > 0 else Color("#2f261c"))
	qb.add_theme_color_override("font_hover_color", Color("#11211b"))
	qb.pressed.connect(func() -> void: _invoke_cb("open_build"))
	sub_h.add_child(qb)

	# Circular Mood Portrait Medallion + integrated Gourd (click to flip bottom scroll)
	var last_aid := str((_state.get("last_result", {}) as Dictionary).get("action_id", ""))
	var hero_mood := XiakeCharacterActor.infer_hero_cultivation_mood(st, _flags(), last_aid)
	var hero_expr := str(hero_mood.get("expr", "neutral"))
	var hero_emote := str(hero_mood.get("emote", "none"))
	var mood_lbl := str(hero_mood.get("label", "心境平和"))
	var portrait := _MoodPortraitMedallion.new()
	portrait.name = "MoodPortraitMedallion"
	portrait.position = Vector2(-2, -2)
	portrait.size = Vector2(106, 106)
	portrait.mood = mood
	portrait.hero_expr = hero_expr
	portrait.hero_emote = hero_emote
	var bust_av_tex := XiakeCharacterActor.get_bust_expression_texture("jiang", hero_expr)
	portrait.avatar_tex = bust_av_tex if bust_av_tex != null else XiakeCharacterActor.get_expression_texture("jiang", hero_expr, TEX_JIANG_STAND)
	portrait.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	portrait.tooltip_text = "心情 %d · %s（点击切换底部属性卷轴 / 详细面板）" % [mood, mood_lbl]
	portrait.clicked.connect(func() -> void:
		force_stats_scroll = not force_stats_scroll
		_invoke_cb("sync_ui_state", [open_popover_id, force_stats_scroll, slice_collapsed])
		_refresh_bottom_mode()
	)
	box.add_child(portrait)

	# Crisp stamina numeral aligned directly onto the painted golden gourd bulb
	var gourd := _StaminaGourd.new()
	gourd.name = "StaminaGourd"
	gourd.position = Vector2(54, 52)
	gourd.size = Vector2(48, 48)
	gourd.energy = energy
	gourd.mood = mood
	gourd.tooltip_text = "当前精力 %d / 100 · 心情 %d" % [energy, mood]
	box.add_child(gourd)

	# Full 7-Chapter Journey Tracker Plaque (mutually exclusive with 4-act slice card)
	var is_journey := bool(params.get("journey_mode", false))
	var is_slice := bool(params.get("slice_mode", false)) and not is_journey
	if is_journey and not MonthDirector.is_month_mode(_state) and str(_state.get("phase", "")) == "ready":
		var j_info := JourneyDirector.compute_status(_state)
		var total_ch := int(j_info.get("total_chapters", 7))
		var ch_i := int(j_info.get("chapter", 1))
		var j_wrap := PanelContainer.new()
		j_wrap.name = "JourneyTrackerPanel"
		j_wrap.position = Vector2(4, 136)
		j_wrap.custom_minimum_size = Vector2(396 if total_ch >= 9 else 368, 56)
		j_wrap.add_theme_stylebox_override("panel", _vtex_style(TEX_VERANDA_CALENDAR_PANEL, 46, 46, 38, 38, 34, 34, 24, 24))
		box.add_child(j_wrap)
		_slice_panel = j_wrap

		var jv := VBoxContainer.new()
		jv.add_theme_constant_override("separation", 6)
		j_wrap.add_child(jv)
		var j_hdr := HBoxContainer.new()
		j_hdr.add_theme_constant_override("separation", 6)
		jv.add_child(j_hdr)
		var j_hdr_txt := str(j_info.get("tracker_header", "◆ 完整江湖 · 第 %d/%d 章" % [ch_i, total_ch]))
		var jhl := _lbl(j_hdr_txt, 16, Color("#261f18"))
		jhl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		j_hdr.add_child(jhl)
		var jcol_btn := Button.new()
		jcol_btn.name = "JourneyCollapseButton"
		jcol_btn.text = "展开" if slice_collapsed else "收起"
		jcol_btn.add_theme_font_size_override("font_size", 13)
		jcol_btn.add_theme_stylebox_override("normal", _vtex_style(TEX_VERANDA_BTN_OVERVIEW, 14, 14, 8, 8, 10, 10, 3, 3, Color(1.06, 1.04, 0.98, 1.0)))
		jcol_btn.add_theme_color_override("font_color", Color("#1c150e"))
		jcol_btn.pressed.connect(func() -> void:
			slice_collapsed = not slice_collapsed
			_invoke_cb("sync_ui_state", [open_popover_id, force_stats_scroll, slice_collapsed])
			_invoke_cb("rerender")
		)
		j_hdr.add_child(jcol_btn)
		if not slice_collapsed:
			var stepper := VisualWidgets.JourneyMiniStepper.new(j_info.get("chapters", []) as Array)
			jv.add_child(stepper)
			jv.add_child(_lbl(str(j_info.get("chapter_title", "")) + " · " + str(j_info.get("hint", "")), 15, Color("#28211a"), true))
			var jnext_lbl := str(j_info.get("next_action_label", ""))
			var jnext_id := str(j_info.get("next_action_id", ""))
			if not jnext_lbl.is_empty():
				var jb := Button.new()
				jb.name = "JourneyQuickAdvanceButton"
				jb.text = jnext_lbl
				jb.disabled = bool(params.get("input_locked", false))
				jb.custom_minimum_size.y = 38
				jb.add_theme_font_size_override("font_size", 16)
				jb.add_theme_stylebox_override("normal", _vtex_style(TEX_VERANDA_BTN_ADVANCE, 18, 18, 10, 10, 12, 12, 5, 5))
				jb.add_theme_stylebox_override("hover", _vtex_style(TEX_VERANDA_BTN_ADVANCE, 18, 18, 10, 10, 12, 12, 5, 5, Color(1.06, 1.05, 0.98, 1.0)))
				jb.add_theme_color_override("font_color", Color("#193026"))
				jb.pressed.connect(func() -> void: _invoke_cb("journey_advance", [jnext_id]))
				jv.add_child(jb)
			var extra: Array = j_info.get("trial_actions", [])
			if not extra.is_empty():
				var choices := HBoxContainer.new()
				choices.name = "JourneyTrialChoices"
				choices.add_theme_constant_override("separation", 6)
				jv.add_child(choices)
				for item: Array in extra:
					var action_id := str(item[0])
					var option := Button.new()
					option.name = "Trial_" + action_id
					option.text = str(item[1])
					option.disabled = bool(params.get("input_locked", false))
					option.custom_minimum_size.y = 40
					option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					option.add_theme_font_size_override("font_size", 15)
					option.add_theme_color_override("font_color", Color("#193026"))
					option.add_theme_stylebox_override("normal", _pill_style(Color("#f5ecd5"), GOLD))
					option.add_theme_stylebox_override("hover", _pill_style(JADE, GOLD))
					option.add_theme_color_override("font_hover_color", Color("#fff9eb"))
					option.pressed.connect(func() -> void: _invoke_cb("journey_advance", [action_id]))
					choices.add_child(option)
			var sh_nodes: Array = j_info.get("shushan_scenic_nodes", []) as Array
			if not sh_nodes.is_empty():
				var sc_row := HFlowContainer.new()
				sc_row.name = "JourneyScenicRow"
				sc_row.add_theme_constant_override("h_separation", 4)
				sc_row.add_theme_constant_override("v_separation", 4)
				for sn_v: Variant in sh_nodes:
					if not (sn_v is Dictionary):
						continue
					var sn := sn_v as Dictionary
					var sn_done := bool(sn.get("done", false))
					var sn_id := str(sn.get("stage_id", ""))
					var sn_act := str(sn.get("action_id", "_journey_scenic_story:" + sn_id))
					var sb := Button.new()
					sb.name = "JourneyScenicBtn_" + sn_id
					sb.text = ("%s%s" % ["●" if sn_done else "◇", str(sn.get("short", ""))])
					sb.tooltip_text = "蜀山秘境 · %s（含交互剧情与名宿对战）" % str(sn.get("title", ""))
					sb.disabled = bool(params.get("input_locked", false))
					sb.custom_minimum_size = Vector2(62, 26)
					sb.add_theme_font_size_override("font_size", 13)
					sb.add_theme_stylebox_override("normal", _vtex_style(TEX_VERANDA_BTN_OVERVIEW, 10, 10, 6, 6, 6, 6, 2, 2, Color(0.84, 0.98, 0.88, 1.0) if sn_done else Color.WHITE))
					sb.add_theme_color_override("font_color", Color("#1e4e3a") if sn_done else Color("#3c2e1f"))
					sb.pressed.connect(func() -> void: _invoke_cb("journey_advance", [sn_act]))
					sc_row.add_child(sb)
				jv.add_child(sc_row)

	# Optional collapsible 4-Act Slice Tracker Card neatly below gourd
	if is_slice and str(_state.get("phase", "")) == "ready":
		var slice_wrap := PanelContainer.new()
		slice_wrap.name = "SliceTrackerPanel"
		slice_wrap.position = Vector2(4, 136)
		slice_wrap.custom_minimum_size = Vector2(368, 56)
		slice_wrap.add_theme_stylebox_override("panel", _vtex_style(TEX_VERANDA_CALENDAR_PANEL, 46, 46, 38, 38, 34, 34, 24, 24))
		box.add_child(slice_wrap)
		_slice_panel = slice_wrap

		var sl_info := SliceDirector.compute_slice_status(_state)
		var sl_v := VBoxContainer.new()
		sl_v.add_theme_constant_override("separation", 4)
		slice_wrap.add_child(sl_v)
		var sl_hdr := HBoxContainer.new()
		sl_hdr.add_theme_constant_override("separation", 6)
		sl_v.add_child(sl_hdr)
		var act_i := mini(4, int(sl_info.get("act", 1)))
		var hl := _lbl("◆ 四幕切片 · 第 %d/4 幕" % act_i, 15, Color("#1f1812"))
		hl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sl_hdr.add_child(hl)
		var col_btn := Button.new()
		col_btn.name = "SliceCollapseButton"
		col_btn.text = "展开" if slice_collapsed else "收起"
		col_btn.add_theme_font_size_override("font_size", 13)
		col_btn.add_theme_stylebox_override("normal", _vtex_style(TEX_VERANDA_BTN_OVERVIEW, 14, 14, 8, 8, 10, 10, 3, 3, Color(1.06, 1.04, 0.98, 1.0)))
		col_btn.add_theme_color_override("font_color", Color("#1c150e"))
		col_btn.pressed.connect(func() -> void:
			slice_collapsed = not slice_collapsed
			_invoke_cb("sync_ui_state", [open_popover_id, force_stats_scroll, slice_collapsed])
			_invoke_cb("rerender")
		)
		sl_hdr.add_child(col_btn)
		if not slice_collapsed:
			sl_v.add_child(_lbl(str(sl_info.get("hint", "")), 15, Color("#28211a"), true))
			var next_lbl := str(sl_info.get("next_action_label", ""))
			var next_id := str(sl_info.get("next_action_id", ""))
			if not next_lbl.is_empty():
				var sb := Button.new()
				sb.name = "SliceQuickAdvanceButton"
				sb.text = next_lbl
				sb.disabled = bool(params.get("input_locked", false))
				sb.add_theme_font_size_override("font_size", 15)
				sb.add_theme_stylebox_override("normal", _vtex_style(TEX_VERANDA_BTN_ADVANCE, 18, 18, 10, 10, 12, 12, 4, 4))
				sb.add_theme_stylebox_override("hover", _vtex_style(TEX_VERANDA_BTN_ADVANCE, 18, 18, 10, 10, 12, 12, 4, 4, Color(1.06, 1.05, 0.98, 1.0)))
				sb.add_theme_color_override("font_color", Color("#193026"))
				sb.pressed.connect(func() -> void: _invoke_cb("slice_advance", [next_id]))
				sl_v.add_child(sb)

	# Monthly Calendar Tracker Card (Song parchment & carved lattice corners)
	if MonthDirector.is_month_mode(_state) and str(_state.get("phase", "")) == "ready":
		var m_wrap := PanelContainer.new()
		m_wrap.name = "MonthCalendarTrackerPanel"
		m_wrap.position = Vector2(4, 136)
		m_wrap.custom_minimum_size = Vector2(382, 56)
		m_wrap.add_theme_stylebox_override("panel", _vtex_style(TEX_VERANDA_CALENDAR_PANEL, 46, 46, 40, 40, 38, 38, 28, 28))
		box.add_child(m_wrap)

		var mv := VBoxContainer.new()
		mv.add_theme_constant_override("separation", 5)
		m_wrap.add_child(mv)

		var m_turn := MonthDirector.current_turn(_state)
		var is_yr_m := MonthDirector.is_year_mode(_state)
		var max_t_m := MonthDirector.max_turns(_state)
		var m_meta := MonthDirector.turn_meta_for_state(_state, m_turn)
		var locked_m := bool(params.get("input_locked", false))

		var m_hdr := HBoxContainer.new()
		m_hdr.add_theme_constant_override("separation", 6)
		mv.add_child(m_hdr)
		var mh_lbl := _lbl("◆ %s（%d/%d）" % [str(m_meta["full_label"]), mini(max_t_m, m_turn), max_t_m], 15, Color("#251e17"))
		mh_lbl.name = "MonthTurnTitleLabel"
		mh_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		m_hdr.add_child(mh_lbl)
		var mcol_btn := Button.new()
		mcol_btn.name = "MonthTrackerCollapseBtn"
		mcol_btn.text = "展开" if slice_collapsed else "收起"
		mcol_btn.add_theme_font_size_override("font_size", 13)
		mcol_btn.add_theme_stylebox_override("normal", _vtex_style(TEX_VERANDA_BTN_OVERVIEW, 14, 14, 8, 8, 10, 10, 3, 3, Color(1.06, 1.04, 0.98, 1.0)))
		mcol_btn.add_theme_stylebox_override("hover", _vtex_style(TEX_VERANDA_BTN_OVERVIEW, 14, 14, 8, 8, 10, 10, 3, 3, Color(1.10, 1.07, 1.00, 1.0)))
		mcol_btn.add_theme_color_override("font_color", Color("#1c150e"))
		mcol_btn.pressed.connect(func() -> void:
			slice_collapsed = not slice_collapsed
			_invoke_cb("sync_ui_state", [open_popover_id, force_stats_scroll, slice_collapsed])
			_invoke_cb("rerender")
		)
		m_hdr.add_child(mcol_btn)

		if not slice_collapsed:
			# 4-Season (春/夏/秋/冬) OR 3-Segment 上/中/下旬 progress pills
			var seg_row := HBoxContainer.new()
			seg_row.name = "MonthXunSegRow"
			seg_row.add_theme_constant_override("separation", 4)
			mv.add_child(seg_row)
			var xun_names: Array = ["春", "夏", "秋", "冬"] if is_yr_m else ["上旬", "中旬", "下旬"]
			for xi in range(xun_names.size()):
				var seg_dots := ""
				for si in range(3):
					var tn := xi * 3 + si + 1
					seg_dots += "●" if tn < m_turn else ("◆" if tn == m_turn else "◇")
				var cur_x := int(m_meta["xun_idx"]) == xi
				var sp := PanelContainer.new()
				sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				sp.custom_minimum_size.y = 26
				var stab_tex: String = TEX_VERANDA_SEASON_ACTIVE if cur_x else TEX_VERANDA_SEASON_NORMAL
				sp.add_theme_stylebox_override("panel", _vtex_style(stab_tex, 10, 10, 3, 7, 6, 6, 3, 5))
				var sl := _lbl("%s%s" % [xun_names[xi], seg_dots], 13, Color("#fffef4") if cur_x else Color("#221b14"))
				sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				sp.add_child(sl)
				seg_row.add_child(sp)

			var m_mood := MonthDirector.mood_multiplier_info(mood)
			mv.add_child(_lbl("心境：%s（%s）｜预告：%s" % [str(m_mood["tag"]), str(m_mood["pct"]), MonthDirector.next_milestone_hint(_state)], 14, Color("#28211a"), true))

			var btn_row := HBoxContainer.new()
			btn_row.add_theme_constant_override("separation", 6)
			mv.add_child(btn_row)
			var low_e := energy <= 30
			var adv_b := Button.new()
			adv_b.name = "AdvanceMonthTurnBtn"
			adv_b.disabled = locked_m
			adv_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			adv_b.custom_minimum_size.y = 32
			var adv_label := ("推进下月 ▶" if m_turn < max_t_m else "岁终大考 · 结业 ▶") if is_yr_m else ("进入下一旬回 ▶" if m_turn < max_t_m else "月终大考 · 结业 ▶")
			adv_b.text = adv_label + ("（精力不足）" if low_e else "")
			adv_b.add_theme_font_size_override("font_size", 13)
			var adv_mod := Color(1.06, 0.92, 0.78, 1.0) if low_e else Color.WHITE
			adv_b.add_theme_stylebox_override("normal", _vtex_style(TEX_VERANDA_BTN_ADVANCE, 18, 18, 10, 10, 10, 10, 4, 4, adv_mod))
			adv_b.add_theme_stylebox_override("hover", _vtex_style(TEX_VERANDA_BTN_ADVANCE, 18, 18, 10, 10, 10, 10, 4, 4, adv_mod.lightened(0.08)))
			adv_b.add_theme_stylebox_override("disabled", _vtex_style(TEX_VERANDA_BTN_ADVANCE, 18, 18, 10, 10, 10, 10, 4, 4, Color(0.84, 0.84, 0.84, 0.72)))
			adv_b.add_theme_color_override("font_color", Color("#732619") if low_e else Color("#182c23"))
			adv_b.add_theme_color_override("font_hover_color", Color("#11201a"))
			adv_b.pressed.connect(func() -> void:
				WuxiaUiSfx.play(self, "seal_stamp", -6.0)
				_invoke_cb("month_advance")
			)
			btn_row.add_child(adv_b)

			var alm_b := Button.new()
			alm_b.name = "OpenMonthAlmanacBtn"
			alm_b.disabled = locked_m
			alm_b.custom_minimum_size = Vector2(82, 32)
			alm_b.text = "年历总览" if is_yr_m else "旬历总览"
			alm_b.add_theme_font_size_override("font_size", 13)
			alm_b.add_theme_stylebox_override("normal", _vtex_style(TEX_VERANDA_BTN_OVERVIEW, 14, 14, 8, 8, 8, 8, 4, 4))
			alm_b.add_theme_stylebox_override("hover", _vtex_style(TEX_VERANDA_BTN_OVERVIEW, 14, 14, 8, 8, 8, 8, 4, 4, Color(1.04, 1.02, 0.96, 1.0)))
			alm_b.add_theme_color_override("font_color", Color("#2a2219"))
			alm_b.pressed.connect(func() -> void: _invoke_cb("open_month_almanac"))
			btn_row.add_child(alm_b)

			if is_yr_m:
				var season_bonds := MonthDirector.pending_year_bonds_for_season(_state)
				if not season_bonds.is_empty():
					var fb: Dictionary = season_bonds[0]
					var sb_b := Button.new()
					sb_b.name = "SeasonBondActionBtn"
					sb_b.disabled = locked_m
					sb_b.custom_minimum_size.y = 28
					sb_b.text = "◆ 今季心事：%s·%s (%d)" % [str(fb.get("speaker", "同门")), str(fb.get("title", "")), season_bonds.size()]
					sb_b.add_theme_font_size_override("font_size", 13)
					sb_b.add_theme_stylebox_override("normal", _vtex_style(TEX_VERANDA_BTN_OVERVIEW, 14, 14, 8, 8, 10, 10, 3, 3, Color(1.02, 0.96, 0.88, 1.0)))
					sb_b.add_theme_stylebox_override("hover", _vtex_style(TEX_VERANDA_BTN_OVERVIEW, 14, 14, 8, 8, 10, 10, 3, 3, Color(1.06, 1.0, 0.92, 1.0)))
					sb_b.add_theme_color_override("font_color", Color("#6d261a"))
					var target_bid := str(fb.get("id", ""))
					sb_b.pressed.connect(func() -> void:
						WuxiaUiSfx.play(self, "seal_stamp", -6.0)
						_invoke_cb("open_year_bond", [target_bid])
					)
					mv.add_child(sb_b)


func _build_top_right_hud(params: Dictionary) -> void:
	var box := Control.new()
	box.name = "XiakeTopRightHud"
	_top_right_hud = box
	box.anchor_left = 1.0
	box.anchor_right = 1.0
	box.anchor_top = 0.0
	box.offset_left = -680
	box.offset_right = -18
	box.offset_top = 18
	box.offset_bottom = 264
	box.mouse_filter = Control.MOUSE_FILTER_PASS
	box.oversampling_with_scale = CanvasItem.OVERSAMPLING_WITH_SCALE_ENABLED
	box.z_index = 26
	add_child(box)

	var rack := PanelContainer.new()
	rack.anchor_left = 1.0
	rack.anchor_right = 1.0
	rack.offset_left = -650
	rack.offset_right = 0
	rack.offset_top = 0
	rack.offset_bottom = 42
	rack.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	box.add_child(rack)

	_header_top_row = HBoxContainer.new()
	_header_top_row.name = "HeaderTopRow"
	_header_top_row.alignment = BoxContainer.ALIGNMENT_END
	_header_top_row.add_theme_constant_override("separation", 6)
	rack.add_child(_header_top_row)

	var locked := bool(params.get("input_locked", false))
	var state_hud := {"stats": _stats(), "flags": _flags(), "slot": int(_state.get("slot", _state.get("slot_index", 0)))}
	var done_q := 0
	for qp: Dictionary in StrollEncountersScript.get_side_quest_progress(state_hud, false):
		if bool(qp.get("completed", false)):
			done_q += 1
	var done_d := 0
	for dp: Dictionary in StrollEncountersScript.get_dispatch_progress(state_hud, false):
		if bool(dp.get("completed", false)):
			done_d += 1
	var step1_dim := MonthDirector.is_month_mode(_state) and MonthDirector.current_turn(_state) <= 1 and int(_stats().get("sword", 0)) < 2 and int(_stats().get("cultivation", 0)) < 2
	for q_item: Array in [
		["五景闲逛", "HudQuickStrollButton", "stroll"],
		["支线录 %d/8" % done_q, "HudQuickQuestsButton", "journal"],
	]:
		var qb := Button.new()
		qb.name = str(q_item[1])
		qb.text = str(q_item[0])
		qb.disabled = locked
		qb.focus_mode = Control.FOCUS_ALL
		qb.add_theme_font_size_override("font_size", 15)
		_apply_bamboo_btn(qb, false)
		if step1_dim and str(q_item[1]) == "HudQuickStrollButton":
			qb.modulate.a = 0.72
		var target_tab := str(q_item[2])
		qb.pressed.connect(func() -> void: _open_popover(target_tab))
		_header_top_row.add_child(qb)
	var avail_pts := int(_profile.get("insight_available", 0))
	var b_lbl := "剑心●[K]" if avail_pts > 0 else "剑心[K]"
	for item: Array in [
		[b_lbl, "Chapter1BuildButton", "open_build"],
		["风物志[J]", "OpenCodexHeaderButton", "open_codex"],
		["存档[F5]", "OpenSaveBookHeaderButton", "open_save"],
		["◆ 菜单", "SystemMenuButton", "toggle_menu"],
	]:
		var btn := Button.new()
		btn.name = str(item[1])
		btn.text = str(item[0])
		btn.disabled = locked and str(item[1]) != "SystemMenuButton"
		btn.focus_mode = Control.FOCUS_ALL
		btn.add_theme_font_size_override("font_size", 15)
		_apply_bamboo_btn(btn, str(item[1]) == "Chapter1BuildButton" and avail_pts > 0)
		if step1_dim and str(item[1]) == "OpenCodexHeaderButton":
			btn.modulate.a = 0.72
		var cb_k := str(item[2])
		btn.pressed.connect(func() -> void: _invoke_cb(cb_k))
		_header_top_row.add_child(btn)

	# Hanging Red Lantern Calendar directly below right edge
	var day_n := clampi(int(_state.get("day", 1)), 1, 3)
	var day_ch := DAY_CHARS[day_n - 1]
	var scene_info: Dictionary = _pack.get("scenes", {}).get(str(_state.get("scene", "")), {}) as Dictionary
	var sc_short := str(scene_info.get("label", "听雨廊")).replace("蜀山", "")
	if sc_short.length() > 4:
		sc_short = sc_short.substr(0, 4)

	var lantern := _CalendarLantern.new()
	lantern.name = "CalendarLantern"
	lantern.anchor_left = 1.0
	lantern.anchor_right = 1.0
	lantern.offset_left = -84
	lantern.offset_right = 0
	lantern.offset_top = 42
	lantern.offset_bottom = 252
	lantern.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var month_on := MonthDirector.is_month_mode(_state)
	var slow_on := bool(_flags().get("slow_roam_mode", false))
	if month_on:
		var m_turn := MonthDirector.current_turn(_state)
		var is_yr_l := MonthDirector.is_year_mode(_state)
		var max_t_l := MonthDirector.max_turns(_state)
		var m_meta := MonthDirector.turn_meta_for_state(_state, m_turn)
		lantern.day_text = str(m_meta["lantern_text"])
		lantern.slot_text = MonthDirector.YEAR_LABEL if is_yr_l else MonthDirector.MONTH_NAME
		lantern.scene_text = ("第%d月" if is_yr_l else "第%d回") % mini(max_t_l, m_turn)
		lantern.tooltip_text = "%s · 第%d/%d%s（点击打开历览）｜下件大事：%s" % [
			str(m_meta["full_label"]),
			mini(max_t_l, m_turn),
			max_t_l,
			("月" if is_yr_l else "旬回"),
			MonthDirector.next_milestone_hint(_state),
		]
	else:
		var ten_ch_on := bool(_flags().get("ch0_completed", false)) or bool(_flags().get("campaign_ten_chapter", false))
		if slow_on:
			lantern.day_text = "慢\n养\n中"
			lantern.tooltip_text = "自由慢养中 · 不催主线 · 点击候时"
		elif ten_ch_on:
			lantern.day_text = "开剑\n" + day_ch + "\n日"
			lantern.tooltip_text = "满月开剑 · 剑课第 %d 日 · %s · %s（点击候时）" % [day_n, _slot_label(), str(scene_info.get("label", ""))]
		else:
			lantern.day_text = "第\n" + day_ch + "\n日"
			lantern.tooltip_text = "第 %d 日 · %s · %s（点击候时）" % [day_n, _slot_label(), str(scene_info.get("label", ""))]
		lantern.slot_text = _slot_label()
		lantern.scene_text = sc_short
	lantern.clicked.connect(func() -> void:
		WuxiaUiSfx.play(self, "lantern_chime", -6.5)
		if month_on:
			_invoke_cb("open_month_almanac")
		else:
			_invoke_cb("cycle_tod")
	)
	box.add_child(lantern)

	var sub_rack := HBoxContainer.new()
	sub_rack.name = "HudDispatchStrip"
	sub_rack.anchor_left = 1.0
	sub_rack.anchor_right = 1.0
	sub_rack.offset_left = -612 if month_on else -492
	sub_rack.offset_right = -88
	sub_rack.offset_top = 48
	sub_rack.offset_bottom = 84
	sub_rack.alignment = BoxContainer.ALIGNMENT_END
	sub_rack.add_theme_constant_override("separation", 6)
	box.add_child(sub_rack)

	if month_on:
		var q_adv := Button.new()
		q_adv.name = "HudQuickAdvanceMonthBtn"
		var is_yr_h := MonthDirector.is_year_mode(_state)
		var max_t_h := MonthDirector.max_turns(_state)
		var cur_m_t := MonthDirector.current_turn(_state)
		q_adv.text = ("推进下月 ▶" if cur_m_t < max_t_h else "岁终结业 ▶") if is_yr_h else ("推进旬回 ▶" if cur_m_t < max_t_h else "月终结业 ▶")
		q_adv.disabled = locked
		q_adv.add_theme_font_size_override("font_size", 14)
		_apply_bamboo_btn(q_adv, cur_m_t >= max_t_h)
		q_adv.pressed.connect(func() -> void: _invoke_cb("month_advance"))
		sub_rack.add_child(q_adv)

	var disp_btn := Button.new()
	disp_btn.name = "HudQuickDispatchButton"
	disp_btn.text = "传书 %d/6" % done_d
	disp_btn.disabled = locked
	disp_btn.add_theme_font_size_override("font_size", 14)
	_apply_bamboo_btn(disp_btn, false)
	disp_btn.pressed.connect(func() -> void: _open_popover("dispatch"))
	sub_rack.add_child(disp_btn)

	var tod_m := StrollEncountersScript.tod_meta_for(StrollEncountersScript.active_tod_id(state_hud, false))
	var tod_hud_btn := Button.new()
	tod_hud_btn.name = "HudCycleTodButton"
	tod_hud_btn.text = "%s · 候时" % str(tod_m["short"])
	tod_hud_btn.disabled = locked
	tod_hud_btn.add_theme_font_size_override("font_size", 14)
	_apply_bamboo_btn(tod_hud_btn, false)
	tod_hud_btn.pressed.connect(func() -> void: _invoke_cb("cycle_tod"))
	sub_rack.add_child(tod_hud_btn)

	var scenic_btn := Button.new()
	scenic_btn.name = "StageScenicModeBtn"
	scenic_btn.text = "赏景"
	scenic_btn.tooltip_text = "隐去界面，静赏蜀山四季与案头微景"
	scenic_btn.disabled = locked
	scenic_btn.add_theme_font_size_override("font_size", 14)
	_apply_bamboo_btn(scenic_btn, false)
	scenic_btn.pressed.connect(func() -> void: _toggle_scenic_mode(true))
	sub_rack.add_child(scenic_btn)


func _build_bottom_scroll(phase: String, params: Dictionary) -> void:
	var scroll_bar := _PurpleTasselScroll.new()
	scroll_bar.name = "XiakeBottomScroll"
	_bottom_scroll_root = scroll_bar
	scroll_bar.anchor_left = 0.0
	scroll_bar.anchor_right = 1.0
	scroll_bar.anchor_top = 1.0
	scroll_bar.anchor_bottom = 1.0
	scroll_bar.offset_top = -BOTTOM_SCROLL_H
	scroll_bar.offset_bottom = 0.0
	scroll_bar.z_index = 24
	add_child(scroll_bar)

	var inner := MarginContainer.new()
	_bottom_scroll_inner = inner
	inner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inner.add_theme_constant_override("margin_left", 42)
	inner.add_theme_constant_override("margin_right", 42)
	inner.add_theme_constant_override("margin_top", 12)
	inner.add_theme_constant_override("margin_bottom", 10)
	scroll_bar.add_child(inner)

	# State A: Command Bar (warm open rice paper + borderless hand-painted icons)
	_bottom_cmd_row = HBoxContainer.new()
	_bottom_cmd_row.name = "ActionCategoryTabs"
	(_bottom_cmd_row as HBoxContainer).alignment = BoxContainer.ALIGNMENT_CENTER
	(_bottom_cmd_row as HBoxContainer).add_theme_constant_override("separation", 12)
	inner.add_child(_bottom_cmd_row)

	var cats := _categorized_actions()
	var locked := bool(params.get("input_locked", false))
	var has_waiting_enc := not (params.get("encounter_preview", []) as Array).is_empty()
	for tile: Dictionary in CMD_TILES:
		var tid := str(tile["id"])
		var btn := _CommandIconTile.new()
		btn.name = "ScrollCmd_" + tid
		btn.tile_id = tid
		btn.vlabel = str(tile["vlabel"])
		btn.label = str(tile["label"])
		btn.icon_tex = CMD_ICON_TEXTURES.get(tid, null) as Texture2D
		btn.is_active = (tid == open_popover_id)
		btn.left_gap = 18.0 if tid == "stroll" else 0.0
		btn.custom_minimum_size = Vector2(96.0 + btn.left_gap, 94.0)
		btn.disabled = locked
		if tid == "stroll":
			btn.has_alert = has_waiting_enc
		elif tid in ["dao", "travel", "rest"]:
			var arr: Array = cats.get(tid, [])
			var any_ok := false
			for a: Dictionary in arr:
				if bool(a.get("enabled", false)):
					any_ok = true
					break
			btn.dimmed = arr.is_empty() or not any_ok
		elif tid == "build":
			btn.has_alert = int(_profile.get("insight_available", 0)) > 0
		btn.pressed.connect(func() -> void: _on_command_tile_pressed(tid))
		_bottom_cmd_row.add_child(btn)

	# State B: Live Vertical Ink-Stroke Stats Scroll
	_bottom_stats_box = _build_stats_scroll_content()
	_bottom_stats_box.name = "XiakeBottomStatsScroll"
	inner.add_child(_bottom_stats_box)

	# State C: In-Place Tier-2 Chibi Sub-Command Scroll (Red diamond back + sub-icons)
	_bottom_sub_row = HBoxContainer.new()
	_bottom_sub_row.name = "XiakeSubScrollBar"
	_bottom_sub_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_bottom_sub_row.add_theme_constant_override("separation", 12)
	_bottom_sub_row.visible = false
	inner.add_child(_bottom_sub_row)

	# Compact bottom-center hover hint pill right above the scroll sill
	_sub_hover_pill = PanelContainer.new()
	_sub_hover_pill.name = "SubScrollHoverPill"
	_sub_hover_pill.visible = false
	_sub_hover_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sub_hover_pill.z_index = 27
	_sub_hover_pill.anchor_left = 0.5
	_sub_hover_pill.anchor_right = 0.5
	_sub_hover_pill.anchor_top = 1.0
	_sub_hover_pill.anchor_bottom = 1.0
	_sub_hover_pill.offset_left = -260
	_sub_hover_pill.offset_right = 260
	_sub_hover_pill.offset_top = -(BOTTOM_SCROLL_H + 40.0)
	_sub_hover_pill.offset_bottom = -(BOTTOM_SCROLL_H + 8.0)
	_sub_hover_pill.add_theme_stylebox_override("panel", _vtex_style(TEX_VERANDA_ATTR_TAG, 24, 24, 10, 10, 16, 16, 4, 4))
	add_child(_sub_hover_pill)
	_sub_hover_lbl = _lbl("", 14, Color("#22322b"))
	_sub_hover_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub_hover_pill.add_child(_sub_hover_lbl)

	_refresh_bottom_mode()


func _refresh_bottom_mode() -> void:
	var phase := str(_state.get("phase", "ready"))
	var show_stats := (phase != "ready") or force_stats_scroll
	var show_sub := (not show_stats) and (not active_sub_category.is_empty())
	if is_instance_valid(_bottom_cmd_row):
		_bottom_cmd_row.visible = not show_stats and not show_sub
	if is_instance_valid(_bottom_sub_row):
		_bottom_sub_row.visible = show_sub
	if is_instance_valid(_bottom_stats_box):
		_bottom_stats_box.visible = show_stats
	if (show_stats or not show_sub) and is_instance_valid(_sub_hover_pill):
		_sub_hover_pill.visible = false
	if show_stats and is_instance_valid(_popover_panel):
		_popover_panel.visible = false


func _build_stats_scroll_content() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)

	# Far left: vertical day + sect stamp
	var meta_box := HBoxContainer.new()
	meta_box.add_theme_constant_override("separation", 8)
	row.add_child(meta_box)

	var day_n := clampi(int(_state.get("day", 1)), 1, 3)
	var v_turn_txt := "第%s日\n%s" % [DAY_CHARS[day_n - 1], _slot_label()]
	if MonthDirector.is_month_mode(_state):
		var m_t := MonthDirector.current_turn(_state)
		var is_yr_v := MonthDirector.is_year_mode(_state)
		var max_t_v := MonthDirector.max_turns(_state)
		var m_m := MonthDirector.turn_meta_for_state(_state, m_t)
		v_turn_txt = "%s%s\n第%d/%d%s" % [str(m_m["xun_name"]), str(m_m["sub_name"]), mini(max_t_v, m_t), max_t_v, ("月" if is_yr_v else "回")]
	var v_turn := _lbl(v_turn_txt, 15, INK)
	v_turn.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	v_turn.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	meta_box.add_child(v_turn)

	var seal := _SectSealBadge.new()
	seal.custom_minimum_size = Vector2(58, 76)
	seal.seal_text = "蜀山派"
	meta_box.add_child(seal)

	var st := _stats()
	var fl := _flags()

	# Group 1: 属性 (精力/心情/修为/理解/剑术)
	var attr_cols := []
	for spec: Array in [
		["精力", "energy", Color("#2e6f63"), 100],
		["心情", "mood", Color("#b86634"), 100],
		["修为", "cultivation", Color("#9a4a24"), 30],
		["理解", "understanding", Color("#5e4d82"), 30],
		["剑术", "sword", Color("#8a392c"), 30],
	]:
		var key := str(spec[1])
		var val := int(st.get(key, 0))
		var delta := val - int(_prev_stats.get(key, val)) if not _prev_stats.is_empty() else 0
		attr_cols.append({"label": str(spec[0]), "val": val, "max": int(spec[3]), "color": spec[2], "delta": delta})
	row.add_child(_make_stat_scroll_group("属\n性", attr_cols))

	# Group 2: 同门 (听岚/小棠/云舟)
	var aff_cols := []
	for spec2: Array in [
		["听岚", "affinity_tinglan", Color("#2d6355"), 100],
		["小棠", "affinity_xiaotang", Color("#a2543d"), 100],
		["云舟", "affinity_yunzhou", Color("#475b7a"), 100],
	]:
		var k2 := str(spec2[1])
		var v2 := int(st.get(k2, 0))
		var d2 := v2 - int(_prev_stats.get(k2, v2)) if not _prev_stats.is_empty() else 0
		aff_cols.append({"label": str(spec2[0]), "val": v2, "max": int(spec2[3]), "color": spec2[2], "delta": d2})
	row.add_child(_make_stat_scroll_group("同\n门", aff_cols))

	# Group 3: 技艺 (辨药/点茶/拆招)
	var art_cols := []
	for spec3: Array in [["herb", "辨药"], ["tea", "点茶"], ["sword", "拆招"]]:
		var aid := str(spec3[0])
		var av := 100 if bool(fl.get("art_%s_master" % aid, false)) else (65 if bool(fl.get("art_%s_won" % aid, false)) else (25 if bool(fl.get("art_%s_done" % aid, false)) else 5))
		art_cols.append({"label": str(spec3[1]), "val": av, "max": 100, "color": Color("#3a6a5e"), "delta": 0})
	row.add_child(_make_stat_scroll_group("技\n艺", art_cols))

	# Group 4: 剑境与行囊摘要 + 返回按钮
	var summary_v := VBoxContainer.new()
	summary_v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	summary_v.add_theme_constant_override("separation", 3)
	row.add_child(summary_v)
	var lit_n := (_profile.get("lit_meridians", []) as Array).size()
	var s_t := int(_profile.get("sword_temper", 0))
	var set_txt := str(_profile.get("set_summary_text", "未成套"))
	summary_v.add_child(_lbl("执剑：%s%s · 甲：%s%s" % [
		str(_profile.get("sword_name", "青松木剑")), ("+%d" % s_t) if s_t > 0 else "",
		str(_profile.get("armor_name", "听雨青衫")), (" · " + set_txt) if set_txt != "未成套" else ""
	], 12, INK))
	summary_v.add_child(_lbl("经脉：%d / 6 穴 · 银：%d 文" % [lit_n, int(st.get("silver", 0))], 14, JADE))
	if str(_state.get("phase", "ready")) == "ready":
		var back_btn := Button.new()
		back_btn.name = "BackToCommandScrollBtn"
		back_btn.text = "收起属性 · 回到指令栏"
		back_btn.add_theme_font_size_override("font_size", 13)
		back_btn.add_theme_stylebox_override("normal", _pill_style(JADE, GOLD))
		back_btn.add_theme_color_override("font_color", Color("#fff9eb"))
		back_btn.pressed.connect(func() -> void:
			force_stats_scroll = false
			_invoke_cb("sync_ui_state", [open_popover_id, force_stats_scroll, slice_collapsed])
			_refresh_bottom_mode()
		)
		summary_v.add_child(back_btn)
	return row


func _make_stat_scroll_group(vtitle: String, cols: Array) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)

	var vsep := ColorRect.new()
	vsep.color = Color(0.45, 0.36, 0.24, 0.35)
	vsep.custom_minimum_size = Vector2(1.5, 76)
	vsep.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(vsep)

	var gl := _lbl(vtitle, 14, CINNABAR)
	gl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h.add_child(gl)

	for c: Dictionary in cols:
		var meter := _VerticalInkStatCol.new()
		meter.label_txt = _to_vertical_chars(str(c["label"]))
		meter.value = int(c["val"])
		meter.max_value = int(c["max"])
		meter.bar_color = c["color"] as Color
		meter.delta = int(c["delta"])
		meter.custom_minimum_size = Vector2(22, 88)
		meter.tooltip_text = "%s：%d" % [str(c["label"]), int(c["val"])]
		h.add_child(meter)
	return h


func _on_command_tile_pressed(tid: String) -> void:
	if tid == "build":
		_invoke_cb("open_build")
		return
	if MonthDirector.is_month_mode(_state) and tid in ["martial", "dao", "arts", "rest"]:
		if active_sub_category == tid:
			_close_sub_scroll()
		else:
			_open_sub_scroll(tid)
		return
	_close_sub_scroll()
	if open_popover_id == tid and is_instance_valid(_popover_panel) and _popover_panel.visible:
		_close_popover()
	else:
		_open_popover(tid, true)


func _open_sub_scroll(tid: String) -> void:
	active_sub_category = tid
	if is_instance_valid(_popover_panel) and _popover_panel.visible:
		_close_popover()
	WuxiaUiSfx.play(self, "scroll_unroll", -7.0)
	_populate_sub_scroll(tid)
	_apply_responsive_layout()
	_refresh_bottom_mode()
	if is_instance_valid(_bottom_sub_row):
		_bottom_sub_row.modulate.a = 0.0
		var tw := create_tween()
		tw.tween_property(_bottom_sub_row, "modulate:a", 1.0, 0.16)


func _close_sub_scroll() -> void:
	if active_sub_category.is_empty():
		return
	active_sub_category = ""
	if is_instance_valid(_sub_hover_pill):
		_sub_hover_pill.visible = false
	_refresh_bottom_mode()


func _set_sub_hover_hint(hint_txt: String) -> void:
	if not is_instance_valid(_sub_hover_pill) or not is_instance_valid(_sub_hover_lbl):
		return
	if hint_txt.is_empty():
		_sub_hover_pill.visible = false
	else:
		_sub_hover_lbl.text = hint_txt
		_sub_hover_pill.visible = true


func _add_sub_tile(node_name: String, vlbl: String, tex: Texture2D, hint_txt: String, disabled_flag: bool, on_press: Callable, alert_dot := false) -> void:
	if not is_instance_valid(_bottom_sub_row):
		return
	var sb := _SubCommandTile.new()
	sb.name = node_name
	sb.vlabel = vlbl
	sb.icon_tex = tex
	sb.hint_text = hint_txt
	sb.dimmed = disabled_flag
	sb.disabled = disabled_flag
	sb.has_alert = alert_dot
	sb.custom_minimum_size = Vector2(92, 92)
	sb.hovered_hint.connect(_set_sub_hover_hint)
	sb.pressed.connect(on_press)
	_bottom_sub_row.add_child(sb)


func _populate_sub_scroll(tid: String) -> void:
	if not is_instance_valid(_bottom_sub_row):
		return
	for ch: Node in _bottom_sub_row.get_children():
		_bottom_sub_row.remove_child(ch)
		ch.queue_free()
	var back_b := _SubReturnDiamondTile.new()
	back_b.name = "SubScrollBackBtn"
	back_b.custom_minimum_size = Vector2(96, 92)
	back_b.pressed.connect(func() -> void:
		WuxiaUiSfx.play(self, "page_turn", -8.0)
		_close_sub_scroll()
	)
	_bottom_sub_row.add_child(back_b)

	var st := _stats()
	var fl := _flags()
	var cur_e := int(st.get("energy", 0))
	var cats := _categorized_actions()
	var drill_icons := {
		"month_drill_sword": [TEX_SUB_SWORD, "基\n本\n功"],
		"month_drill_qi": [TEX_SUB_QI, "内\n功"],
		"month_drill_qinggong": [TEX_SUB_QINGGONG, "轻\n功"],
		"month_drill_spar": [TEX_SUB_SPAR, "对\n招"],
	}

	match tid:
		"martial":
			for d: Dictionary in MonthDirector.MONTHLY_DRILLS:
				var did := str(d["id"])
				var cost := int(d.get("energy", 30))
				var enough := cur_e >= cost
				var meta_di: Array = drill_icons.get(did, [TEX_SUB_SWORD, "修\n习"]) as Array
				var h_s := "%s｜%s" % [str(d["label"]), str(d["desc"]) if enough else ("精力不足（需 %d · 可点进旬恢复）" % cost)]
				_add_sub_tile("SubCmd_" + did, str(meta_di[1]), meta_di[0] as Texture2D, h_s, not enough, func() -> void:
					WuxiaUiSfx.play(self, "seal_stamp", -6.0)
					_invoke_cb("month_drill", [did])
				)
			var next_tid := "tourney_round_1"
			var next_t_name := "第一场·听雨初阵"
			for tr_d: Dictionary in SHUSHAN_TOURNEY_TIERS:
				if not bool(fl.get(str(tr_d["flag"]), false)):
					next_tid = str(tr_d["id"])
					next_t_name = str(tr_d["round_label"])
					break
			_add_sub_tile("SubCmd_tourney", "小\n比", TEX_ICON_MARTIAL, "蜀山演武小比 · %s（不耗精力与天数）" % next_t_name, false, func() -> void:
				WuxiaUiSfx.play(self, "seal_stamp", -6.0)
				_invoke_cb("open_tourney", [next_tid])
			)
			_add_sub_tile("SubCmd_fellow_spar", "切\n磋", TEX_SUB_SPAR, "同门切磋 · 邀沈听岚 / 唐小棠 / 顾云舟 / 余观涛实战印证（不耗精力与天数）", false, func() -> void:
				WuxiaUiSfx.play(self, "seal_stamp", -6.0)
				_close_sub_scroll()
				_open_popover("martial", true)
			)
			var unlocked_styles: Array[String] = []
			for st_d: Dictionary in Chapter1BuildSystem.SWORD_STYLES:
				var sid_c := str(st_d["id"])
				if Chapter1BuildSystem.is_style_unlocked(sid_c, _state, false):
					unlocked_styles.append(sid_c)
			var cur_sid := str(_profile.get("style_id", "style_songfeng"))
			var cur_sname := str(_profile.get("style_name", "松风正剑"))
			var cur_arch := str(_profile.get("style_archetype", "稳守反击"))
			var next_sid := "style_songfeng"
			if unlocked_styles.size() > 1:
				var c_idx := unlocked_styles.find(cur_sid)
				next_sid = unlocked_styles[(c_idx + 1) % unlocked_styles.size()]
			var style_hint := "当前剑路【%s · %s】（已通 %d/3 套 · 已习武学 %d/%d 式）｜%s｜%s" % [
				cur_sname,
				cur_arch,
				unlocked_styles.size(),
				int(_profile.get("unlocked_skill_count", 1)),
				int(_profile.get("total_skill_count", 10)),
				str(_profile.get("next_skill_hint", "")),
				("点击切换下一套剑路" if unlocked_styles.size() > 1 else "点击打开剑心行囊查看各路与招式参悟条件"),
			]
			_add_sub_tile("SubCmd_cycle_style", "剑\n路", TEX_ICON_BUILD, style_hint, false, func() -> void:
				if unlocked_styles.size() > 1:
					WuxiaUiSfx.play(self, "style_awaken", -5.5)
					_invoke_cb("select_style", [next_sid])
				else:
					WuxiaUiSfx.play(self, "scroll_unroll", -6.0)
					_invoke_cb("open_build")
			)
		"dao":
			for did_d: String in ["month_drill_qi", "month_drill_spar"]:
				for d2: Dictionary in MonthDirector.MONTHLY_DRILLS:
					if str(d2["id"]) == did_d:
						var cost2 := int(d2.get("energy", 35))
						var enough2 := cur_e >= cost2
						var meta_d2: Array = drill_icons[did_d] as Array
						_add_sub_tile("SubCmd_" + did_d, str(meta_d2[1]), meta_d2[0] as Texture2D, "%s｜%s" % [str(d2["label"]), str(d2["desc"])], not enough2, func() -> void:
							WuxiaUiSfx.play(self, "seal_stamp", -6.0)
							_invoke_cb("month_drill", [did_d])
						)
			var added_dao := 0
			for raw_a: Variant in (cats.get("dao", []) as Array):
				if added_dao >= 3:
					break
				var ad := raw_a as Dictionary
				if not bool(ad.get("enabled", false)):
					continue
				var aid := str(ad.get("id", ""))
				var short_v := "师\n父" if "mentor" in aid else ("同\n门" if "partner" in aid or "companion" in aid else "问\n道")
				_add_sub_tile("SubCmd_act_" + aid, short_v, TEX_ICON_DAO, "%s｜%s" % [str(ad.get("label", "请益")), str(ad.get("reason", ""))], false, func() -> void:
					_close_sub_scroll()
					_invoke_cb("run_action", [aid])
				)
				added_dao += 1
		"arts":
			for art_s: Array in [
				["herb", "辨\n药", TEX_SUB_HERB, "采药辨草 · 胜得回春草露（精力 15）"],
				["tea", "点\n茶", TEX_SUB_TEA, "煎水点茶 · 胜得心情与清心露（精力 15）"],
				["sword", "拆\n招", TEX_SUB_CHESS, "棋局拆招 · 胜得理解与感悟（精力 15）"],
				["forge", "炼\n剑", TEX_SUB_FORGE, "炼剑开锋 · 强化实战攻击（精力 15）"],
			]:
				var akey := str(art_s[0])
				var done_a := bool(fl.get("art_%s_done" % akey, false))
				var won_a := bool(fl.get("art_%s_won" % akey, false))
				var mast_a := bool(fl.get("art_%s_master" % akey, false))
				var lock_a := mast_a or (done_a and not won_a)
				var tag_a := "（已精通）" if mast_a else ("（可再精进）" if won_a else ("（已试炼）" if done_a else ""))
				_add_sub_tile("SubCmd_art_" + akey, str(art_s[1]), art_s[2] as Texture2D, str(art_s[3]) + tag_a, lock_a, func() -> void:
					_invoke_cb("open_minigame", [akey])
				)
			_add_sub_tile("SubCmd_market", "茶\n市", TEX_ICON_STROLL, "山脚茶市 · 采买草药、名茶棋谱或售出渔获", false, func() -> void:
				_invoke_cb("open_shushan_shop")
			)
		"rest":
			var is_yr_r := MonthDirector.is_year_mode(_state)
			_add_sub_tile("SubCmd_month_advance", ("进\n月" if is_yr_r else "进\n旬"), TEX_UI_LANTERN, ("推进至下月｜回满精力 100 · 心情 +10 · 触发当月大事" if is_yr_r else "进入下一旬回｜回满精力 100 · 心情 +10 · 触发当旬大事"), false, func() -> void:
				WuxiaUiSfx.play(self, "seal_stamp", -6.0)
				_invoke_cb("month_advance")
			)
			_add_sub_tile("SubCmd_almanac", ("年\n历" if is_yr_r else "月\n历"), TEX_ICON_JOURNAL, ("翻看四季十二月年历总览与岁终结局预览" if is_yr_r else "翻看霜秋月 3×3 九旬历览与下山前夜结局预览"), false, func() -> void:
				_invoke_cb("open_month_almanac")
			)
			var added_r := 0
			for raw_r: Variant in (cats.get("rest", []) as Array):
				if added_r >= 2:
					break
				var rd := raw_r as Dictionary
				if not bool(rd.get("enabled", false)):
					continue
				var raid := str(rd.get("id", ""))
				var r_vl := "归\n廊" if "return" in raid else "休\n息"
				_add_sub_tile("SubCmd_act_" + raid, r_vl, TEX_ICON_REST, "%s｜%s" % [str(rd.get("label", "歇息")), str(rd.get("reason", ""))], false, func() -> void:
					_close_sub_scroll()
					_invoke_cb("run_action", [raid])
				)
				added_r += 1

	_add_sub_tile("SubScrollExpandPopoverBtn", "详\n栏", TEX_ICON_JOURNAL, "展开完整详细列表 · 查看所有可修习、小比与尚未满足条件", false, func() -> void:
		_close_sub_scroll()
		_open_popover(tid, true)
	)


func _open_popover(tid: String, sync_cb := true) -> void:
	open_popover_id = tid
	if is_instance_valid(_scenic_walker):
		_scenic_walker.set("_popover_open", true)
	if is_instance_valid(_day1_micro_hint):
		_day1_micro_hint.visible = false
	WuxiaUiSfx.play(self, "scroll_unroll", -7.0)
	if is_instance_valid(_popover_panel):
		_popover_panel.visible = true
	var title_map := {
		"martial": "习武 · 后山练剑与试锋",
		"dao": "问道 · 师父点拨与同门请益",
		"arts": "技艺 · 六艺修身与实战增益",
		"stroll": "闲逛 · 山门侠友与江湖机缘",
		"travel": "远行 · 清溪集镇与双城舟渡",
		"rest": "歇息 · 听雨养神与归廊",
		"journal": "功课 · 师门进度与行旅札记",
		"dispatch": "江湖传书 · 蜀山侠友委托",
	}
	if is_instance_valid(_popover_title):
		_popover_title.text = str(title_map.get(tid, "行动"))
	for k: Variant in _popover_cat_nodes.keys():
		var ctrl := _popover_cat_nodes[k] as Control
		if is_instance_valid(ctrl):
			ctrl.visible = (str(k) == tid)
	_apply_popover_filter(tid)
	if sync_cb:
		_invoke_cb("sync_ui_state", [open_popover_id, force_stats_scroll, slice_collapsed])


func _resize_popover_for(tid: String, visible_cnt: int) -> void:
	if not is_instance_valid(_popover_panel):
		return
	var rows := maxi(1, visible_cnt)
	var target_h := 220.0
	var half_w := 350.0
	match tid:
		"arts":
			target_h = 308.0
		"journal":
			half_w = 430.0
			target_h = 492.0
		"dispatch":
			half_w = 430.0
			target_h = 472.0
		"stroll":
			half_w = 460.0
			target_h = clampf(336.0 + float(rows) * 58.0, 368.0, 468.0)
		"martial":
			half_w = 430.0
			target_h = clampf(380.0 + float(rows) * 58.0, 400.0, 520.0) if MonthDirector.is_month_mode(_state) else clampf(310.0 + float(rows) * 64.0, 360.0, 500.0)
		"dao":
			half_w = 430.0 if MonthDirector.is_month_mode(_state) else 350.0
			target_h = clampf(250.0 + float(rows) * 58.0, 290.0, 448.0) if MonthDirector.is_month_mode(_state) else clampf(112.0 + float(rows) * 66.0, 158.0, 368.0)
		"travel":
			target_h = clampf(154.0 + float(rows) * 66.0, 176.0, 376.0)
		_:
			target_h = clampf(112.0 + float(rows) * 66.0, 158.0, 368.0)
	_popover_panel.set_meta("vis_cnt", visible_cnt)
	var vp := size if (size.x > 0.0 and size.y > 0.0) else (get_viewport_rect().size if is_inside_tree() else Vector2.ZERO)
	if vp.x > 0.0 and vp.y > 0.0:
		half_w = minf(half_w, (vp.x - 36.0) * 0.5)
		target_h = clampf(target_h, 150.0, maxf(240.0, vp.y - BOTTOM_SCROLL_H - 96.0))
	_popover_panel.offset_left = -half_w
	_popover_panel.offset_right = half_w
	_popover_panel.offset_top = -(BOTTOM_SCROLL_H + 12.0 + target_h)
	_popover_panel.offset_bottom = -(BOTTOM_SCROLL_H + 12.0)


func _close_popover() -> void:
	open_popover_id = ""
	if is_instance_valid(_scenic_walker):
		_scenic_walker.set("_popover_open", false)
	if is_instance_valid(_popover_panel):
		_popover_panel.visible = false
	_invoke_cb("sync_ui_state", ["", force_stats_scroll, slice_collapsed])


func _categorized_actions() -> Dictionary:
	var out := {"martial": [], "dao": [], "arts": [], "stroll": [], "travel": [], "rest": []}
	for raw_a: Variant in _actions:
		if not (raw_a is Dictionary):
			continue
		var a := raw_a as Dictionary
		var aid := str(a.get("id", ""))
		var bucket := _xiake_category_for(aid)
		(out[bucket] as Array).append(a)
	return out


static func _xiake_category_for(aid: String) -> String:
	if "stroll" in aid or "mountain_gate" in aid or aid.begins_with("bond_"):
		return "stroll"
	if aid in ["go_to_town", "go_chengdu_city", "go_hangzhou_city", "travel_chengdu_from_post", "travel_hangzhou_from_post", "open_city_ferry_post"] or "escort" in aid or "ferry" in aid or aid.begins_with("record_"):
		return "travel"
	if aid in ["rest_practice", "sleep_until_morning", "return_to_corridor", "return_corridor_from_gate", "return_from_town"] or "rest" in aid or "tea_" in aid:
		return "rest"
	if aid in ["pine_wind", "listening_rain", "returning_tide", "rising_peak", "swift_swallow", "open_companion_drills", "open_partner_opening", "open_morning_lesson", "begin_sparring", "begin_mountain_duel", "begin_formation_trial", "begin_courtyard_human_duel", "begin_wentian_boss_trial", "go_to_mountain"] or "duel" in aid or "formation" in aid:
		return "martial"
	return "dao"


func _build_action_popovers(params: Dictionary) -> void:
	_popover_panel = PanelContainer.new()
	_popover_panel.name = "XiakeActionPopover"
	_popover_panel.visible = false
	_popover_panel.z_index = 60
	_popover_panel.anchor_left = 0.5
	_popover_panel.anchor_right = 0.5
	_popover_panel.anchor_top = 1.0
	_popover_panel.anchor_bottom = 1.0
	_popover_panel.offset_left = -350
	_popover_panel.offset_right = 350
	_popover_panel.offset_top = -(BOTTOM_SCROLL_H + 340)
	_popover_panel.offset_bottom = -(BOTTOM_SCROLL_H + 12)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.96, 0.92, 0.84, 0.96)
	st.border_color = GOLD
	st.set_border_width_all(2)
	st.set_corner_radius_all(9)
	st.set_content_margin_all(12)
	st.shadow_color = Color(0, 0, 0, 0.30)
	st.shadow_size = 10
	_popover_panel.add_theme_stylebox_override("panel", st)
	add_child(_popover_panel)

	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 8)
	_popover_panel.add_child(pv)

	var hdr := HBoxContainer.new()
	pv.add_child(hdr)
	_popover_title = _lbl("行动", 19, INK)
	_popover_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(_popover_title)

	_popover_locked_btn = Button.new()
	_popover_locked_btn.name = "ShowLockedActionsToggle"
	_popover_locked_btn.text = "显示未解锁"
	_popover_locked_btn.add_theme_font_size_override("font_size", 14)
	_popover_locked_btn.pressed.connect(func() -> void:
		_show_locked = not _show_locked
		_apply_popover_filter(open_popover_id)
	)
	hdr.add_child(_popover_locked_btn)

	var xbtn := Button.new()
	xbtn.name = "CloseActionPopoverButton"
	xbtn.text = "合上"
	xbtn.add_theme_font_size_override("font_size", 14)
	xbtn.pressed.connect(_close_popover)
	hdr.add_child(xbtn)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pv.add_child(scroll)

	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 8)
	scroll.add_child(body)

	var cats := _categorized_actions()
	var locked_all := bool(params.get("input_locked", false))
	var current_day := int(_state.get("day", 1))

	for cat_id: String in ["martial", "dao", "arts", "stroll", "travel", "rest", "journal", "dispatch"]:
		var cbox := VBoxContainer.new()
		cbox.name = "PopCat_" + cat_id
		cbox.visible = false
		cbox.add_theme_constant_override("separation", 6)
		body.add_child(cbox)
		_popover_cat_nodes[cat_id] = cbox

		if cat_id == "stroll":
			_populate_stroll_header(cbox, params)
		elif cat_id == "martial":
			var next_sk_hint := str(_profile.get("next_skill_hint", ""))
			var unl_cnt := int(_profile.get("unlocked_skill_count", 1))
			var tot_cnt := int(_profile.get("total_skill_count", 10))
			if not next_sk_hint.is_empty():
				var hint_strip := PanelContainer.new()
				hint_strip.name = "MartialSkillHintBanner"
				hint_strip.add_theme_stylebox_override("panel", _pill_style(Color(0.89, 0.94, 0.90, 0.94), JADE))
				var h_lbl := _lbl("◆ 武学进展（已悟 %d / %d 式）：%s" % [unl_cnt, tot_cnt, next_sk_hint], 14, Color("#173b2f"), true)
				hint_strip.add_child(h_lbl)
				cbox.add_child(hint_strip)
			if MonthDirector.is_month_mode(_state):
				_populate_month_drills_box(cbox, locked_all)
			_populate_fellow_spar_box(cbox, locked_all)
			_populate_tournament_box(cbox, locked_all)
		elif cat_id == "dao":
			if MonthDirector.is_month_mode(_state):
				_populate_month_drills_box(cbox, locked_all)
		elif cat_id == "arts":
			_populate_arts_box(cbox, locked_all)
			continue
		elif cat_id == "journal":
			_populate_journal_box(cbox, params)
			continue
		elif cat_id == "dispatch":
			_populate_dispatch_box(cbox, params)
			continue

		var list: Array = cats.get(cat_id, [])
		if cat_id == "travel":
			var ch2_b := Button.new()
			ch2_b.name = "Ch2DirectFromScrollButton"
			ch2_b.text = "★ 第二章 · 出蜀入江湖（成都 / 杭州 / 古剑坛 / 青城论剑塔）"
			ch2_b.add_theme_font_size_override("font_size", 15)
			ch2_b.add_theme_stylebox_override("normal", _pill_style(Color("#2f4842"), GOLD))
			ch2_b.add_theme_stylebox_override("hover", _pill_style(Color("#3d6158"), GOLD_BRIGHT))
			ch2_b.add_theme_color_override("font_color", Color("#fff8e4"))
			ch2_b.custom_minimum_size.y = 38
			ch2_b.pressed.connect(func() -> void: _invoke_cb("open_ch2"))
			cbox.add_child(ch2_b)
		elif cat_id == "rest":
			if MonthDirector.is_month_mode(_state):
				var adv_r := Button.new()
				adv_r.name = "RestAdvanceMonthBtn"
				adv_r.disabled = locked_all
				adv_r.custom_minimum_size.y = 38
				adv_r.text = "★ 歇息入夜 · 推进下一旬回（回满精力 100 · 心情 +10）▶"
				adv_r.add_theme_font_size_override("font_size", 14)
				adv_r.add_theme_stylebox_override("normal", _pill_style(CINNABAR, GOLD_BRIGHT))
				adv_r.add_theme_stylebox_override("hover", _pill_style(CINNABAR.lightened(0.08), GOLD_BRIGHT))
				adv_r.add_theme_color_override("font_color", Color("#fff8e4"))
				adv_r.pressed.connect(func() -> void: _invoke_cb("month_advance"))
				cbox.add_child(adv_r)
			var slow_card := PanelContainer.new()
			slow_card.name = "SlowRoamRestCard"
			slow_card.add_theme_stylebox_override("panel", _card_btn_style(true, true))
			cbox.add_child(slow_card)
			var sr_h := HBoxContainer.new()
			sr_h.add_theme_constant_override("separation", 8)
			slow_card.add_child(sr_h)
			var rest_free_b := Button.new()
			rest_free_b.name = "RestSlowRoamRestButton"
			rest_free_b.disabled = locked_all
			rest_free_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			rest_free_b.custom_minimum_size.y = 36
			rest_free_b.text = "★ 静养回神（回满精力 100 · 不耗天数）"
			rest_free_b.add_theme_font_size_override("font_size", 14)
			rest_free_b.add_theme_stylebox_override("normal", _pill_style(JADE, GOLD))
			rest_free_b.add_theme_stylebox_override("hover", _pill_style(JADE.lightened(0.08), GOLD_BRIGHT))
			rest_free_b.add_theme_color_override("font_color", Color("#fff8e4"))
			rest_free_b.pressed.connect(func() -> void: _invoke_cb("slow_roam_rest"))
			sr_h.add_child(rest_free_b)
			var slow_on_r := bool(_flags().get("slow_roam_mode", false))
			var slow_t_b := Button.new()
			slow_t_b.name = "RestSlowRoamToggleButton"
			slow_t_b.disabled = locked_all
			slow_t_b.custom_minimum_size = Vector2(148, 36)
			slow_t_b.text = "慢养模式：开" if slow_on_r else "慢养模式：关"
			slow_t_b.add_theme_font_size_override("font_size", 14)
			slow_t_b.add_theme_stylebox_override("normal", _pill_style(JADE if slow_on_r else Color("#4a3828"), GOLD))
			slow_t_b.add_theme_color_override("font_color", Color("#fff8e4"))
			slow_t_b.pressed.connect(func() -> void: _invoke_cb("toggle_slow_roam"))
			sr_h.add_child(slow_t_b)

		for a: Dictionary in list:
			var aid := str(a.get("id", ""))
			var enabled := bool(a.get("enabled", false))
			var btn := Button.new()
			btn.name = "ActionButton_" + aid
			btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			btn.disabled = locked_all or not enabled
			btn.set_meta("action_enabled", enabled)
			var title := str(a.get("label", "行动"))
			if bool(a.get("show_count", false)):
				title += " · 累计 %d 次" % int(a.get("count", 0))
			var sub := str(a.get("preview", a.get("description", "")))
			if not enabled and not str(a.get("reason", "")).is_empty():
				sub = str(a.get("reason", ""))
			btn.text = title if sub.is_empty() else "%s\n%s" % [title, sub]
			btn.custom_minimum_size.y = 58
			btn.add_theme_font_size_override("font_size", 15)
			btn.add_theme_stylebox_override("normal", _card_btn_style(enabled))
			btn.add_theme_stylebox_override("hover", _card_btn_style(true, true))
			btn.add_theme_stylebox_override("disabled", _card_btn_style(false))
			btn.add_theme_color_override("font_color", INK if enabled else MUTED_INK)
			btn.add_theme_color_override("font_hover_color", INK)
			btn.pressed.connect(func() -> void:
				WuxiaUiSfx.play(self, "seal_stamp", -6.0)
				_invoke_cb("run_action", [aid])
			)
			_attach_action_pills(btn, a, enabled)
			cbox.add_child(btn)

		if list.is_empty() and cat_id != "travel":
			cbox.add_child(_lbl("当前场景暂无可直接施展的此项行动。", 15, MUTED_INK, true))


func _extract_action_pills(a: Dictionary) -> Array[Dictionary]:
	var pills: Array[Dictionary] = []
	var fc: Dictionary = a.get("forecast", {}) as Dictionary
	var eff: Dictionary = fc.get("stats", a.get("effects", {})) as Dictionary
	var stat_meta := [
		["sword", "剑术", Color("#9a3529"), Color("#fff7e8")],
		["cultivation", "修为", Color("#9a6d20"), Color("#fff7e8")],
		["understanding", "理解", Color("#2f5878"), Color("#eef6fc")],
		["mood", "心情", Color("#2d6355"), Color("#eefaf4")],
	]
	for sm: Array in stat_meta:
		var val := int(eff.get(str(sm[0]), 0))
		if val > 0:
			pills.append({"txt": "%s +%d" % [str(sm[1]), val], "bg": sm[2], "fg": sm[3]})
			if pills.size() >= 2:
				break
	var e_delta := int(eff.get("energy", 0))
	if e_delta == 0 and int(a.get("energy_cost", 0)) > 0:
		e_delta = -int(a.get("energy_cost", 0))
	if e_delta < 0:
		pills.append({"txt": "精力 %d" % e_delta, "bg": Color("#5c4a3a"), "fg": Color("#f5ebd6")})
	elif e_delta > 0:
		pills.append({"txt": "精力 +%d" % e_delta, "bg": Color("#2d6355"), "fg": Color("#eefaf4")})
	var dur := int(fc.get("duration", a.get("time_cost", 0)))
	if dur > 0:
		pills.append({"txt": "%d时辰" % dur, "bg": Color("#7c623d"), "fg": Color("#fff8e4")})
	elif pills.is_empty():
		pills.append({"txt": "即时 / 免费", "bg": Color("#3b6b59"), "fg": Color("#fff8e4")})
	return pills


func _attach_action_pills(btn: Button, a: Dictionary, enabled: bool) -> void:
	if not enabled:
		return
	var pills := _extract_action_pills(a)
	if pills.is_empty():
		return
	var row := HBoxContainer.new()
	row.name = "ActionPreviewPills"
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.anchor_left = 0.55
	row.anchor_right = 1.0
	row.anchor_top = 0.0
	row.anchor_bottom = 0.0
	row.offset_right = -10
	row.offset_top = 6
	row.offset_bottom = 26
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 5)
	for p: Dictionary in pills:
		var chip := PanelContainer.new()
		chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var cs := StyleBoxFlat.new()
		cs.bg_color = p["bg"] as Color
		cs.set_corner_radius_all(4)
		cs.content_margin_left = 6
		cs.content_margin_right = 6
		cs.content_margin_top = 1
		cs.content_margin_bottom = 1
		chip.add_theme_stylebox_override("panel", cs)
		var l := Label.new()
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.text = str(p["txt"])
		l.add_theme_font_size_override("font_size", 13)
		l.add_theme_color_override("font_color", p["fg"] as Color)
		chip.add_child(l)
		row.add_child(chip)
	btn.add_child(row)


func _apply_popover_filter(tid: String) -> void:
	var cbox := _popover_cat_nodes.get(tid) as Control
	var locked_cnt := 0
	var visible_cnt := 0
	if cbox != null:
		for ch: Node in cbox.get_children():
			if ch is Button and str(ch.name).begins_with("ActionButton_"):
				var b := ch as Button
				var en := bool(b.get_meta("action_enabled", true))
				if not en:
					locked_cnt += 1
				b.visible = en or _show_locked
				if b.visible:
					visible_cnt += 1
	if is_instance_valid(_popover_locked_btn):
		_popover_locked_btn.visible = locked_cnt > 0
		_popover_locked_btn.text = ("收起未解锁（%d）" % locked_cnt) if _show_locked else ("尚未满足（%d）▶" % locked_cnt)
	_resize_popover_for(tid, visible_cnt)


func _populate_month_drills_box(cbox: VBoxContainer, locked_all: bool) -> void:
	var mbox := PanelContainer.new()
	mbox.name = "MonthQuickDrillsPanel"
	mbox.add_theme_stylebox_override("panel", _pill_style(Color("#2d2219"), GOLD))
	cbox.add_child(mbox)
	var mv := VBoxContainer.new()
	mv.add_theme_constant_override("separation", 5)
	mbox.add_child(mv)
	var cur_e := int(_stats().get("energy", 0))
	var m_info := MonthDirector.mood_multiplier_info(int(_stats().get("mood", 60)))
	mv.add_child(_lbl("◆ 旬历快捷修习（当前精力 %d ｜ %s %s · 可直接出画架涨功力）" % [cur_e, str(m_info["tag"]), str(m_info["pct"])], 14, GOLD_BRIGHT))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 6)
	mv.add_child(grid)
	for d: Dictionary in MonthDirector.MONTHLY_DRILLS:
		var did := str(d["id"])
		var cost := int(d.get("energy", 30))
		var enough := cur_e >= cost
		var db := Button.new()
		db.name = "MonthDrillBtn_" + did
		db.disabled = locked_all or not enough
		db.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		db.custom_minimum_size.y = 50
		db.alignment = HORIZONTAL_ALIGNMENT_LEFT
		db.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		db.text = "%s\n%s" % [str(d["label"]), str(d["desc"]) if enough else ("精力不足（需 %d · 可点推进旬回）" % cost)]
		db.add_theme_font_size_override("font_size", 13)
		db.add_theme_stylebox_override("normal", _card_btn_style(enough, true))
		db.add_theme_stylebox_override("hover", _card_btn_style(true, true))
		db.add_theme_stylebox_override("disabled", _card_btn_style(false))
		db.add_theme_color_override("font_color", INK if enough else MUTED_INK)
		db.pressed.connect(func() -> void:
			WuxiaUiSfx.play(self, "seal_stamp", -6.0)
			_invoke_cb("month_drill", [did])
		)
		grid.add_child(db)

	var s_row := HBoxContainer.new()
	s_row.name = "MonthStyleSwitcherRow"
	s_row.add_theme_constant_override("separation", 6)
	mv.add_child(s_row)
	s_row.add_child(_lbl("实战剑路：", 13, Color("#e8dcc4")))
	var cur_st_id := str(_profile.get("style_id", "style_songfeng"))
	for st_opt: Dictionary in Chapter1BuildSystem.SWORD_STYLES:
		var opt_id := str(st_opt["id"])
		var opt_ok := Chapter1BuildSystem.is_style_unlocked(opt_id, _state, false)
		var opt_act := (opt_id == cur_st_id)
		var sb := Button.new()
		sb.name = "MonthStyleBtn_" + opt_id
		sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sb.custom_minimum_size.y = 28
		sb.disabled = locked_all or not opt_ok
		sb.text = ("★ " if opt_act else "") + str(st_opt["name"]) + ("·" + str(st_opt["archetype"]) if opt_ok else "（未通）")
		sb.tooltip_text = str(st_opt["effect_desc"]) if opt_ok else ("解锁途径：" + str(st_opt["unlock_desc"]))
		sb.add_theme_font_size_override("font_size", 13)
		sb.add_theme_stylebox_override("normal", _pill_style(Color("#366452") if opt_act else (Color("#3b2e22") if opt_ok else Color("#241e19")), GOLD_BRIGHT if opt_act else GOLD))
		sb.add_theme_color_override("font_color", GOLD_BRIGHT if opt_act else (Color("#f7efd9") if opt_ok else Color("#857b6d")))
		sb.pressed.connect(func() -> void:
			WuxiaUiSfx.play(self, "seal_stamp", -6.0)
			_invoke_cb("select_style", [opt_id])
		)
		s_row.add_child(sb)


func _populate_fellow_spar_box(cbox: VBoxContainer, locked_all: bool) -> void:
	var box := PanelContainer.new()
	box.name = "FellowSparBox"
	var st_box := StyleBoxFlat.new()
	st_box.bg_color = Color("#1e2d28")
	st_box.border_color = GOLD
	st_box.set_border_width_all(2)
	st_box.set_corner_radius_all(8)
	st_box.content_margin_left = 10
	st_box.content_margin_right = 10
	st_box.content_margin_top = 8
	st_box.content_margin_bottom = 8
	box.add_theme_stylebox_override("panel", st_box)
	cbox.add_child(box)

	var fl := _flags()
	var st := _stats()
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	box.add_child(vb)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8)
	vb.add_child(hdr)
	var title_l := _lbl("◆ 同门切磋 · 实战印证（不耗精力与天数 · 涨情义与武学）", 15, GOLD_BRIGHT)
	title_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(title_l)
	var won_f := 0
	for fr: Dictionary in FELLOW_SPAR_ROSTER:
		if bool(fl.get(str(fr["flag"]), false)):
			won_f += 1
	hdr.add_child(_lbl("已印证 %d/4 位" % won_f, 13, Color("#d9cfb8")))

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	vb.add_child(row)

	for fr2: Dictionary in FELLOW_SPAR_ROSTER:
		var sid := str(fr2["id"])
		var fwon := bool(fl.get(str(fr2["flag"]), false))
		var aff_k := str(fr2["aff_key"])
		var aff_tag := ("情义 %d" % int(st.get(aff_k, 20))) if not aff_k.is_empty() else "长老考校"
		var fb := Button.new()
		fb.name = "FellowSparBtn_" + sid
		fb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fb.custom_minimum_size.y = 84
		fb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		fb.disabled = locked_all
		var tag := "★ 已切磋 · 再约" if fwon else "▶ 邀战切磋"
		fb.text = "%s · %s\n%s · %s\n%s\n%s" % [
			str(fr2["name"]), str(fr2["style"]),
			str(fr2["stage_tag"]), aff_tag,
			str(fr2["reward_tag"]), tag
		]
		fb.add_theme_font_size_override("font_size", 13)
		var bg := JADE if fwon else Color("#27473e")
		var brd := GOLD_BRIGHT if fwon else GOLD
		fb.add_theme_stylebox_override("normal", _pill_style(bg, brd))
		fb.add_theme_stylebox_override("hover", _pill_style(bg.lightened(0.10), GOLD_BRIGHT))
		fb.add_theme_color_override("font_color", Color("#fff8e4"))
		fb.pressed.connect(func() -> void:
			WuxiaUiSfx.play(self, "seal_stamp", -6.0)
			_close_popover()
			_invoke_cb("open_tourney", [sid])
		)
		row.add_child(fb)


func _populate_tournament_box(cbox: VBoxContainer, locked_all: bool) -> void:
	var box := PanelContainer.new()
	box.name = "ShushanTournamentBox"
	var st_box := StyleBoxFlat.new()
	st_box.bg_color = Color("#241b14")
	st_box.border_color = GOLD
	st_box.set_border_width_all(2)
	st_box.set_corner_radius_all(8)
	st_box.content_margin_left = 10
	st_box.content_margin_right = 10
	st_box.content_margin_top = 8
	st_box.content_margin_bottom = 8
	box.add_theme_stylebox_override("panel", st_box)
	cbox.add_child(box)

	var fl := _flags()
	var won_cnt := 0
	for t_chk: Dictionary in SHUSHAN_TOURNEY_TIERS:
		if bool(fl.get(str(t_chk["flag"]), false)):
			won_cnt += 1

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	box.add_child(vb)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8)
	vb.add_child(hdr)
	var title_l := _lbl("◆ 蜀山演武小比 · 称号进阶（当前：%s）" % _hero_title_text(), 15, GOLD_BRIGHT)
	title_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(title_l)
	hdr.add_child(_lbl("已胜 %d/3 场 · 不耗精力与天数" % won_cnt, 13, Color("#d9cfb8")))

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	vb.add_child(row)

	for tier: Dictionary in SHUSHAN_TOURNEY_TIERS:
		var tid := str(tier["id"])
		var flag_k := str(tier["flag"])
		var req_k := str(tier["req_flag"])
		var won := bool(fl.get(flag_k, false))
		var unlocked := req_k.is_empty() or bool(fl.get(req_k, false))
		var tb := Button.new()
		tb.name = "TourneyBtn_" + tid
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.custom_minimum_size.y = 76
		tb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tb.disabled = locked_all or not unlocked
		var tag := "★ 已胜出 · 再战练手" if won else ("▶ 出战演武" if unlocked else "未解锁（需胜上场）")
		tb.text = "%s\n%s\n%s" % [str(tier["round_label"]), str(tier["reward_text"]), tag]
		tb.add_theme_font_size_override("font_size", 13)
		var bg := JADE if won else (Color("#5e361c") if unlocked else Color("#302822"))
		var brd := GOLD_BRIGHT if won else (GOLD if unlocked else Color("#6e6250"))
		tb.add_theme_stylebox_override("normal", _pill_style(bg, brd))
		tb.add_theme_stylebox_override("hover", _pill_style(bg.lightened(0.09), GOLD_BRIGHT))
		tb.add_theme_stylebox_override("disabled", _pill_style(Color("#2a231e"), Color("#564c40")))
		tb.add_theme_color_override("font_color", Color("#fff8e4") if unlocked else Color("#9e9484"))
		tb.tooltip_text = "对手：%s" % str(tier["opponent"])
		tb.pressed.connect(func() -> void:
			WuxiaUiSfx.play(self, "seal_stamp", -6.0)
			_invoke_cb("open_tourney", [tid])
		)
		row.add_child(tb)

	if bool(fl.get("sq_rival_3_done", false)):
		var rwon := bool(fl.get("spar_rival_duel_won", false))
		var rbtn := Button.new()
		rbtn.name = "RivalDuelFromMartialBtn"
		rbtn.custom_minimum_size.y = 32
		rbtn.disabled = locked_all
		rbtn.text = "★ 宿敌决战 · 松崖定锋（vs 青城陆沉舟 · 首胜 +150文 · 解锁天书「万剑归宗」）" + (" [已胜]" if rwon else "")
		rbtn.add_theme_font_size_override("font_size", 13)
		rbtn.add_theme_stylebox_override("normal", _pill_style(Color("#6b211f"), GOLD_BRIGHT))
		rbtn.add_theme_stylebox_override("hover", _pill_style(Color("#872d2a"), Color("#fff0a8")))
		rbtn.add_theme_color_override("font_color", Color("#fff8e4"))
		rbtn.pressed.connect(func() -> void:
			WuxiaUiSfx.play(self, "seal_stamp", -6.0)
			_invoke_cb("open_tourney", ["spar_rival_duel"])
		)
		vb.add_child(rbtn)

	var dwon := bool(fl.get("spar_duo_masters_won", false))
	var duo_unlocked := bool(fl.get("tourney_round_1_won", false)) or bool(fl.get("spar_rival_duel_won", false)) or bool(fl.get("month_step_6_done", false)) or bool(fl.get("year_step_9_done", false))
	var dbtn := Button.new()
	dbtn.name = "DuoMastersTrialBtn"
	dbtn.custom_minimum_size.y = 32
	dbtn.disabled = locked_all or not duo_unlocked
	dbtn.text = "★ 终极试炼 · 松崖双璧（陆沉舟 & 谢清秋合战 · 首胜 +240文 · 称号「双璧破锋」）" + (" [已胜]" if dwon else ("" if duo_unlocked else " [需胜演武第一场或入下旬]"))
	dbtn.add_theme_font_size_override("font_size", 13)
	dbtn.add_theme_stylebox_override("normal", _pill_style(Color("#4c2334") if duo_unlocked else Color("#2a231e"), GOLD_BRIGHT if duo_unlocked else Color("#6e6250")))
	dbtn.add_theme_stylebox_override("hover", _pill_style(Color("#693047"), Color("#fff0a8")))
	dbtn.add_theme_stylebox_override("disabled", _pill_style(Color("#2a231e"), Color("#564c40")))
	dbtn.add_theme_color_override("font_color", Color("#fff8e4") if duo_unlocked else Color("#9e9484"))
	dbtn.pressed.connect(func() -> void:
		WuxiaUiSfx.play(self, "seal_stamp", -6.0)
		_invoke_cb("open_tourney", ["spar_duo_masters"])
	)
	vb.add_child(dbtn)


func _populate_stroll_header(cbox: VBoxContainer, params: Dictionary) -> void:
	var box := VBoxContainer.new()
	box.name = "IdleEncounterBox"
	box.add_theme_constant_override("separation", 6)
	cbox.add_child(box)

	var locked_all := bool(params.get("input_locked", false))
	var st := _stats()
	var fl := _flags()
	var state_proxy := {"stats": st, "flags": fl, "slot": int(_state.get("slot", _state.get("slot_index", 0)))}
	var tod_meta := StrollEncountersScript.tod_meta_for(StrollEncountersScript.active_tod_id(state_proxy, false))

	var hdr_bar := HBoxContainer.new()
	hdr_bar.add_theme_constant_override("separation", 8)
	box.add_child(hdr_bar)
	var hdr_l := _lbl("◆ 蜀山五景 · %s（耗精力10 · 可候时蹲守同门与好物）" % str(tod_meta["tag"]), 14, JADE)
	hdr_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_bar.add_child(hdr_l)
	var tod_btn := Button.new()
	tod_btn.name = "CycleTodButton"
	tod_btn.disabled = locked_all
	tod_btn.text = "候时切换（%s）" % str(tod_meta["short"])
	tod_btn.custom_minimum_size = Vector2(118, 26)
	tod_btn.add_theme_font_size_override("font_size", 13)
	tod_btn.add_theme_stylebox_override("normal", _pill_style(Color("#2a2621"), GOLD))
	tod_btn.add_theme_stylebox_override("hover", _pill_style(Color("#3d362e"), GOLD_BRIGHT))
	tod_btn.add_theme_color_override("font_color", Color("#fff8e4"))
	tod_btn.pressed.connect(func() -> void: _invoke_cb("cycle_tod"))
	hdr_bar.add_child(tod_btn)

	var slow_on_s := bool(fl.get("slow_roam_mode", false))
	var sr_toggle := Button.new()
	sr_toggle.name = "SlowRoamToggleButton"
	sr_toggle.disabled = locked_all
	sr_toggle.text = "慢养：开" if slow_on_s else "慢养：关"
	sr_toggle.custom_minimum_size = Vector2(82, 26)
	sr_toggle.add_theme_font_size_override("font_size", 13)
	sr_toggle.add_theme_stylebox_override("normal", _pill_style(JADE if slow_on_s else Color("#4a3828"), GOLD))
	sr_toggle.add_theme_stylebox_override("hover", _pill_style((JADE if slow_on_s else Color("#4a3828")).lightened(0.08), GOLD_BRIGHT))
	sr_toggle.add_theme_color_override("font_color", Color("#fff8e4"))
	sr_toggle.pressed.connect(func() -> void: _invoke_cb("toggle_slow_roam"))
	hdr_bar.add_child(sr_toggle)

	var sr_rest := Button.new()
	sr_rest.name = "SlowRoamRestButton"
	sr_rest.disabled = locked_all
	sr_rest.text = "静养回神"
	sr_rest.custom_minimum_size = Vector2(78, 26)
	sr_rest.add_theme_font_size_override("font_size", 13)
	sr_rest.add_theme_stylebox_override("normal", _pill_style(Color("#2f5c4f"), GOLD_BRIGHT))
	sr_rest.add_theme_stylebox_override("hover", _pill_style(Color("#3b7363"), GOLD_BRIGHT))
	sr_rest.add_theme_color_override("font_color", Color("#fff8e4"))
	sr_rest.pressed.connect(func() -> void: _invoke_cb("slow_roam_rest"))
	hdr_bar.add_child(sr_rest)

	var scene_row := HBoxContainer.new()
	scene_row.name = "StrollSceneRow"
	scene_row.add_theme_constant_override("separation", 8)
	box.add_child(scene_row)

	for sc: Dictionary in StrollEncountersScript.STROLL_SCENES:
		var sid := str(sc["id"])
		var sname := str(sc["name"])
		var sched_txt := StrollEncountersScript.scene_schedule_text(sid, state_proxy, false)
		var hint := sched_txt
		var pending := StrollEncountersScript.count_pending_in_scene(sid, state_proxy, false)
		var q_pend := StrollEncountersScript.pending_quest_in_scene(sid, state_proxy, false)
		var tod_pend := StrollEncountersScript.pending_tod_encounter_in_scene(sid, state_proxy, false)
		if not q_pend.is_empty():
			hint = "支线：" + StrollEncountersScript._quest_title_for(str(q_pend.get("quest_id", ""))).replace("《", "").replace("》", "")
		elif not tod_pend.is_empty():
			hint = "天象：" + str(tod_pend.get("speaker", "")).replace("天象机缘 · ", "")

		var sc_btn := Button.new()
		sc_btn.name = "StrollSceneCard_" + sid
		sc_btn.disabled = locked_all
		sc_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sc_btn.custom_minimum_size = Vector2(0, 142)
		sc_btn.add_theme_stylebox_override("normal", _card_btn_style(not locked_all, pending > 0 or not q_pend.is_empty()))
		sc_btn.add_theme_stylebox_override("hover", _card_btn_style(true, true))
		sc_btn.add_theme_stylebox_override("disabled", _card_btn_style(false))
		sc_btn.pressed.connect(func() -> void: _invoke_cb("open_stroll_scene", [sid]))

		var cv := VBoxContainer.new()
		cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		cv.offset_left = 6
		cv.offset_right = -6
		cv.offset_top = 6
		cv.offset_bottom = -6
		cv.add_theme_constant_override("separation", 4)
		sc_btn.add_child(cv)

		var art_wrap := Control.new()
		art_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art_wrap.custom_minimum_size.y = 84
		art_wrap.clip_contents = true
		cv.add_child(art_wrap)

		var tex := TextureRect.new()
		tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tex.texture = StrollEncountersScript.scene_texture(sid)
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		art_wrap.add_child(tex)

		var badge := PanelContainer.new()
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.anchor_left = 1.0
		badge.anchor_right = 1.0
		badge.anchor_top = 0.0
		badge.offset_left = -64
		badge.offset_right = -4
		badge.offset_top = 4
		badge.offset_bottom = 24
		var is_quest_badge := not q_pend.is_empty()
		var is_tod_badge := not tod_pend.is_empty()
		badge.add_theme_stylebox_override("panel", _pill_style(Color("#3f5932") if is_tod_badge else (CINNABAR if (pending > 0 or is_quest_badge) else JADE), GOLD_BRIGHT if (pending > 0 or is_quest_badge or is_tod_badge) else GOLD))
		var bl := Label.new()
		bl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bl.text = "天象·可遇" if is_tod_badge else (("支线·%d" % pending) if is_quest_badge else (("机缘×%d" % pending) if pending > 0 else "游历"))
		bl.add_theme_font_size_override("font_size", 12)
		bl.add_theme_color_override("font_color", Color("#fff8e4"))
		badge.add_child(bl)
		art_wrap.add_child(badge)

		var tv := VBoxContainer.new()
		tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tv.add_theme_constant_override("separation", 1)
		cv.add_child(tv)
		var nm_l := Label.new()
		nm_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		nm_l.text = sname
		nm_l.add_theme_font_size_override("font_size", 16)
		nm_l.add_theme_color_override("font_color", INK)
		tv.add_child(nm_l)
		var ht_l := Label.new()
		ht_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ht_l.text = hint
		ht_l.add_theme_font_size_override("font_size", 13)
		ht_l.add_theme_color_override("font_color", MUTED_INK)
		tv.add_child(ht_l)

		scene_row.add_child(sc_btn)

	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 6)
	box.add_child(top_bar)

	var rand_btn := Button.new()
	rand_btn.name = "StrollRandomEncounterButton"
	rand_btn.text = "★ 随心漫步偶遇（山中侠友）"
	rand_btn.disabled = locked_all
	rand_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rand_btn.custom_minimum_size.y = 32
	rand_btn.add_theme_font_size_override("font_size", 14)
	rand_btn.add_theme_stylebox_override("normal", _pill_style(JADE, GOLD))
	rand_btn.add_theme_stylebox_override("hover", _pill_style(JADE.lightened(0.08), GOLD_BRIGHT))
	rand_btn.add_theme_color_override("font_color", Color("#fff8e4"))
	rand_btn.pressed.connect(func() -> void: _invoke_cb("open_stroll_encounter", [""]))
	top_bar.add_child(rand_btn)

	var rem_ser := StrollEncountersScript.pending_serendipity_all(state_proxy, false).size()
	var ser_q_btn := Button.new()
	ser_q_btn.name = "StrollSerendipityQuickBtn"
	ser_q_btn.text = ("★ 寻踪偶遇(%d)" % rem_ser) if rem_ser > 0 else "★ 旧闻已尽"
	ser_q_btn.disabled = locked_all or rem_ser <= 0
	ser_q_btn.custom_minimum_size = Vector2(126, 32)
	ser_q_btn.add_theme_font_size_override("font_size", 13)
	ser_q_btn.add_theme_stylebox_override("normal", _pill_style(Color("#6b2b18"), GOLD_BRIGHT))
	ser_q_btn.add_theme_stylebox_override("hover", _pill_style(Color("#873720"), Color("#fff0a8")))
	ser_q_btn.add_theme_color_override("font_color", Color("#fff8e4"))
	ser_q_btn.pressed.connect(func() -> void: _invoke_cb("open_serendipity_seek"))
	top_bar.add_child(ser_q_btn)

	var mshop_btn := Button.new()
	mshop_btn.name = "StrollMarketShopQuickBtn"
	mshop_btn.disabled = locked_all
	mshop_btn.custom_minimum_size = Vector2(96, 32)
	mshop_btn.text = "茶市铺面"
	mshop_btn.add_theme_font_size_override("font_size", 13)
	mshop_btn.add_theme_stylebox_override("normal", _pill_style(Color("#4c3219"), GOLD))
	mshop_btn.add_theme_stylebox_override("hover", _pill_style(Color("#664422"), GOLD_BRIGHT))
	mshop_btn.add_theme_color_override("font_color", Color("#fff8e4"))
	mshop_btn.pressed.connect(func() -> void: _invoke_cb("open_shushan_shop"))
	top_bar.add_child(mshop_btn)

	var fshop_btn := Button.new()
	fshop_btn.name = "StrollFairShopQuickBtn"
	fshop_btn.disabled = locked_all
	fshop_btn.custom_minimum_size = Vector2(86, 32)
	fshop_btn.text = "云游宝铺"
	fshop_btn.add_theme_font_size_override("font_size", 13)
	fshop_btn.add_theme_stylebox_override("normal", _pill_style(Color("#5a2d1b"), GOLD_BRIGHT))
	fshop_btn.add_theme_stylebox_override("hover", _pill_style(Color("#753c25"), Color("#fff0a8")))
	fshop_btn.add_theme_color_override("font_color", Color("#fff8e4"))
	fshop_btn.pressed.connect(func() -> void: _invoke_cb("open_fair_shop"))
	top_bar.add_child(fshop_btn)

	var bond_map: Dictionary = {}
	for bp: Dictionary in StrollEncountersScript.get_companion_bond_progress(state_proxy, false):
		bond_map[str(bp["id"])] = bp

	for cm: Array in [
		["tinglan", "沈听岚", "affinity_tinglan"],
		["xiaotang", "唐小棠", "affinity_xiaotang"],
		["yunzhou", "顾云舟", "affinity_yunzhou"],
	]:
		var cid := str(cm[0])
		var cname := str(cm[1])
		var aff := int(st.get(str(cm[2]), 20))
		var boosted := bool(fl.get("stroll_combo_" + cid, false))
		var b_info: Dictionary = bond_map.get(cid, {})
		var bond_ready := bool(b_info.get("ready", false))
		var cb := Button.new()
		cb.name = "StrollCompChip_" + cid
		cb.disabled = locked_all
		cb.custom_minimum_size = Vector2(154, 32)
		var tag_s := " ★可赴约" if bond_ready else (" ★合击" if boosted else " · 寻访")
		cb.text = "%s %d%s" % [cname, aff, tag_s]
		cb.add_theme_font_size_override("font_size", 13)
		cb.add_theme_stylebox_override("normal", _pill_style(Color("#f7dfd8") if bond_ready else (Color("#e8efe8") if boosted else Color("#ebe0c9")), CINNABAR if bond_ready else (JADE if boosted else Color("#b89d6b"))))
		cb.add_theme_stylebox_override("hover", _pill_style(Color("#f6eedb"), GOLD))
		cb.add_theme_color_override("font_color", INK)
		if bond_ready:
			var b_sid := str(b_info.get("next_scene_id", ""))
			var b_eid := str(b_info.get("next_enc_id", ""))
			cb.pressed.connect(func() -> void: _invoke_cb("open_stroll_quest", [b_sid, b_eid]))
		else:
			cb.pressed.connect(func() -> void: _invoke_cb("open_stroll_encounter", [cid]))
		top_bar.add_child(cb)

	var row := HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 8)
	row.add_theme_constant_override("v_separation", 4)
	box.add_child(row)
	row.add_child(_lbl("今日山门见闻：", 14, JADE))
	for e: Dictionary in (params.get("encounter_preview", []) as Array):
		var chip := PanelContainer.new()
		chip.add_theme_stylebox_override("panel", _pill_style(Color("#ebe0c9"), Color("#b89d6b")))
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 5)
		chip.add_child(h)
		var tp := str(e.get("tex", ""))
		if not tp.is_empty() and ResourceLoader.exists(tp):
			var tr := TextureRect.new()
			tr.texture = load(tp) as Texture2D
			tr.custom_minimum_size = Vector2(22, 22)
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			h.add_child(tr)
		h.add_child(_lbl("%s（%s）" % [str(e.get("who", "")), str(e.get("where", ""))], 13, INK))
		row.add_child(chip)


func _populate_arts_box(cbox: VBoxContainer, locked_all: bool) -> void:
	cbox.add_child(_lbl("每次研习消耗 15 精力 · 胜出得 30 钱文并永久强化实战！", 15, MUTED_INK, true))
	var arts := GridContainer.new()
	arts.name = "ArtsMinigameRow"
	arts.columns = 3
	arts.add_theme_constant_override("h_separation", 8)
	arts.add_theme_constant_override("v_separation", 8)
	cbox.add_child(arts)
	var flags := _flags()
	for a: Array in [
		["herb", "辨药", "胜得回春草露"],
		["tea", "点茶", "胜得心情与清心露"],
		["sword", "拆招", "胜得理解与感悟"],
		["forge", "炼剑", "开锋剑招攻击 +1/+2"],
		["calligraphy", "书画", "初真气 +10 · 背袭 +10%"],
		["fishing", "捕鲤", "气血上限 +6/+12"],
	]:
		var key := str(a[0])
		var done := bool(flags.get("art_%s_done" % key, false))
		var won := bool(flags.get("art_%s_won" % key, false))
		var master := bool(flags.get("art_%s_master" % key, false))
		var status := "已精通" if master else ("可再精进" if won else ("已试炼" if done else "精力 15"))
		var locked_art := master or (done and not won) or locked_all
		var ab := Button.new()
		ab.name = "ArtMinigame_" + key
		ab.text = "%s（%s）\n%s" % [str(a[1]), status, str(a[2])]
		ab.disabled = locked_art
		ab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ab.custom_minimum_size.y = 58
		ab.add_theme_font_size_override("font_size", 14)
		ab.add_theme_stylebox_override("normal", _card_btn_style(not locked_art))
		ab.add_theme_stylebox_override("hover", _card_btn_style(true, true))
		ab.add_theme_stylebox_override("disabled", _card_btn_style(false))
		ab.add_theme_color_override("font_color", INK)
		ab.pressed.connect(func() -> void: _invoke_cb("open_minigame", [key]))
		arts.add_child(ab)

	var inv_strip := PanelContainer.new()
	inv_strip.name = "CraftInventoryStrip"
	inv_strip.add_theme_stylebox_override("panel", _pill_style(Color("#ede3cf"), Color("#b89d6b")))
	cbox.add_child(inv_strip)
	var inv_v := VBoxContainer.new()
	inv_v.add_theme_constant_override("separation", 3)
	inv_strip.add_child(inv_v)
	inv_v.add_child(_lbl("◆ 技艺所得与行囊（炼剑/书画入剑心 [K] · 金鲤/茶礼可设席或卖茶市）", 13, JADE))
	var inv_grid := GridContainer.new()
	inv_grid.columns = 3
	inv_grid.add_theme_constant_override("h_separation", 8)
	inv_grid.add_theme_constant_override("v_separation", 2)
	inv_v.add_child(inv_grid)
	for citem: Dictionary in Chapter1BuildSystem.craft_inventory_summary(flags):
		var held := bool(citem.get("held", false))
		inv_grid.add_child(_lbl("%s %s（%s）" % ["★" if held else "·", str(citem["name"]), str(citem["tag"])], 13, JADE if held else MUTED_INK))


func _populate_journal_box(cbox: VBoxContainer, params: Dictionary) -> void:
	var rules: Dictionary = _pack.get("rules", {}) as Dictionary
	var goals: Array = rules.get("goals", []) as Array
	var st := _stats()
	var fl := _flags()
	var locked_all := bool(params.get("input_locked", false))
	var state_proxy := {"stats": st, "flags": fl, "slot": int(_state.get("slot", _state.get("slot_index", 0)))}

	var hdr_j := HBoxContainer.new()
	hdr_j.add_theme_constant_override("separation", 8)
	cbox.add_child(hdr_j)
	var j_tit := _lbl("◆ 蜀山支线录（九条长线机缘 · 含宿敌线与天书心法）", 17, CINNABAR)
	j_tit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_j.add_child(j_tit)
	var end_btn := Button.new()
	end_btn.name = "OpenEndingGalleryBtn"
	end_btn.disabled = locked_all
	end_btn.text = "★ 下山前夜 · 结局画卷"
	end_btn.custom_minimum_size = Vector2(158, 28)
	end_btn.add_theme_font_size_override("font_size", 13)
	end_btn.add_theme_stylebox_override("normal", _pill_style(Color("#6b441b"), GOLD_BRIGHT))
	end_btn.add_theme_stylebox_override("hover", _pill_style(Color("#8a5824"), Color("#fff0a8")))
	end_btn.add_theme_color_override("font_color", Color("#fff8e4"))
	end_btn.pressed.connect(func() -> void:
		WuxiaUiSfx.play(self, "page_turn", -6.0)
		_invoke_cb("open_ending_gallery")
	)
	hdr_j.add_child(end_btn)
	var done_d := 0
	for dp: Dictionary in StrollEncountersScript.get_dispatch_progress(state_proxy, false):
		if bool(dp.get("completed", false)):
			done_d += 1
	var open_disp := Button.new()
	open_disp.name = "OpenDispatchFromJournalBtn"
	open_disp.disabled = locked_all
	open_disp.text = "查看江湖传书（%d/6）" % done_d
	open_disp.custom_minimum_size = Vector2(146, 28)
	open_disp.add_theme_font_size_override("font_size", 13)
	open_disp.add_theme_stylebox_override("normal", _pill_style(Color("#2b4b63"), GOLD))
	open_disp.add_theme_stylebox_override("hover", _pill_style(Color("#38607e"), GOLD_BRIGHT))
	open_disp.add_theme_color_override("font_color", Color("#fff8e4"))
	open_disp.pressed.connect(func() -> void: _open_popover("dispatch"))
	hdr_j.add_child(open_disp)
	cbox.add_child(HSeparator.new())
	var dc_bonuses := _profile.get("dual_city_bonuses", []) as Array
	var dc_title := "◆ 双城行旅追踪（2D 成都城 · 杭州城）"
	if not dc_bonuses.is_empty():
		dc_title += " ｜ 实战加成：" + " / ".join(dc_bonuses)
	cbox.add_child(_lbl(dc_title, 17, Color("#245261"), true))
	var city_box := VBoxContainer.new()
	city_box.name = "DualCityQuestBox"
	city_box.add_theme_constant_override("separation", 5)
	cbox.add_child(city_box)
	var cd_shop_cnt := (1 if bool(fl.get("shop_cd_herb_bought", false)) else 0) + (1 if bool(fl.get("shop_cd_tassel_bought", false)) else 0) + (1 if bool(fl.get("shop_cd_mengding_bought", false)) else 0)
	var hz_shop_cnt := (1 if bool(fl.get("shop_hz_manual_bought", false)) else 0) + (1 if bool(fl.get("shop_hz_longjing_bought", false)) else 0) + (1 if bool(fl.get("shop_hz_ink_bought", false)) else 0)
	var cd_sum := ChengduBashuViewsScript.chengdu_quest_summary(fl, {}, {}, {})
	var hz_sum := WestLakeTenViewsScript.hangzhou_quest_summary(fl, {}, {}, {})
	for dc: Array in [
		[
			"chengdu", "锦官成都城（五幕主线 · 巴蜀十景）", "启程成都",
			"主线 %d/5 · 支线 %d/11 · 十景 %d/10 · 铺面 %d/3" % [
				int(cd_sum.get("main_cleared", 0)),
				int(cd_sum.get("side_cleared", 0)),
				int(cd_sum.get("both_done", 0)),
				cd_shop_cnt,
			],
			bool(fl.get("chengdu_escort_won", false)),
			"成都总志",
		],
		[
			"hangzhou", "临安杭州城（五幕主线 · 西湖十景）", "启程杭州",
			"主线 %d/5 · 支线 %d/11 · 十景 %d/10 · 铺面 %d/3" % [
				int(hz_sum.get("main_cleared", 0)),
				int(hz_sum.get("side_cleared", 0)),
				int(hz_sum.get("both_done", 0)),
				hz_shop_cnt,
			],
			bool(fl.get("hangzhou_trial_won", false)),
			"杭州总志",
		],
	]:
		var dc_id := str(dc[0])
		var dc_won := bool(dc[4])
		var dc_card := PanelContainer.new()
		dc_card.name = "DualCityCard_" + dc_id
		dc_card.mouse_filter = Control.MOUSE_FILTER_PASS
		dc_card.add_theme_stylebox_override("panel", _card_btn_style(true, dc_won))
		city_box.add_child(dc_card)
		var drow := HBoxContainer.new()
		drow.add_theme_constant_override("separation", 6)
		dc_card.add_child(drow)
		var dinfo := VBoxContainer.new()
		dinfo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		dinfo.add_theme_constant_override("separation", 1)
		drow.add_child(dinfo)
		dinfo.add_child(_lbl(str(dc[1]), 14, JADE if dc_won else INK))
		dinfo.add_child(_lbl(str(dc[3]), 13, MUTED_INK))
		var cbtn := Button.new()
		cbtn.name = "DualCityChronicleBtn_" + dc_id
		cbtn.disabled = locked_all
		cbtn.text = str(dc[5])
		cbtn.custom_minimum_size = Vector2(72, 32)
		cbtn.add_theme_font_size_override("font_size", 13)
		cbtn.add_theme_stylebox_override("normal", _pill_style(Color("#7c271c"), GOLD))
		cbtn.add_theme_stylebox_override("hover", _pill_style(Color("#993426"), GOLD_BRIGHT))
		cbtn.add_theme_color_override("font_color", Color("#fff8e4"))
		cbtn.pressed.connect(func() -> void: _invoke_cb("open_city_chronicle", [dc_id, "main"]))
		drow.add_child(cbtn)
		var dbtn := Button.new()
		dbtn.name = "DualCityGoBtn_" + dc_id
		dbtn.disabled = locked_all
		dbtn.text = str(dc[2])
		dbtn.custom_minimum_size = Vector2(74, 32)
		dbtn.add_theme_font_size_override("font_size", 13)
		dbtn.add_theme_stylebox_override("normal", _pill_style(Color("#245261"), GOLD))
		dbtn.add_theme_stylebox_override("hover", _pill_style(Color("#306b7e"), GOLD_BRIGHT))
		dbtn.add_theme_color_override("font_color", Color("#fff8e4"))
		dbtn.pressed.connect(func() -> void: _invoke_cb("open_city", [dc_id]))
		drow.add_child(dbtn)

	cbox.add_child(HSeparator.new())
	var sq_box := VBoxContainer.new()
	sq_box.name = "SideQuestLogBox"
	sq_box.add_theme_constant_override("separation", 6)
	cbox.add_child(sq_box)
	for qp: Dictionary in StrollEncountersScript.get_side_quest_progress(state_proxy, false):
		var qid := str(qp["id"])
		var done := bool(qp["completed"])
		var act := bool(qp["active"])
		var card := PanelContainer.new()
		card.name = "SideQuestCard_" + qid
		card.mouse_filter = Control.MOUSE_FILTER_PASS
		card.add_theme_stylebox_override("panel", _card_btn_style(true, done or act))
		sq_box.add_child(card)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		card.add_child(row)
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_constant_override("separation", 2)
		row.add_child(info)
		var stage_tag := "★ 3/3 已圆满" if done else ("%d/3 进行中" % int(qp["done_steps"]) if act else "0/3 未启")
		info.add_child(_lbl("%s  [%s]  ·  奖：%s" % [str(qp["title"]), stage_tag, str(qp["reward_text"])], 15, JADE if done else (CINNABAR if act else INK)))
		if not done:
			info.add_child(_lbl("下一步：%s — %s" % [str(qp["next_scene_name"]), str(qp["next_clue"])], 13, MUTED_INK, true))
			var go_b := Button.new()
			go_b.name = "QuestGoBtn_" + qid
			go_b.disabled = locked_all
			go_b.text = "前往"
			go_b.custom_minimum_size = Vector2(68, 34)
			go_b.add_theme_font_size_override("font_size", 14)
			go_b.add_theme_stylebox_override("normal", _pill_style(JADE, GOLD))
			go_b.add_theme_stylebox_override("hover", _pill_style(JADE.lightened(0.08), GOLD_BRIGHT))
			go_b.add_theme_color_override("font_color", Color("#fff8e4"))
			var go_sid := str(qp["next_scene_id"])
			var go_eid := str(qp["next_enc_id"])
			go_b.pressed.connect(func() -> void: _invoke_cb("open_stroll_quest", [go_sid, go_eid]))
			row.add_child(go_b)

	cbox.add_child(HSeparator.new())
	cbox.add_child(_lbl("◆ 同门情义阶梯（40 / 60 / 80 三阶 · 赴约解锁被动与合击）", 17, JADE))
	var bond_box := VBoxContainer.new()
	bond_box.name = "CompanionBondBox"
	bond_box.add_theme_constant_override("separation", 5)
	cbox.add_child(bond_box)
	for bp: Dictionary in StrollEncountersScript.get_companion_bond_progress(state_proxy, false):
		var cid := str(bp["id"])
		var ready := bool(bp["ready"])
		var b_done := bool(bp["completed"])
		var card := PanelContainer.new()
		card.name = "CompanionBondCard_" + cid
		card.mouse_filter = Control.MOUSE_FILTER_PASS
		card.add_theme_stylebox_override("panel", _card_btn_style(true, ready or b_done))
		bond_box.add_child(card)
		var brow := HBoxContainer.new()
		brow.add_theme_constant_override("separation", 8)
		card.add_child(brow)
		var binfo := VBoxContainer.new()
		binfo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		binfo.add_theme_constant_override("separation", 1)
		brow.add_child(binfo)
		var badges: Array[String] = []
		for t: Dictionary in (bp["tiers"] as Array):
			badges.append("%d%s" % [int(t["threshold"]), "✓" if bool(t["done"]) else ("!" if bool(t["unlocked"]) else "·")])
		var head_t := "%s（情义 %d · %s）" % [str(bp["name"]), int(bp["affinity"]), " / ".join(badges)]
		binfo.add_child(_lbl(head_t, 14, JADE if b_done else (CINNABAR if ready else INK)))
		if b_done:
			binfo.add_child(_lbl("★ 三阶情义已全部圆满", 13, JADE))
		else:
			var sub_t := "下阶 %s（需 %d）：%s · 往%s" % [str(bp["next_title"]), int(bp["next_threshold"]), str(bp["next_reward"]), str(bp["next_scene_name"])]
			binfo.add_child(_lbl(sub_t, 13, MUTED_INK, true))
		if ready:
			var bg := Button.new()
			bg.name = "BondGoBtn_" + cid
			bg.disabled = locked_all
			bg.text = "赴约"
			bg.custom_minimum_size = Vector2(68, 32)
			bg.add_theme_font_size_override("font_size", 14)
			bg.add_theme_stylebox_override("normal", _pill_style(CINNABAR, GOLD_BRIGHT))
			bg.add_theme_stylebox_override("hover", _pill_style(CINNABAR.lightened(0.1), GOLD_BRIGHT))
			bg.add_theme_color_override("font_color", Color("#fff8e4"))
			var go_bsid := str(bp["next_scene_id"])
			var go_beid := str(bp["next_enc_id"])
			bg.pressed.connect(func() -> void: _invoke_cb("open_stroll_quest", [go_bsid, go_beid]))
			brow.add_child(bg)

	cbox.add_child(HSeparator.new())
	cbox.add_child(_lbl("◆ 师门功课", 17, JADE))
	for raw_g: Variant in goals:
		if not (raw_g is Dictionary):
			continue
		var g := raw_g as Dictionary
		var done := bool(fl.get(str(g.get("completion_flag", "")), false))
		var cur := int(st.get(str(g.get("stat", "")), 0))
		var tgt := int(g.get("target", 0))
		cbox.add_child(_lbl("  %s %s（%s）" % [
			"★" if done else "·",
			str(g.get("label", "修行")),
			"已达成" if done else "%d / %d" % [cur, tgt],
		], 13, JADE if done else INK, true))

	cbox.add_child(HSeparator.new())
	cbox.add_child(_lbl("◆ 最近行旅札记", 17, CINNABAR))
	var journal: Array = params.get("journal_lines", []) as Array
	if journal.is_empty():
		cbox.add_child(_lbl("落笔处仍是空白。", 15, MUTED_INK))
	else:
		for line_s: String in journal:
			cbox.add_child(_lbl("  · " + line_s, 14, INK, true))


func _populate_dispatch_box(cbox: VBoxContainer, params: Dictionary) -> void:
	var st := _stats()
	var fl := _flags()
	var locked_all := bool(params.get("input_locked", false))
	var state_proxy := {"stats": st, "flags": fl, "slot": int(_state.get("slot", _state.get("slot_index", 0)))}

	cbox.add_child(_lbl("◆ 山门江湖传书（6 封山门与茶市委托 · 不耗天数随时接单）", 17, Color("#2b4b63")))
	var d_box := VBoxContainer.new()
	d_box.name = "DispatchLogBox"
	d_box.add_theme_constant_override("separation", 6)
	cbox.add_child(d_box)
	for dp: Dictionary in StrollEncountersScript.get_dispatch_progress(state_proxy, false):
		var did := str(dp["id"])
		var done := bool(dp["completed"])
		var card := PanelContainer.new()
		card.name = "DispatchCard_" + did
		card.add_theme_stylebox_override("panel", _card_btn_style(true, not done))
		d_box.add_child(card)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		card.add_child(row)
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_constant_override("separation", 2)
		row.add_child(info)
		info.add_child(_lbl("%s  [%s]  ·  %s" % [str(dp["title"]), "★ 已结案" if done else str(dp["scene_name"]), str(dp["reward_text"])], 15, JADE if done else INK))
		info.add_child(_lbl(str(dp["summary"]), 13, MUTED_INK, true))
		if not done:
			var db := Button.new()
			db.name = "DispatchGoBtn_" + did
			db.disabled = locked_all
			db.text = "接单"
			db.custom_minimum_size = Vector2(68, 34)
			db.add_theme_font_size_override("font_size", 14)
			db.add_theme_stylebox_override("normal", _pill_style(Color("#2b4b63"), GOLD))
			db.add_theme_stylebox_override("hover", _pill_style(Color("#38607e"), GOLD_BRIGHT))
			db.add_theme_color_override("font_color", Color("#fff8e4"))
			var go_dsid := str(dp["scene_id"])
			var go_deid := did
			db.pressed.connect(func() -> void: _invoke_cb("open_stroll_quest", [go_dsid, go_deid]))
			row.add_child(db)


## Layer 2: Central Painter's Easel during `result` / `performing` (or sleek Travel Banner for scene moves)
func _build_training_easel(phase: String) -> void:
	var receipt: Dictionary = _state.get("last_result", {}) as Dictionary
	var aid := str(receipt.get("action_id", ""))
	var alabel := str(receipt.get("action_label", "修行"))
	var msg := str(receipt.get("message", "这一刻已记入行旅。"))

	var deltas: Array[String] = []
	var st := _stats()
	if not _prev_stats.is_empty():
		for pair: Array in [
			["sword", "剑术"], ["cultivation", "修为"], ["understanding", "理解"],
			["mood", "心情"], ["energy", "精力"], ["silver", "钱文"],
			["affinity_tinglan", "听岚情义"], ["affinity_xiaotang", "小棠情义"], ["affinity_yunzhou", "云舟情义"],
		]:
			var k := str(pair[0])
			var d := int(st.get(k, 0)) - int(_prev_stats.get(k, int(st.get(k, 0))))
			if d != 0:
				deltas.append("%s %s%d" % [str(pair[1]), "+" if d > 0 else "", d])

	if phase == "result" and aid in TRAVEL_ACTION_IDS:
		var tb := PanelContainer.new()
		tb.name = "XiakeTravelBanner"
		tb.anchor_left = 0.5
		tb.anchor_right = 0.5
		tb.anchor_top = 1.0
		tb.anchor_bottom = 1.0
		tb.offset_left = -310
		tb.offset_right = 310
		tb.offset_top = -(BOTTOM_SCROLL_H + 98)
		tb.offset_bottom = -(BOTTOM_SCROLL_H + 12)
		tb.z_index = 26
		tb.add_theme_stylebox_override("panel", _pill_style(Color(0.96, 0.92, 0.84, 0.96), GOLD))
		add_child(tb)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		tb.add_child(row)

		var txt_v := VBoxContainer.new()
		txt_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		txt_v.add_theme_constant_override("separation", 2)
		row.add_child(txt_v)
		var scene_title := str({"courtyard": "听雨廊", "back_mountain": "后山练剑坪", "mountain_gate": "蜀山山门", "shanxia_town": "清溪集镇"}.get(str(_state.get("scene", "")), alabel))
		txt_v.add_child(_lbl("◆ 踏入 · %s" % scene_title, 17, JADE))
		txt_v.add_child(_lbl(msg, 15, INK, true))

		var cont := Button.new()
		cont.name = "ResultContinueButton"
		cont.text = "继续游历"
		cont.custom_minimum_size = Vector2(118, 36)
		cont.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		cont.add_theme_font_size_override("font_size", 16)
		cont.add_theme_stylebox_override("normal", _pill_style(JADE, GOLD))
		cont.add_theme_stylebox_override("hover", _pill_style(JADE.lightened(0.1), GOLD_BRIGHT))
		cont.add_theme_color_override("font_color", Color("#fff9eb"))
		cont.pressed.connect(func() -> void: _invoke_cb("acknowledge_result"))
		row.add_child(cont)
		return

	var easel := _WoodenEaselFrame.new()
	easel.name = "XiakeTrainingEasel"
	easel.anchor_left = 0.5
	easel.anchor_right = 0.5
	easel.anchor_top = 0.5
	easel.anchor_bottom = 0.5
	easel.offset_left = -255
	easel.offset_right = 255
	easel.offset_top = -250
	easel.offset_bottom = 148
	easel.z_index = 25
	add_child(easel)

	var inner := MarginContainer.new()
	_bottom_scroll_inner = inner
	inner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inner.add_theme_constant_override("margin_left", 28)
	inner.add_theme_constant_override("margin_right", 28)
	inner.add_theme_constant_override("margin_top", 26)
	inner.add_theme_constant_override("margin_bottom", 32)
	easel.add_child(inner)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	inner.add_child(v)

	# Animated Canvas Viewport
	var anim := _EaselActivityActor.new()
	anim.name = "EaselActivityActor"
	anim.size_flags_vertical = Control.SIZE_EXPAND_FILL
	anim.action_id = aid
	anim.action_label = alabel
	anim.deltas = deltas
	v.add_child(anim)

	if not deltas.is_empty():
		var dlbl := _lbl("  ".join(deltas), 16, CINNABAR, true)
		dlbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(dlbl)

	if phase == "result" and bool(_flags().get("journey_mode", false)) and aid in ["pine_wind", "rising_peak"]:
		var record := Chapter1BuildSystem.trial_practice_summary(_state, aid)
		var practice := _lbl(record, 16, JADE, true)
		practice.name = "TrialPracticeSummary"
		practice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(practice)
	var mlbl := _lbl(msg if phase == "result" else "正在演练身法招式……", 16, INK, true)
	mlbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(mlbl)

	if phase == "result":
		var cont := Button.new()
		cont.name = "ResultContinueButton"
		cont.text = "收下回报，继续修行"
		cont.custom_minimum_size = Vector2(210, 36)
		cont.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		cont.add_theme_font_size_override("font_size", 16)
		cont.add_theme_stylebox_override("normal", _pill_style(JADE, GOLD))
		cont.add_theme_stylebox_override("hover", _pill_style(JADE.lightened(0.1), GOLD_BRIGHT))
		cont.add_theme_color_override("font_color", Color("#fff9eb"))
		cont.pressed.connect(func() -> void: _invoke_cb("acknowledge_result"))
		v.add_child(cont)

	if DisplayServer.get_name() != "headless":
		var reveal := _EaselInkBleedRevealOverlay.new()
		reveal.name = "EaselInkBleedRevealOverlay"
		reveal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		reveal.mouse_filter = Control.MOUSE_FILTER_IGNORE
		reveal.z_index = 4
		easel.add_child(reveal)


func _attach_ready_stage_actor_expressions(scene_surface: Control) -> void:
	var st := _stats()
	var fl := _flags()
	var last_aid := str((_state.get("last_result", {}) as Dictionary).get("action_id", ""))
	var hero_mood := XiakeCharacterActor.infer_hero_cultivation_mood(st, fl, last_aid)
	var state_proxy := {"stats": st, "flags": fl, "slot": int(_state.get("slot", _state.get("slot_index", 0)))}
	var tod_id := StrollEncountersScript.active_tod_id(state_proxy, false)
	for ch: Node in scene_surface.get_children():
		if not (ch is TextureRect):
			continue
		var sn := str(ch.name)
		if not sn.begins_with("ActorPortrait_"):
			continue
		var suffix := sn.trim_prefix("ActorPortrait_")
		var hover_btn := scene_surface.get_node_or_null("ActorButton_" + suffix) as Button
		var cid := XiakeCharacterActor.normalize_char_id(suffix)
		var expr := "neutral"
		var emote := "none"
		var whisper := ""
		match cid:
			"jiang":
				expr = str(hero_mood.get("expr", "neutral"))
				emote = str(hero_mood.get("emote", "none"))
			"mentor":
				whisper = "砚秋，今日剑意可曾沉心？"
				if bool(fl.get("morning_lesson_done", false)):
					expr = "happy"
					emote = "music"
			"tinglan":
				whisper = "听雨廊风斜，你步法稳多了。"
				var aff_t := int(st.get("affinity_tinglan", 0))
				if aff_t >= 60:
					expr = "shy"
					emote = "heart"
				elif aff_t >= 30:
					expr = "happy"
					emote = "sparkle"
			"xiaotang":
				whisper = "师兄若累了，就喝口青松露吧！"
				expr = "happy"
				emote = "music" if int(st.get("affinity_xiaotang", 0)) >= 40 else "none"
			"yunzhou":
				whisper = "山门静下来时，棋谱最易看穿。"
				expr = "serious" if int(st.get("understanding", 0)) >= 8 else "happy"
				emote = "sparkle" if int(st.get("affinity_yunzhou", 0)) >= 40 else "none"
			"guantao":
				whisper = "出剑莫图快，先稳住下盘！"
				expr = "happy" if int(st.get("sword", 0)) >= 6 else "serious"
		var scene_now := str(_state.get("scene", "tingyu_corridor"))
		var weather_now := SeasonalWeather.season_for_state(_state)
		var anim := XiakeCharacterActor.attach_stage_animator(ch as TextureRect, cid, expr, emote, hover_btn, whisper, scene_now, tod_id, weather_now)
		if cid == "jiang" and anim != null:
			XiakeCharacterActor.attach_hero_poke_hotspot(ch as TextureRect, anim, st, tod_id)

	var weather_fg := SeasonalWeather.season_for_state(_state)
	var s_spec := XiakeCharacterActor.veranda_season_spec(weather_fg)
	var fg := scene_surface.get_node_or_null("SceneForeground") as CanvasItem
	if fg != null and is_instance_valid(fg):
		var dtint: Color = s_spec.get("desk_tint", Color("#5A5346")) as Color
		fg.self_modulate = Color.WHITE.lerp(dtint.lightened(0.42), 0.18)
		var existing_ao := scene_surface.get_node_or_null("DeskContactAO")
		if existing_ao != null:
			existing_ao.queue_free()
		var sc_col: Color = s_spec.get("shadow", Color("#4B6663")) as Color
		var ao_veil := XiakeCharacterActor.create_smooth_mist_veil(sc_col * Color(0.42, 0.42, 0.42, 1.0), 0.34, "DeskContactAO")
		ao_veil.anchor_left = 0.0
		ao_veil.anchor_right = 1.0
		ao_veil.anchor_top = 0.68
		ao_veil.anchor_bottom = 0.88
		ao_veil.offset_left = 0
		ao_veil.offset_right = 0
		ao_veil.offset_top = 0
		ao_veil.offset_bottom = 0
		scene_surface.add_child(ao_veil)
		scene_surface.move_child(ao_veil, fg.get_index())


## Layer 3: Full-Screen Event Theater during `phase == "event"`
func _build_event_theater() -> void:
	var theater := Control.new()
	theater.name = "XiakeEventTheater"
	theater.anchor_left = 0.0
	theater.anchor_right = 1.0
	theater.anchor_top = 0.0
	theater.anchor_bottom = 1.0
	theater.offset_bottom = -BOTTOM_SCROLL_H
	theater.mouse_filter = Control.MOUSE_FILTER_PASS
	theater.z_index = 25
	add_child(theater)

	var speaker_id := str(_event_view.get("speaker", ""))
	var speaker_name := str(_event_view.get("speaker_name", ""))
	var npc_tex := _resolve_npc_texture(speaker_id, speaker_name)
	var npc_cid := XiakeCharacterActor.normalize_char_id(speaker_id, speaker_name)
	var jiang_speaking := speaker_id in ["jiang", "player_yanqiu", "yanqiu"] or "江砚秋" in speaker_name or npc_tex == null

	var txt_ev := str(_event_view.get("text", ""))
	var ev_emos := XiakeCharacterActor.infer_dialogue_expressions(speaker_id, speaker_name, txt_ev, jiang_speaking)
	var hero_expr_open := str(ev_emos.get("hero_expr", "neutral"))
	var hero_emote_open := str(ev_emos.get("hero_emote", "none"))
	var npc_expr_open := str(ev_emos.get("npc_expr", "neutral"))
	var npc_emote_open := str(ev_emos.get("npc_emote", "none"))

	var ev_scene_id := str(_state.get("scene", "tingyu_corridor"))
	var ev_state_proxy := {"stats": _stats(), "flags": _flags(), "slot": int(_state.get("slot", _state.get("slot_index", 0)))}
	var ev_tod_id := StrollEncountersScript.active_tod_id(ev_state_proxy, false)
	var ev_weather_id := SeasonalWeather.season_for_state(_state)
	var node_type := str(_event_view.get("type", "say"))
	var dock_h := 214.0 if node_type == "choice" else 172.0

	# Depth-of-field bokeh blur on painted backdrop so dialogue close-ups separate cleanly from background
	var dof_backdrop := XiakeCharacterActor.create_theater_dof_backdrop(ev_scene_id, ev_tod_id, ev_weather_id)
	theater.add_child(dof_backdrop)

	# Left foreground hero: Jiang Yanqiu (knee-up close-up sinking naturally behind Song-paper dialogue scroll)
	var left_actor := XiakeCharacterActor.new()
	left_actor.name = "LiveDialoguePortraitCard" if jiang_speaking else "TheaterLeftHero"
	left_actor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left_actor.anchor_left = 0.06
	left_actor.anchor_right = 0.38
	left_actor.anchor_top = 0.0
	left_actor.anchor_bottom = 1.0
	left_actor.offset_top = 48.0
	left_actor.offset_bottom = -(dock_h + 6.0)
	left_actor.configure("jiang", TEX_JIANG_STAND, true)
	left_actor.set_framing_mode("bust_closeup")
	left_actor.set_environment_lighting(ev_scene_id, ev_tod_id, ev_weather_id)
	left_actor.set_speaking(jiang_speaking)
	left_actor.set_expression(hero_expr_open, hero_emote_open, true)
	theater.add_child(left_actor)

	# Right foreground actor: NPC (knee-up close-up sinking naturally behind Song-paper dialogue scroll)
	var right_actor: XiakeCharacterActor = null
	if npc_tex != null:
		right_actor = XiakeCharacterActor.new()
		right_actor.name = "TheaterRightNpc" if jiang_speaking else "LiveDialoguePortraitCard"
		right_actor.mouse_filter = Control.MOUSE_FILTER_IGNORE
		right_actor.anchor_left = 0.62
		right_actor.anchor_right = 0.94
		right_actor.anchor_top = 0.0
		right_actor.anchor_bottom = 1.0
		right_actor.offset_top = 48.0
		right_actor.offset_bottom = -(dock_h + 6.0)
		right_actor.configure(npc_cid, npc_tex, false)
		right_actor.set_framing_mode("bust_closeup")
		right_actor.set_environment_lighting(ev_scene_id, ev_tod_id, ev_weather_id)
		right_actor.set_speaking(not jiang_speaking)
		right_actor.set_expression(npc_expr_open, npc_emote_open, true)
		theater.add_child(right_actor)
	var active_em := hero_emote_open if jiang_speaking else npc_emote_open
	if not active_em.is_empty() and active_em != "none":
		WuxiaUiSfx.play_for_emote(self, active_em, -8.5)

	# Smooth gradient foreground mist + drifting seasonal particles in front of close-up speakers (depth sandwich)
	var mist_prof := XiakeCharacterActor.environment_profile(ev_scene_id, ev_tod_id, ev_weather_id)
	var mist_col := mist_prof.get("mist_color", Color(0.82, 0.85, 0.88)) as Color
	var fg_mist := XiakeCharacterActor.create_smooth_mist_veil(mist_col, 0.28, "TheaterForegroundMist")
	fg_mist.anchor_left = 0.0
	fg_mist.anchor_right = 1.0
	fg_mist.anchor_top = 1.0
	fg_mist.anchor_bottom = 1.0
	fg_mist.offset_top = -(dock_h + 96.0)
	fg_mist.offset_bottom = -(dock_h - 10.0)
	theater.add_child(fg_mist)

	var fg_weather := SeasonalWeather.new()
	fg_weather.name = "TheaterForegroundWeather"
	fg_weather.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fg_weather.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fg_weather.configure(ev_weather_id, 0.55, false)
	theater.add_child(fg_weather)

	# Bottom compact Song-paper scroll cleanly beneath the actors
	var bubble := _ComicSpeechBubble.new()
	bubble.name = "XiakeSpeechBubble"
	bubble.tail_side = "left" if jiang_speaking else "right"
	bubble.anchor_left = 0.0
	bubble.anchor_right = 1.0
	bubble.anchor_top = 1.0
	bubble.anchor_bottom = 1.0
	bubble.offset_left = 48.0
	bubble.offset_right = -48.0
	bubble.offset_top = -(dock_h + 10.0)
	bubble.offset_bottom = -8.0
	theater.add_child(bubble)

	var bv := VBoxContainer.new()
	bv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bm := MarginContainer.new()
	bm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bm.add_theme_constant_override("margin_left", 28)
	bm.add_theme_constant_override("margin_right", 28)
	bm.add_theme_constant_override("margin_top", 26)
	bm.add_theme_constant_override("margin_bottom", 14)
	bm.add_child(bv)
	bv.add_theme_constant_override("separation", 6)
	bubble.add_child(bm)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8)
	bv.add_child(hdr)
	var sp_pill := PanelContainer.new()
	sp_pill.add_theme_stylebox_override("panel", _pill_style(CINNABAR if not jiang_speaking else JADE, GOLD))
	sp_pill.add_child(_lbl(speaker_name if not speaker_name.is_empty() else "江砚秋", 16, Color("#fff8e6")))
	hdr.add_child(sp_pill)
	hdr.add_child(_lbl(str(_event_view.get("title", "山居见闻")), 16, MUTED_INK))

	var line_lbl := _lbl(txt_ev, 19, INK, true)
	line_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bv.add_child(line_lbl)
	var tw := _TypewriterRevealer.new()
	tw.target_label = line_lbl
	tw.host_sfx = self
	tw.talking_actor = left_actor if jiang_speaking or right_actor == null else right_actor
	bubble.add_child(tw)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_END
	btn_row.add_theme_constant_override("separation", 8)

	if node_type == "choice":
		var choice_wrap := HBoxContainer.new()
		choice_wrap.custom_minimum_size.y = 44
		choice_wrap.add_theme_constant_override("separation", 10)
		bv.add_child(choice_wrap)

		var run_id := str(_state.get("run_id", ""))
		var ev_id := str(_event_view.get("event_id", ""))
		var nd_id := str(_event_view.get("node_id", ""))
		var seq := int(_state.get("sequence", 0))
		for raw_opt: Variant in (_event_view.get("options", []) as Array):
			if not (raw_opt is Dictionary):
				continue
			var opt := raw_opt as Dictionary
			var oid := str(opt.get("id", ""))
			var en := bool(opt.get("enabled", false))
			var op_id := "%s:%s:%s:%d:%s" % [run_id, ev_id, nd_id, seq, oid]
			var opt_hover := XiakeCharacterActor.infer_choice_hover({"label": str(opt.get("label", ""))})
			var cbtn := Button.new()
			cbtn.name = "ChoiceButton_" + oid
			cbtn.text = str(opt.get("label", "选择")) if en or str(opt.get("reason", "")).is_empty() else "%s（%s）" % [str(opt.get("label", "")), str(opt.get("reason", ""))]
			cbtn.disabled = not en
			cbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			cbtn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			cbtn.add_theme_font_size_override("font_size", 16)
			cbtn.add_theme_stylebox_override("normal", _pill_style(JADE if en else Color("#8a7e6b"), GOLD))
			cbtn.add_theme_stylebox_override("hover", _pill_style(JADE.lightened(0.1), GOLD_BRIGHT))
			cbtn.add_theme_color_override("font_color", Color("#fff9eb"))
			var h_expr := str(opt_hover.get("hero_expr", "happy"))
			var h_emote := str(opt_hover.get("hero_emote", "none"))
			cbtn.mouse_entered.connect(func() -> void:
				left_actor.set_expression(h_expr, h_emote, true)
			)
			cbtn.mouse_exited.connect(func() -> void:
				left_actor.set_expression(hero_expr_open, hero_emote_open, false)
			)
			cbtn.pressed.connect(func() -> void: _invoke_cb("choose_option", [oid, op_id]))
			choice_wrap.add_child(cbtn)
		var cancel_b := Button.new()
		cancel_b.name = "DialogCancelButton"
		cancel_b.text = "暂且告退"
		cancel_b.custom_minimum_size.x = 102
		cancel_b.add_theme_font_size_override("font_size", 15)
		cancel_b.pressed.connect(func() -> void: _invoke_cb("cancel_event"))
		choice_wrap.add_child(cancel_b)
	else:
		bv.add_child(btn_row)
		var cont_b := Button.new()
		cont_b.name = "DialogContinueButton"
		cont_b.text = "继续 ▶" if node_type == "say" else "收起这段交谈"
		cont_b.custom_minimum_size = Vector2(126, 34)
		cont_b.add_theme_font_size_override("font_size", 16)
		cont_b.add_theme_stylebox_override("normal", _pill_style(JADE, GOLD))
		cont_b.add_theme_stylebox_override("hover", _pill_style(JADE.lightened(0.1), GOLD_BRIGHT))
		cont_b.add_theme_color_override("font_color", Color("#fff9eb"))
		var rid := str(_state.get("run_id", ""))
		var rev := int(_state.get("revision", -1))
		cont_b.pressed.connect(func() -> void:
			WuxiaUiSfx.play(self, "seal_stamp", -7.0)
			_invoke_cb("continue_event", [rid, rev])
		)
		bubble.bubble_clicked.connect(func() -> void:
			if not tw.is_finished():
				tw.finish_now()
			else:
				_invoke_cb("continue_event", [rid, rev])
		)
		btn_row.add_child(cont_b)

		var can_b := Button.new()
		can_b.name = "DialogCancelButton"
		can_b.text = "结束"
		can_b.custom_minimum_size = Vector2(74, 34)
		can_b.add_theme_font_size_override("font_size", 15)
		can_b.pressed.connect(func() -> void: _invoke_cb("cancel_event"))
		btn_row.add_child(can_b)


static func _infer_emotion(txt: String) -> String:
	if "！" in txt or "竟" in txt or "快看" in txt:
		return "surprise"
	if "？" in txt or "怎么" in txt or "吗" in txt:
		return "question"
	if "笑" in txt or "好" in txt or "稳" in txt or "开心" in txt:
		return "happy"
	if "剑" in txt or "阵" in txt or "破" in txt:
		return "determined"
	return "calm"


func _resolve_npc_texture(speaker_id: String, speaker_name: String) -> Texture2D:
	if speaker_id == "jiang" or speaker_id == "player_yanqiu" or "江砚秋" in speaker_name:
		return null
	if speaker_id == "uncle_guantao" or "余观涛" in speaker_name:
		return TEX_GUANTAO
	if speaker_id == "disciple_xiaotang" or "小棠" in speaker_name:
		return TEX_XIAOTANG
	if speaker_id == "disciple_yunzhou" or "云舟" in speaker_name:
		return TEX_YUNZHOU
	if speaker_id == "tinglan" or "听岚" in speaker_name:
		return TEX_TINGLAN
	if speaker_id == "mentor" or "叶知闲" in speaker_name or "师父" in speaker_name:
		return TEX_YE_ZHIXIAN
	var chars: Dictionary = _pack.get("characters", {}) as Dictionary
	if not speaker_id.is_empty() and chars.has(speaker_id):
		var p := str((chars[speaker_id] as Dictionary).get("portrait", ""))
		if not p.is_empty() and ResourceLoader.exists(p):
			return load(p) as Texture2D
	for cid: String in chars.keys():
		var cd := chars[cid] as Dictionary
		if not speaker_name.is_empty() and str(cd.get("name", "")) in speaker_name:
			var p2 := str(cd.get("portrait", ""))
			if not p2.is_empty() and ResourceLoader.exists(p2):
				return load(p2) as Texture2D
	return null


func _invoke_cb(key: String, args: Array = []) -> void:
	if _cb.has(key) and (_cb[key] is Callable) and (_cb[key] as Callable).is_valid():
		(_cb[key] as Callable).callv(args)


func _lbl(txt: String, fs: int, col: Color, wrap := false, nm := "") -> Label:
	var l := Label.new()
	if not nm.is_empty():
		l.name = nm
	l.text = txt
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _pill_style(bg: Color, brd: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = brd
	s.set_border_width_all(1)
	s.set_corner_radius_all(5)
	s.content_margin_left = 8
	s.content_margin_right = 8
	s.content_margin_top = 4
	s.content_margin_bottom = 4
	return s


static func _vtex(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if _vtex_cache.has(path):
		return _vtex_cache[path] as Texture2D
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		tex = load(path) as Texture2D
	if tex == null:
		var abs_path := ProjectSettings.globalize_path(path)
		if FileAccess.file_exists(abs_path):
			var img := Image.load_from_file(abs_path)
			if img != null and not img.is_empty():
				tex = ImageTexture.create_from_image(img)
	_vtex_cache[path] = tex
	return tex


func _vtex_style(path: String, ml: float, mr: float, mt: float, mb: float, pl: float, pr: float, pt: float, pb: float, mod: Color = Color.WHITE) -> StyleBox:
	var tex: Texture2D = _vtex(path)
	if tex == null:
		var fb := _pill_style(Color(0.95, 0.92, 0.85, 0.94), GOLD)
		fb.content_margin_left = int(pl)
		fb.content_margin_right = int(pr)
		fb.content_margin_top = int(pt)
		fb.content_margin_bottom = int(pb)
		return fb
	var st := StyleBoxTexture.new()
	st.texture = tex
	st.texture_margin_left = ml
	st.texture_margin_right = mr
	st.texture_margin_top = mt
	st.texture_margin_bottom = mb
	st.content_margin_left = pl
	st.content_margin_right = pr
	st.content_margin_top = pt
	st.content_margin_bottom = pb
	st.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	st.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	st.modulate_color = mod
	return st


func _apply_bamboo_btn(btn: Button, alert_mode: bool = false) -> void:
	var norm_tex: String = TEX_VERANDA_BAMBOO_ALERT if alert_mode else TEX_VERANDA_BAMBOO_NORMAL
	var nl := 23.0 if alert_mode else 18.0
	var nr := 21.0 if alert_mode else 18.0
	var nt := 12.0 if alert_mode else 9.0
	var nb := 13.0 if alert_mode else 10.0
	btn.custom_minimum_size.y = 33.0
	btn.add_theme_stylebox_override("normal", _vtex_style(norm_tex, nl, nr, nt, nb, 14, 14, 5, 5))
	btn.add_theme_stylebox_override("hover", _vtex_style(TEX_VERANDA_BAMBOO_HOVER, 18, 18, 12, 13, 14, 14, 5, 5))
	btn.add_theme_stylebox_override("pressed", _vtex_style(TEX_VERANDA_BAMBOO_HOVER, 18, 18, 12, 13, 14, 14, 5, 5, Color(0.95, 0.92, 0.86, 1.0)))
	btn.add_theme_stylebox_override("focus", _vtex_style(TEX_VERANDA_BAMBOO_HOVER, 18, 18, 12, 13, 14, 14, 5, 5))
	btn.add_theme_stylebox_override("disabled", _vtex_style(TEX_VERANDA_BAMBOO_NORMAL, 18, 18, 9, 10, 14, 14, 5, 5, Color(0.84, 0.84, 0.84, 0.72)))
	btn.add_theme_color_override("font_color", Color("#7c2217") if alert_mode else Color("#262018"))
	btn.add_theme_color_override("font_hover_color", Color("#1b2e25"))
	btn.add_theme_color_override("font_pressed_color", Color("#1b2e25"))
	btn.add_theme_color_override("font_focus_color", Color("#1b2e25"))
	btn.add_theme_color_override("font_disabled_color", Color("#6d665c"))


func _card_btn_style(enabled: bool, hovered := false) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color("#fff8ea") if hovered else (Color("#efe5cf") if enabled else Color("#dfd7c5"))
	s.border_color = GOLD_BRIGHT if hovered else (GOLD if enabled else Color("#b7ab94"))
	s.set_border_width_all(2 if hovered else 1)
	s.set_corner_radius_all(6)
	s.content_margin_left = 10
	s.content_margin_right = 10
	s.content_margin_top = 6
	s.content_margin_bottom = 6
	return s


static func _to_vertical_chars(s: String) -> String:
	var parts: Array[String] = []
	for i in s.length():
		parts.append(s.substr(i, 1))
	return "\n".join(parts)


func _build_desk_prop_hotspots() -> void:
	var host := Control.new()
	host.name = "DeskPropHotspots"
	host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.z_index = 19
	add_child(host)

	var empty_st := StyleBoxEmpty.new()
	var hov_st := StyleBoxFlat.new()
	hov_st.bg_color = Color(1.0, 0.92, 0.70, 0.14)
	hov_st.border_color = GOLD
	hov_st.set_border_width_all(1)
	hov_st.set_corner_radius_all(10)

	var props := [
		["DeskCenserBtn", "轻触香炉 · 铜炉沉香", Vector2(0.530, 0.670), Vector2(0.606, 0.765), Vector2(0.568, 0.725), "amber", "lantern_chime", "铜炉沉香轻烟缓升，松风入室心神宁静。"],
		["DeskTeacupBtn", "轻触茶盏 · 青瓷新茶", Vector2(0.625, 0.710), Vector2(0.692, 0.785), Vector2(0.658, 0.752), "jade", "tea_pour", "青瓷新茶尚有余温，细品顿觉神清气足。"],
		["DeskBonsaiBtn", "轻触盆景 · 案头青松", Vector2(0.010, 0.700), Vector2(0.095, 0.855), Vector2(0.052, 0.775), "jade", "page_turn", "案头青松苍翠如盖，已具蜀山清风气象。"],
	]
	for spec: Array in props:
		var btn := Button.new()
		btn.name = str(spec[0])
		btn.text = ""
		btn.tooltip_text = str(spec[1])
		btn.flat = true
		btn.focus_mode = Control.FOCUS_NONE
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var a0: Vector2 = spec[2] as Vector2
		var a1: Vector2 = spec[3] as Vector2
		btn.anchor_left = a0.x
		btn.anchor_top = a0.y
		btn.anchor_right = a1.x
		btn.anchor_bottom = a1.y
		btn.add_theme_stylebox_override("normal", empty_st)
		btn.add_theme_stylebox_override("pressed", empty_st)
		btn.add_theme_stylebox_override("hover", hov_st)
		var norm_pt: Vector2 = spec[4] as Vector2
		var b_kind := str(spec[5])
		var sfx_id := str(spec[6])
		var toast_msg := str(spec[7])
		btn.pressed.connect(func() -> void:
			WuxiaUiSfx.play(self, sfx_id, -6.0)
			if is_instance_valid(_scenic_living_layer):
				_scenic_living_layer.trigger_burst(norm_pt, b_kind)
			_show_desk_toast(toast_msg)
		)
		host.add_child(btn)

	_desk_toast = PanelContainer.new()
	_desk_toast.name = "DeskPropToast"
	_desk_toast.visible = false
	_desk_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_desk_toast.z_index = 65
	_desk_toast.anchor_left = 0.5
	_desk_toast.anchor_right = 0.5
	_desk_toast.anchor_top = 1.0
	_desk_toast.anchor_bottom = 1.0
	_desk_toast.offset_left = -210
	_desk_toast.offset_right = 210
	_desk_toast.offset_top = -(BOTTOM_SCROLL_H + 54.0)
	_desk_toast.offset_bottom = -(BOTTOM_SCROLL_H + 14.0)
	_desk_toast.add_theme_stylebox_override("panel", _pill_style(Color(0.97, 0.94, 0.86, 0.96), GOLD))
	_desk_toast_lbl = Label.new()
	_desk_toast_lbl.name = "DeskPropToastLabel"
	_desk_toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_desk_toast_lbl.add_theme_font_size_override("font_size", 15)
	_desk_toast_lbl.add_theme_color_override("font_color", INK)
	_desk_toast.add_child(_desk_toast_lbl)
	add_child(_desk_toast)


func _show_desk_toast(msg: String) -> void:
	if not is_instance_valid(_desk_toast) or not is_instance_valid(_desk_toast_lbl):
		return
	_desk_toast_lbl.text = msg
	_desk_toast.visible = true
	_desk_toast.modulate = Color(1, 1, 1, 1)
	var tw := _desk_toast.create_tween()
	tw.tween_interval(2.4)
	tw.tween_property(_desk_toast, "modulate:a", 0.0, 0.45)
	tw.tween_callback(Callable(_desk_toast, "hide"))


func _toggle_scenic_mode(enable: bool) -> void:
	_scenic_mode = enable
	WuxiaUiSfx.play(self, "page_turn", -6.0)
	for ctrl_n: Control in [_top_left_hud, _top_right_hud, _bottom_scroll_root, _popover_panel, _stats_popup_panel, _slice_panel]:
		if is_instance_valid(ctrl_n):
			ctrl_n.visible = not enable
	if is_instance_valid(_backdrop_host):
		_backdrop_host.offset_bottom = -14.0 if enable else -(BOTTOM_SCROLL_H - 18.0)
	if is_instance_valid(_weather_layer):
		_weather_layer.offset_bottom = -14.0 if enable else -(BOTTOM_SCROLL_H - 18.0)
	if is_instance_valid(_scenic_living_layer):
		_scenic_living_layer.offset_bottom = -14.0 if enable else -(BOTTOM_SCROLL_H - 18.0)
	if is_instance_valid(_wood_frame):
		_wood_frame.bottom_scroll_h = 16.0 if enable else BOTTOM_SCROLL_H
		_wood_frame.draw_bottom_rail = enable
		_wood_frame.queue_redraw()
	if enable:
		if not is_instance_valid(_scenic_exit_btn):
			_scenic_exit_btn = Button.new()
			_scenic_exit_btn.name = "ExitScenicModeBtn"
			_scenic_exit_btn.text = "退出赏景 [Esc]"
			_scenic_exit_btn.z_index = 50
			_scenic_exit_btn.anchor_left = 1.0
			_scenic_exit_btn.anchor_right = 1.0
			_scenic_exit_btn.anchor_top = 1.0
			_scenic_exit_btn.anchor_bottom = 1.0
			_scenic_exit_btn.offset_left = -168
			_scenic_exit_btn.offset_right = -24
			_scenic_exit_btn.offset_top = -56
			_scenic_exit_btn.offset_bottom = -20
			_scenic_exit_btn.add_theme_font_size_override("font_size", 15)
			_scenic_exit_btn.add_theme_stylebox_override("normal", _pill_style(Color(0.14, 0.11, 0.09, 0.90), GOLD_BRIGHT))
			_scenic_exit_btn.add_theme_stylebox_override("hover", _pill_style(Color(0.24, 0.18, 0.13, 0.96), GOLD_BRIGHT))
			_scenic_exit_btn.add_theme_color_override("font_color", Color("#fff8e4"))
			_scenic_exit_btn.pressed.connect(func() -> void: _toggle_scenic_mode(false))
			add_child(_scenic_exit_btn)
		_scenic_exit_btn.visible = true
	else:
		if is_instance_valid(_scenic_exit_btn):
			_scenic_exit_btn.visible = false
		if is_instance_valid(_popover_panel):
			_popover_panel.visible = not open_popover_id.is_empty()


func _unhandled_input(event: InputEvent) -> void:
	if _scenic_mode and visible and event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_ESCAPE:
		accept_event()
		_toggle_scenic_mode(false)


## --- Custom Drawn Components for Authentic *侠客风云传* Feel ---

class _WoodFrameOverlay extends Control:
	var bottom_scroll_h: float = 118.0
	var draw_bottom_rail: bool = false

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if w < 100 or h < 100:
			return
		var top_b := 13.0
		var side_b := 14.0
		var wood := Color("#241710")
		var wood_in := Color("#4e3523")
		var rim := Color("#b38b47")
		# Top & side sculpted timber frame
		draw_rect(Rect2(0, 0, w, top_b), wood)
		draw_rect(Rect2(0, 0, side_b, h), wood)
		draw_rect(Rect2(w - side_b, 0, side_b, h), wood)
		if draw_bottom_rail:
			draw_rect(Rect2(0.0, h - bottom_scroll_h, w, bottom_scroll_h), wood)
		# Soft inner vignette shadow along frame edges
		draw_rect(Rect2(side_b, top_b, w - side_b * 2.0, 6.0), Color(0.05, 0.03, 0.02, 0.22))
		# Wood grain bevel & brass trim
		draw_line(Vector2(side_b - 3.0, top_b - 3.0), Vector2(w - side_b + 3.0, top_b - 3.0), wood_in, 2.5)
		draw_line(Vector2(side_b, top_b), Vector2(side_b, h - bottom_scroll_h), rim, 1.5)
		draw_line(Vector2(w - side_b, top_b), Vector2(w - side_b, h - bottom_scroll_h), rim, 1.5)
		draw_line(Vector2(side_b, top_b), Vector2(w - side_b, top_b), rim, 1.5)
		if draw_bottom_rail:
			draw_line(Vector2(side_b, h - bottom_scroll_h), Vector2(w - side_b, h - bottom_scroll_h), rim, 1.5)
		# Ornate brass corner brackets at bottom-left and bottom-right above scroll
		var by := h - bottom_scroll_h
		for cx_p: float in [side_b + 1.0, w - side_b - 1.0]:
			var sx := 1.0 if cx_p < w * 0.5 else -1.0
			draw_line(Vector2(cx_p, by - 2.0), Vector2(cx_p + sx * 22.0, by - 2.0), rim, 2.5)
			draw_line(Vector2(cx_p, by - 2.0), Vector2(cx_p, by - 26.0), rim, 2.5)

		# Hand-painted Song pine bonsai resting neatly on bottom-left timber sill
		var b_tex := TEX_UI_BONSAI
		if b_tex != null:
			var bsz := b_tex.get_size()
			var bh := 90.0
			var bw := bh * (bsz.x / maxf(1.0, bsz.y))
			var bx := 14.0
			var b_top := by - bh + 6.0
			# Subtle contact shadow underneath pot
			draw_set_transform(Vector2(bx + bw * 0.5, by - 2.0), 0.0, Vector2(1.0, 0.22))
			draw_circle(Vector2.ZERO, bw * 0.42, Color(0.06, 0.04, 0.02, 0.34))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			draw_texture_rect(b_tex, Rect2(bx, b_top, bw, bh), false)


class _MoodPortraitMedallion extends Control:
	signal clicked
	var mood: int = 60
	var hero_expr: String = "neutral"
	var hero_emote: String = "none"
	var avatar_tex: Texture2D
	var _hovered := false
	var _face_rect: TextureRect
	var _t: float = 0.0
	var _pop_t: float = 1.0

	func _ready() -> void:
		mouse_entered.connect(func() -> void:
			_hovered = true
			_pop_t = 0.0
			queue_redraw()
		)
		mouse_exited.connect(func() -> void:
			_hovered = false
			queue_redraw()
		)
		if avatar_tex != null:
			var mask := Panel.new()
			mask.mouse_filter = Control.MOUSE_FILTER_IGNORE
			mask.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
			mask.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			mask.offset_left = 13
			mask.offset_top = 12
			mask.offset_right = -14
			mask.offset_bottom = -14
			var mst := StyleBoxFlat.new()
			mst.bg_color = Color.WHITE
			mst.set_corner_radius_all(44)
			mask.add_theme_stylebox_override("panel", mst)
			add_child(mask)
			_face_rect = TextureRect.new()
			_face_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var at := AtlasTexture.new()
			at.atlas = avatar_tex
			var ts := avatar_tex.get_size()
			if absf(ts.x - ts.y) <= 16.0:
				at.region = Rect2(ts.x * 0.08, ts.y * 0.02, ts.x * 0.84, ts.y * 0.84)
			else:
				at.region = Rect2(ts.x * 0.08, ts.y * 0.01, ts.x * 0.84, ts.y * 0.44)
			_face_rect.texture = at
			_face_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			_face_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			_face_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			mask.add_child(_face_rect)
		var gourd_rim_tex: Texture2D = XiakeCultivationStage._vtex(TEX_VERANDA_AVATAR_GOURD)
		if gourd_rim_tex != null:
			var rim := TextureRect.new()
			rim.name = "PortraitJadeGourdFrame"
			rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
			rim.texture = gourd_rim_tex
			rim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			rim.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			rim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			add_child(rim)

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_t += delta
		if _pop_t < 1.0:
			_pop_t = minf(1.0, _pop_t + delta * 4.5)
		if is_instance_valid(_face_rect) and _face_rect.size.x > 4.0:
			_face_rect.pivot_offset = _face_rect.size * 0.5
			var pop := sin(_pop_t * PI) * 0.06 if _pop_t < 1.0 else 0.0
			_face_rect.scale = Vector2(1.0 + pop, 1.0 + pop)
		queue_redraw()

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			_pop_t = 0.0
			clicked.emit()
			accept_event()

	func _draw() -> void:
		var hole_c := Vector2(size.x * 0.494, size.y * 0.486)
		var hole_r := minf(size.x, size.y) * 0.378
		var mood_col := Color("#d89a38") if mood >= 70 else (Color("#3b806c") if mood >= 35 else Color("#a63b33"))
		# Warm parchment backing behind the circular portrait opening
		draw_circle(hole_c, hole_r + 2.0, Color("#efe5d0"))
		if _hovered:
			draw_arc(hole_c, hole_r + 4.0, 0, TAU, 36, Color(0.95, 0.84, 0.52, 0.55), 3.0, true)
		# Mood indicator pip on top-left rim
		var pip_p := Vector2(hole_c.x - hole_r * 0.72, hole_c.y - hole_r * 0.72)
		draw_circle(pip_p, 6.5, mood_col)
		draw_arc(pip_p, 6.5, 0, TAU, 16, Color("#fff7dc"), 1.4, true)
		var em := hero_emote if not hero_emote.is_empty() and hero_emote != "none" else ("sparkle" if _hovered else "none")
		if em != "none":
			XiakeCharacterActor.draw_emote_vfx(self, em, Vector2(size.x - 6.0, 14.0), _t, 0.50)


class _StaminaGourd extends Control:
	var energy: int = 100
	var mood: int = 60

	func _draw() -> void:
		var cx := size.x * 0.5
		var cy := size.y * 0.5
		if energy <= 30:
			draw_arc(Vector2(cx, cy), 17.0, 0, TAU, 24, Color(0.86, 0.28, 0.20, 0.72), 2.0, true)
		var font := get_theme_default_font()
		var txt := "%d" % energy
		var tsize := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_CENTER, -1, 14)
		var ty := roundf(cy + 5.0)
		var tx := roundf(cx - tsize.x * 0.5)
		# Crisp dark-outlined cream numeral centered on the integrated golden gourd bulb
		for ox: float in [-1.0, 1.0]:
			for oy: float in [-1.0, 1.0]:
				draw_string(font, Vector2(tx + ox, ty + oy), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#241409"))
		draw_string(font, Vector2(tx, ty), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#fff8e0"))


class _CalendarLantern extends Control:
	signal clicked
	var day_text := "第\n一\n日"
	var slot_text := "卯时"
	var scene_text := "听雨廊"
	var _t: float = 0.0
	var _hovered: bool = false

	func _ready() -> void:
		mouse_entered.connect(func() -> void: _hovered = true; queue_redraw())
		mouse_exited.connect(func() -> void: _hovered = false; queue_redraw())

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			clicked.emit()
			accept_event()

	func _draw() -> void:
		var cx := size.x * 0.5
		var sway := 0.0
		# Hand-painted glowing crimson palace lantern
		var l_tex: Texture2D = XiakeCultivationStage._vtex(TEX_VERANDA_LANTERN)
		if l_tex != null:
			var lsz: Vector2 = l_tex.get_size()
			var lh := 102.0
			var lw: float = lh * (lsz.x / maxf(1.0, lsz.y))
			var l_mod := Color(1.08, 1.04, 1.0, 1.0) if _hovered else Color.WHITE
			draw_texture_rect(l_tex, Rect2(cx - lw * 0.5 + sway * 0.15, 0.0, lw, lh), false, l_mod)
		var font := get_theme_default_font()
		var lines := day_text.split("\n")
		var lantern_fs := 13 if lines.size() >= 3 else 14
		var step_y := 14.0 if lines.size() >= 3 else 16.0
		var start_y := 36.0 if lines.size() >= 3 else 39.0
		for li in lines.size():
			var ch_w := font.get_string_size(lines[li], HORIZONTAL_ALIGNMENT_LEFT, -1, lantern_fs).x
			var lx := roundf(cx - ch_w * 0.5)
			var ly := roundf(start_y + li * step_y)
			draw_string(font, Vector2(lx + 1.0, ly + 1.0), lines[li], HORIZONTAL_ALIGNMENT_LEFT, -1, lantern_fs, Color(0.28, 0.05, 0.03, 0.90))
			draw_string(font, Vector2(lx, ly), lines[li], HORIZONTAL_ALIGNMENT_LEFT, -1, lantern_fs, Color("#fff2bc"))

		# Hanging wooden chapter & month/slot plaque directly below lantern
		var tag_cx := roundf(cx)
		var p_tex: Texture2D = XiakeCultivationStage._vtex(TEX_VERANDA_YEAR_PLAQUE)
		if p_tex != null:
			var ph := 124.0
			var pw := 58.0
			var p_top := 90.0
			var p_mod := Color(1.05, 1.03, 0.98, 1.0) if _hovered else Color.WHITE
			draw_texture_rect(p_tex, Rect2(tag_cx - pw * 0.5, p_top, pw, ph), false, p_mod)
			var slot_fs := 11 if slot_text.length() >= 4 else 13
			var slot_w := font.get_string_size(slot_text, HORIZONTAL_ALIGNMENT_LEFT, -1, slot_fs).x
			draw_string(font, Vector2(roundf(tag_cx - slot_w * 0.5), p_top + 46.0), slot_text, HORIZONTAL_ALIGNMENT_LEFT, -1, slot_fs, Color("#2c1f14"))
			draw_line(Vector2(tag_cx - 14.0, p_top + 52.0), Vector2(tag_cx + 14.0, p_top + 52.0), Color(0.48, 0.36, 0.24, 0.62), 1.0)
			var sc_line := scene_text.substr(0, mini(3, scene_text.length()))
			var sc_w := font.get_string_size(sc_line, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
			draw_string(font, Vector2(roundf(tag_cx - sc_w * 0.5), p_top + 70.0), sc_line, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#1a130d"))
			if scene_text.length() > 3:
				var sc_tail := scene_text.substr(3, 3)
				var st_w := font.get_string_size(sc_tail, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
				draw_string(font, Vector2(roundf(tag_cx - st_w * 0.5), p_top + 85.0), sc_tail, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#1a130d"))


class _PurpleTasselScroll extends Control:
	var _scroll_style: StyleBoxTexture = null

	func _draw() -> void:
		var w := size.x
		var h := size.y
		# Subtle dark-walnut desk sill line separating veranda desk & open scroll
		draw_rect(Rect2(0, 0, w, 6.0), Color(0.10, 0.07, 0.04, 0.45))
		draw_line(Vector2(0, 1.0), Vector2(w, 1.0), Color(0.76, 0.59, 0.30, 0.55), 1.4)
		var scroll_tex: Texture2D = XiakeCultivationStage._vtex(TEX_VERANDA_SCROLL_BAR)
		if scroll_tex != null:
			if _scroll_style == null:
				_scroll_style = StyleBoxTexture.new()
				_scroll_style.texture = scroll_tex
				_scroll_style.texture_margin_left = 72.0
				_scroll_style.texture_margin_right = 72.0
				_scroll_style.texture_margin_top = 28.0
				_scroll_style.texture_margin_bottom = 28.0
				_scroll_style.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
				_scroll_style.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
			draw_style_box(_scroll_style, Rect2(0.0, 2.0, w, h - 2.0))


class _CommandIconTile extends Button:
	var tile_id := ""
	var vlabel := ""
	var label := ""
	var icon_tex: Texture2D
	var has_alert := false
	var dimmed := false
	var is_active := false
	var left_gap := 0.0
	var _hovered := false
	var _hover_t := 0.0

	func _ready() -> void:
		focus_mode = Control.FOCUS_ALL
		flat = true
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		mouse_entered.connect(func() -> void: _hovered = true; queue_redraw())
		mouse_exited.connect(func() -> void: _hovered = false; queue_redraw())

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		var target := 1.0 if (_hovered or is_active) else 0.0
		if not is_equal_approx(_hover_t, target):
			_hover_t = lerpf(_hover_t, target, minf(1.0, delta * 14.0))
			if absf(_hover_t - target) < 0.01:
				_hover_t = target
			queue_redraw()

	func _draw() -> void:
		var ox := left_gap
		var w := size.x - ox
		var h := size.y
		var alpha := 0.48 if dimmed else 1.0
		var icon_cx := ox + 24.0 + (w - 26.0) * 0.5
		var icon_cy := h * 0.50 - 2.5 * _hover_t

		# Painterly Song brushstroke highlight ring around icon (active vermilion seal vs warm gold hover)
		var sel_ring_tex: Texture2D = XiakeCultivationStage._vtex(TEX_VERANDA_SELECTED_RING)
		var hov_ring_tex: Texture2D = XiakeCultivationStage._vtex(TEX_VERANDA_HOVER_RING)
		if is_active and sel_ring_tex != null:
			var rs := 76.0
			draw_texture_rect(sel_ring_tex, Rect2(icon_cx - rs * 0.5, icon_cy - rs * 0.5, rs, rs), false)
		elif _hover_t > 0.04 and hov_ring_tex != null:
			var rs := 72.0 + 4.0 * _hover_t
			draw_texture_rect(hov_ring_tex, Rect2(icon_cx - rs * 0.5, icon_cy - rs * 0.5, rs, rs), false, Color(1.0, 1.0, 1.0, 0.92 * _hover_t))

		# Clean Song-ink vertical calligraphy characters (soft parchment halo behind strokes)
		var lbl_x := ox + 4.0
		var vslip_tex: Texture2D = XiakeCultivationStage._vtex(TEX_VERANDA_VERTICAL_SLIP)
		if is_active and vslip_tex != null:
			draw_texture_rect(vslip_tex, Rect2(lbl_x - 2.0, 6.0, 24.0, h - 12.0), false, Color(1.0, 1.0, 1.0, 0.72))
		var font := get_theme_default_font()
		var chars := vlabel.split("\n")
		var ink_c := Color(0.49, 0.12, 0.08, alpha) if is_active else (Color(0.28, 0.15, 0.08, alpha) if _hovered else Color(0.11, 0.08, 0.06, alpha))
		for ci in chars.size():
			var yp := roundf(38.0 + ci * 22.0)
			draw_string(font, Vector2(roundf(lbl_x + 2.0), yp), chars[ci], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, ink_c)

		# Hand-painted pictorial icon artwork on the right area
		if icon_tex != null:
			var tsz := icon_tex.get_size()
			var max_box := Vector2(w - 30.0, h - 14.0)
			var fit := minf(max_box.x / maxf(1.0, tsz.x), max_box.y / maxf(1.0, tsz.y))
			fit *= 1.0 + 0.07 * _hover_t
			var dw := tsz.x * fit
			var dh := tsz.y * fit
			draw_set_transform(Vector2(icon_cx + 1.5, icon_cy + dh * 0.42), 0.0, Vector2(1.0, 0.22))
			draw_circle(Vector2.ZERO, dw * 0.32, Color(0.24, 0.18, 0.12, 0.14 * alpha))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			draw_texture_rect(icon_tex, Rect2(icon_cx - dw * 0.5, icon_cy - dh * 0.5, dw, dh), false, Color(1.0, 1.0, 1.0, alpha))

		if has_alert:
			draw_circle(Vector2(ox + w - 9, 10), 6.0, Color("#c63327"))
			draw_circle(Vector2(ox + w - 9, 10), 6.0, Color("#fff2d2"), false, 1.2)


class _SubReturnDiamondTile extends Button:
	var _hover_t := 0.0
	var _hovered := false

	func _ready() -> void:
		focus_mode = Control.FOCUS_ALL
		flat = true
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		mouse_entered.connect(func() -> void: _hovered = true; queue_redraw())
		mouse_exited.connect(func() -> void: _hovered = false; queue_redraw())

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		var tgt := 1.0 if _hovered else 0.0
		if not is_equal_approx(_hover_t, tgt):
			_hover_t = lerpf(_hover_t, tgt, minf(1.0, delta * 14.0))
			if absf(_hover_t - tgt) < 0.01:
				_hover_t = tgt
			queue_redraw()

	func _draw() -> void:
		var h := size.y
		var font := get_theme_default_font()
		var ret_ink := Color("#6f1d14") if _hovered else Color("#1c1510")
		for ci in 2:
			var ch := "返" if ci == 0 else "回"
			var yp := roundf(38.0 + ci * 22.0)
			draw_string(font, Vector2(6.0, yp), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, ret_ink)

		# Tilted crimson cinnabar return diamond matching Song Xuan-paper scroll
		var dc := Vector2(60.0, h * 0.50 - 2.5 * _hover_t)
		var r := 28.0 * (1.0 + 0.07 * _hover_t)
		var poly := PackedVector2Array([dc + Vector2(0, -r), dc + Vector2(r, 0), dc + Vector2(0, r), dc + Vector2(-r, 0)])
		draw_colored_polygon(PackedVector2Array([dc + Vector2(2, -r + 3), dc + Vector2(r + 2, 3), dc + Vector2(2, r + 3), dc + Vector2(-r + 2, 3)]), Color(0.14, 0.08, 0.05, 0.24))
		draw_colored_polygon(poly, Color("#b82b22") if _hovered else Color("#9e221b"))
		draw_polyline(poly + PackedVector2Array([poly[0]]), Color("#e8c36b"), 2.0, true)
		# Crisp curved U-turn arrow
		draw_arc(dc + Vector2(1.0, 2.0), 10.0, -PI * 0.55, PI * 0.60, 14, Color("#1c140e"), 3.8, true)
		draw_line(dc + Vector2(-10.0, -3.0), dc + Vector2(2.0, -3.0), Color("#1c140e"), 3.6)
		draw_colored_polygon(PackedVector2Array([dc + Vector2(-14.0, -3.0), dc + Vector2(-4.0, -10.0), dc + Vector2(-4.0, 4.0)]), Color("#1c140e"))


class _SubCommandTile extends Button:
	signal hovered_hint(txt: String)
	var vlabel := ""
	var icon_tex: Texture2D
	var hint_text := ""
	var has_alert := false
	var dimmed := false
	var _hovered := false
	var _hover_t := 0.0

	func _ready() -> void:
		focus_mode = Control.FOCUS_ALL
		flat = true
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		mouse_entered.connect(func() -> void:
			_hovered = true
			hovered_hint.emit(hint_text)
			queue_redraw()
		)
		mouse_exited.connect(func() -> void:
			_hovered = false
			hovered_hint.emit("")
			queue_redraw()
		)

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		var tgt := 1.0 if _hovered else 0.0
		if not is_equal_approx(_hover_t, tgt):
			_hover_t = lerpf(_hover_t, tgt, minf(1.0, delta * 14.0))
			if absf(_hover_t - tgt) < 0.01:
				_hover_t = tgt
			queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var alpha := 0.48 if dimmed else 1.0
		var icon_cx := 22.0 + (w - 24.0) * 0.5
		var icon_cy := h * 0.50 - 2.5 * _hover_t
		var hov_ring_tex: Texture2D = XiakeCultivationStage._vtex(TEX_VERANDA_HOVER_RING)
		if _hover_t > 0.04 and hov_ring_tex != null:
			var rs := 70.0 + 4.0 * _hover_t
			draw_texture_rect(hov_ring_tex, Rect2(icon_cx - rs * 0.5, icon_cy - rs * 0.5, rs, rs), false, Color(1.0, 1.0, 1.0, 0.92 * _hover_t))

		var lbl_x := 3.0
		var font := get_theme_default_font()
		var chars := vlabel.split("\n")
		var step_y := 18.0 if chars.size() >= 3 else 22.0
		var base_y := 28.0 if chars.size() >= 3 else 36.0
		var ink_c := Color(0.32, 0.14, 0.08, alpha) if _hovered else Color(0.12, 0.09, 0.07, alpha)
		for ci in chars.size():
			draw_string(font, Vector2(roundf(lbl_x + 2.0), roundf(base_y + ci * step_y)), chars[ci], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, ink_c)

		if icon_tex != null:
			var tsz := icon_tex.get_size()
			var max_box := Vector2(w - 28.0, h - 12.0)
			var fit := minf(max_box.x / maxf(1.0, tsz.x), max_box.y / maxf(1.0, tsz.y))
			fit *= 1.0 + 0.07 * _hover_t
			var dw := tsz.x * fit
			var dh := tsz.y * fit
			draw_set_transform(Vector2(icon_cx + 1.5, icon_cy + dh * 0.42), 0.0, Vector2(1.0, 0.22))
			draw_circle(Vector2.ZERO, dw * 0.32, Color(0.24, 0.18, 0.12, 0.14 * alpha))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			draw_texture_rect(icon_tex, Rect2(icon_cx - dw * 0.5, icon_cy - dh * 0.5, dw, dh), false, Color(1.0, 1.0, 1.0, alpha))

		if has_alert:
			draw_circle(Vector2(w - 9, 10), 6.0, Color("#c63327"))
			draw_circle(Vector2(w - 9, 10), 6.0, Color("#fff2d2"), false, 1.2)


class _SectSealBadge extends Control:
	var seal_text := "蜀山派"
	func _draw() -> void:
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.45
		draw_circle(c, r, Color("#9a2c22"))
		draw_circle(c, r - 3.0, Color("#f4ead4"), false, 1.5)
		var font := get_theme_default_font()
		for i in seal_text.length():
			draw_string(font, Vector2(roundf(c.x - 6.0), roundf(c.y - 12.0 + i * 16.0)), seal_text.substr(i, 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#fff7e2"))


class _VerticalInkStatCol extends Control:
	var label_txt := ""
	var value: int = 0
	var max_value: int = 100
	var bar_color := Color("#2a221b")
	var delta: int = 0
	var _anim_t: float = 0.0

	func _process(d_sec: float) -> void:
		if not is_visible_in_tree():
			return
		if _anim_t < 1.0:
			_anim_t = minf(1.0, _anim_t + d_sec * 1.9)
			queue_redraw()

	func _draw() -> void:
		var font := get_theme_default_font()
		var chars := label_txt.split("\n")
		for ci in chars.size():
			draw_string(font, Vector2(4.0, roundf(25.0 + ci * 14.0)), chars[ci], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#1e1711"))
		var bar_top := 16.0 + chars.size() * 14.0
		var bar_h := maxf(14.0, size.y - bar_top - (24.0 if delta != 0 else 12.0))
		var bx := 7.0
		draw_rect(Rect2(bx, bar_top, 6.0, bar_h), Color(0.75, 0.69, 0.56, 0.45))
		var ease_t := 1.0 - pow(1.0 - _anim_t, 2.0)
		var start_v := float(value - delta) if delta != 0 else float(value)
		var cur_v := lerpf(start_v, float(value), ease_t)
		var fill := clampf(cur_v / float(maxi(1, max_value)), 0.04, 1.0)
		var fh := bar_h * fill
		var col := Color("#b83328") if delta > 0 else bar_color
		draw_rect(Rect2(bx, bar_top + bar_h - fh, 6.0, fh), col)
		if delta != 0:
			var ds := ("+%d" % delta) if delta > 0 else ("%d" % delta)
			draw_string(font, Vector2(0.0, roundf(size.y - 10.0)), ds, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#b83328") if delta > 0 else Color("#354860"))


class _WoodenEaselFrame extends Control:
	func _draw() -> void:
		var w := size.x
		var h := size.y
		# Easel legs behind frame
		draw_line(Vector2(w * 0.28, 30), Vector2(w * 0.22, h + 14), Color("#462d18"), 10.0)
		draw_line(Vector2(w * 0.72, 30), Vector2(w * 0.78, h + 14), Color("#462d18"), 10.0)
		# Top wood clamp
		draw_rect(Rect2(w * 0.42, 0, w * 0.16, 18), Color("#5a3b20"))
		# Outer wood frame
		draw_rect(Rect2(8, 12, w - 16, h - 22), Color("#5c3d22"))
		draw_rect(Rect2(14, 18, w - 28, h - 34), Color("#efe4ca"))
		draw_rect(Rect2(14, 18, w - 28, h - 34), Color("#9d8356"), false, 2.0)
		# Bottom ledge + ceramic brush cup & inkstone
		draw_rect(Rect2(0, h - 24, w, 16), Color("#6d4928"))
		draw_rect(Rect2(0, h - 24, w, 3), Color("#8f6239"))
		# Black inkstone & brush pot on left ledge
		draw_rect(Rect2(34, h - 38, 48, 14), Color("#262422"))
		draw_rect(Rect2(16, h - 46, 16, 22), Color("#3f594f"))
		draw_line(Vector2(21, h - 46), Vector2(18, h - 56), Color("#6c4527"), 2.0)
		draw_line(Vector2(26, h - 46), Vector2(28, h - 58), Color("#6c4527"), 2.0)


class _EaselActivityActor extends Control:
	var action_id := ""
	var action_label := ""
	var deltas: Array[String] = []
	var _t := 0.0

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var center := Vector2(w * 0.5, h * 0.56)
		var font := get_theme_default_font()

		var is_sword := action_id in ["pine_wind", "listening_rain", "returning_tide", "rising_peak", "swift_swallow", "begin_sparring", "begin_mountain_duel", "begin_formation_trial"] or "drill" in action_id or "duel" in action_id
		var is_rest := "rest" in action_id or "sleep" in action_id or "tea_" in action_id
		var is_bond := "bond" in action_id or "stroll" in action_id or "xiaotang" in action_id or "yunzhou" in action_id or "tinglan" in action_id or "guantao" in action_id
		var is_arts := "art" in action_id or "forge" in action_id or "herb" in action_id or "calligraphy" in action_id

		# Bespoke Song-dynasty hand-painted watercolor backdrop inside the easel canvas
		var bg_tex: Texture2D = TEX_EASEL_DAO
		if is_sword:
			bg_tex = TEX_EASEL_SWORD
		elif is_rest or is_bond:
			bg_tex = TEX_EASEL_TEA
		elif is_arts:
			bg_tex = TEX_EASEL_FORGE
		var canvas_r := Rect2(6, 4, w - 12, h - 8)
		if bg_tex != null:
			draw_texture_rect(bg_tex, canvas_r, false)
			draw_rect(canvas_r, Color(0.95, 0.90, 0.78, 0.14))
		else:
			draw_rect(canvas_r, Color(0.93, 0.89, 0.80, 0.55))

		# Vertical red-ink action stamp at upper-right
		draw_rect(Rect2(w - 42, 6, 30, 82), Color("#9a2c22"))
		draw_rect(Rect2(w - 40, 8, 26, 78), Color("#fff5dc"), false, 1.2)
		for i in mini(4, action_label.length()):
			draw_string(font, Vector2(roundf(w - 34.0), roundf(24.0 + i * 18.0)), action_label.substr(i, 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#fff7e2"))

		var tex: Texture2D = XiakeCharacterActor.get_expression_texture("jiang", "serious" if is_sword else ("happy" if is_bond or is_rest else "serious"), TEX_JIANG_STAND)
		var region := Rect2()
		var lunge_x := 0.0
		var bob_y := sin(_t * 4.2) * 3.5

		if is_sword:
			var pose_idx := int(floor(_t * 3.5)) % 4
			tex = TEX_COMBAT_POSES
			region = Rect2(pose_idx * 900.0, 0.0, 900.0, 926.0)
			lunge_x = sin(_t * 5.8) * 16.0
			draw_set_transform(center + Vector2(56.0, 56.0), 0.0, Vector2(1.0, 0.25))
			draw_circle(Vector2.ZERO, 44.0 + sin(_t * 6.0) * 5.0, Color(0.18, 0.45, 0.40, 0.28))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			draw_arc(center + Vector2(18, -10), 70.0, -0.75, 0.90, 26, Color(0.24, 0.72, 0.78, 0.56 + 0.34 * sin(_t * 8.0)), 4.2, true)
			draw_arc(center + Vector2(18, -10), 82.0, -0.55, 0.65, 22, Color(0.92, 0.72, 0.34, 0.52), 2.4, true)
			for s: int in 6:
				var sx := fmod(38.0 + s * 84.0 + _t * 86.0, maxf(60.0, w - 60.0))
				var sy := 22.0 + s * 26.0
				draw_line(Vector2(sx, sy), Vector2(sx + 26.0, sy + 7.0), Color(0.22, 0.52, 0.42, 0.48), 2.0)
				draw_circle(Vector2(sx + 26.0, sy + 7.0), 2.2, Color(1.0, 0.88, 0.54, 0.72))
		elif is_rest:
			for s: int in 4:
				var ph_r := fmod(_t * 0.45 + float(s) * 0.25, 1.0)
				var sy := center.y + 22.0 - ph_r * 64.0
				var ra := sin(ph_r * PI) * 0.62
				draw_arc(Vector2(center.x + 62.0 + sin(_t * 3.0 + float(s)) * 7.0, sy), 9.0 + ph_r * 4.0, 0.3, PI - 0.3, 12, Color(0.95, 0.93, 0.88, ra), 2.0)
		elif is_arts:
			for f_i: int in 10:
				var fph := fmod(_t * (0.48 + float(f_i % 3) * 0.14) + float(f_i) * 0.11, 1.0)
				var fx := center.x - 16.0 + sin(_t * 2.2 + float(f_i)) * 42.0 + float(f_i - 5) * 6.0
				var fy := center.y + 42.0 - fph * 105.0
				var fa := sin(fph * PI) * 0.75
				draw_circle(Vector2(fx, fy), 3.4 * (1.0 - fph * 0.4), Color(0.98, 0.56, 0.22, fa * 0.45))
				draw_circle(Vector2(fx, fy), 1.8, Color(1.0, 0.88, 0.52, fa))
		elif is_bond:
			if "xiaotang" in action_id or "herb" in action_id:
				tex = XiakeCharacterActor.get_expression_texture("xiaotang", "happy", TEX_XIAOTANG)
			elif "yunzhou" in action_id:
				tex = XiakeCharacterActor.get_expression_texture("yunzhou", "happy", TEX_YUNZHOU)
			elif "guantao" in action_id:
				tex = XiakeCharacterActor.get_expression_texture("guantao", "happy", TEX_GUANTAO)
			elif "tinglan" in action_id:
				tex = XiakeCharacterActor.get_expression_texture("tinglan", "shy", TEX_TINGLAN)
			for p: int in 7:
				var px := fmod(28.0 + p * 68.0 + _t * 30.0, maxf(60.0, w - 50.0))
				var py := fmod(16.0 + p * 29.0 + _t * 38.0, maxf(60.0, h - 20.0))
				draw_circle(Vector2(px, py), 3.8, Color(0.92, 0.52, 0.54, 0.65))
		else:
			for r_i: int in 3:
				var rad := 44.0 + r_i * 16.0 + sin(_t * 2.5 + float(r_i)) * 5.0
				var rot0 := _t * (0.9 if r_i % 2 == 0 else -0.7) + float(r_i)
				draw_arc(center, rad, rot0, rot0 + TAU * 0.78, 32, Color(0.84, 0.68, 0.28, 0.44 - float(r_i) * 0.10), 2.3, true)
			for q_i: int in 8:
				var qph := fmod(_t * 0.42 + float(q_i) * 0.125, 1.0)
				var qx := center.x + cos(_t * 1.4 + float(q_i) * 0.8) * (34.0 + qph * 26.0)
				var qy := center.y + 36.0 - qph * 96.0
				draw_circle(Vector2(qx, qy), 2.8, Color(0.56, 0.88, 0.82, sin(qph * PI) * 0.78))

		if tex != null:
			var ts := region.size if region.size.x > 0 else tex.get_size()
			var spr_h := minf(h * 0.80, 162.0)
			var spr_w := spr_h * (ts.x / maxf(1.0, ts.y))
			var dst := Rect2(center.x + 56.0 - spr_w * 0.5 + lunge_x, center.y - spr_h * 0.45 + bob_y, spr_w, spr_h)
			if region.size.x > 0:
				draw_texture_rect_region(tex, dst, region)
			else:
				draw_texture_rect(tex, dst, false)
			var easel_em := "qi" if is_sword else ("heart" if is_bond else ("music" if is_rest else "sparkle"))
			XiakeCharacterActor.draw_emote_vfx(self, easel_em, Vector2(dst.position.x + dst.size.x * 0.82, maxf(24.0, dst.position.y + 18.0)), _t, 0.85)

		# Floating stat-gain callouts with legible translucent backing pill on left side
		if not deltas.is_empty():
			var rise := clampf(_t / 1.6, 0.0, 1.0)
			var alpha := clampf(1.0 - maxf(0.0, (_t - 1.6) * 0.4), 0.55, 1.0)
			for di: int in mini(3, deltas.size()):
				var ds := deltas[di]
				var pos := Vector2(16.0, 42.0 + di * 26.0 - rise * 12.0)
				draw_rect(Rect2(pos.x - 4.0, pos.y - 14.0, 108.0, 20.0), Color(0.96, 0.92, 0.83, 0.86 * alpha))
				draw_string(font, pos.round(), ds + (" 增" if "+" in ds else ""), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.62, 0.18, 0.12, alpha))


class _TypewriterRevealer extends Control:
	var target_label: Label
	var host_sfx: Node
	var talking_actor: XiakeCharacterActor
	var cps := 42.0
	var _elapsed := 0.0
	var _last_chars := -1
	var _finished := false

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		if target_label != null and DisplayServer.get_name() != "headless":
			target_label.visible_characters = 0
		if talking_actor != null and is_instance_valid(talking_actor):
			talking_actor.set_talking(not is_finished())

	func is_finished() -> bool:
		return _finished or target_label == null or target_label.visible_characters < 0 or target_label.visible_characters >= target_label.text.length()

	func finish_now() -> void:
		_finished = true
		if target_label != null:
			target_label.visible_characters = -1
		if talking_actor != null and is_instance_valid(talking_actor):
			talking_actor.set_talking(false)

	func _process(delta: float) -> void:
		if _finished or target_label == null:
			return
		var total := target_label.text.length()
		_elapsed += delta
		var vis := mini(total, int(floor(_elapsed * cps)))
		if vis != _last_chars:
			_last_chars = vis
			target_label.visible_characters = vis
			if vis > 0 and vis % 4 == 0 and host_sfx != null:
				WuxiaUiSfx.play(host_sfx, "type_tick", -17.0, 0.08)
		if talking_actor != null and is_instance_valid(talking_actor):
			talking_actor.set_talking(vis < total)
		if vis >= total:
			finish_now()


class _ComicSpeechBubble extends Control:
	signal bubble_clicked
	var tail_side := "left"
	var _t: float = 0.0

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_t += delta
		queue_redraw()

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			bubble_clicked.emit()
			accept_event()

	func _draw() -> void:
		var w := size.x
		var top_y := 16.0
		var body_h := size.y - top_y - 4.0
		if w < 80.0 or body_h < 40.0:
			return
		# Subtle drop shadow under bottom Song-paper scroll
		var sh_st := StyleBoxFlat.new()
		sh_st.bg_color = Color(0.06, 0.05, 0.03, 0.30)
		sh_st.set_corner_radius_all(12)
		draw_style_box(sh_st, Rect2(8.0, top_y + 4.0, w - 12.0, body_h))
		# Main Song-paper scroll panel + gold inner hairline
		var body := Rect2(8.0, top_y, w - 16.0, body_h)
		var bub_st := StyleBoxFlat.new()
		bub_st.bg_color = Color("#fdfaf2")
		bub_st.border_color = Color("#241c16")
		bub_st.set_border_width_all(2)
		bub_st.set_corner_radius_all(10)
		draw_style_box(bub_st, body)
		draw_rect(Rect2(13.0, top_y + 5.0, w - 26.0, body_h - 10.0), Color(0.78, 0.60, 0.28, 0.42), false, 1.0)
		# Dark wood scroll-rod endcaps on left & right edges
		draw_rect(Rect2(1.0, top_y + 8.0, 9.0, body_h - 16.0), Color("#4a321d"))
		draw_rect(Rect2(1.0, top_y + 8.0, 9.0, body_h - 16.0), Color("#d7b56d"), false, 1.2)
		draw_rect(Rect2(w - 10.0, top_y + 8.0, 9.0, body_h - 16.0), Color("#4a321d"))
		draw_rect(Rect2(w - 10.0, top_y + 8.0, 9.0, body_h - 16.0), Color("#d7b56d"), false, 1.2)
		# Upward-pointing pointer on top edge toward active standing speaker above
		var tx := w * (0.22 if tail_side == "left" else 0.78)
		var poly := PackedVector2Array([
			Vector2(tx - 14.0, top_y + 2.0),
			Vector2(tx + 14.0, top_y + 2.0),
			Vector2(tx, 2.0),
		])
		draw_colored_polygon(poly, Color("#fdfaf2"))
		draw_line(poly[0], poly[2], Color("#241c16"), 2.2, true)
		draw_line(poly[1], poly[2], Color("#241c16"), 2.2, true)
		# Bouncing jade-blue continuation crystal at bottom-right
		var dy := sin(_t * 5.0) * 2.5
		var dc := Vector2(w - 28.0, top_y + body_h - 16.0 + dy)
		var dpts := PackedVector2Array([
			dc + Vector2(0, -6.0),
			dc + Vector2(5.0, 0),
			dc + Vector2(0, 6.0),
			dc + Vector2(-5.0, 0),
		])
		draw_colored_polygon(dpts, Color("#4ea8c8"))
		draw_polyline(dpts + PackedVector2Array([dpts[0]]), Color("#22566b"), 1.3, true)


class _EaselInkBleedRevealOverlay extends Control:
	var _elapsed: float = 0.0
	const DURATION := 0.38

	func _process(delta: float) -> void:
		_elapsed += delta
		if _elapsed >= DURATION:
			queue_free()
			return
		queue_redraw()

	func _draw() -> void:
		if size.x < 24.0 or size.y < 24.0:
			return
		var prog := clampf(_elapsed / DURATION, 0.0, 1.0)
		var eased := 1.0 - pow(1.0 - prog, 2.2)
		var c := size * 0.5
		var max_r := Vector2(size.x, size.y).length() * 0.58
		var r := lerpf(28.0, max_r, eased)
		var fade := 1.0 - eased
		draw_arc(c, r, 0.0, TAU, 48, Color(0.96, 0.92, 0.82, fade * 0.48), 18.0 * fade + 2.0, true)
		draw_arc(c, r * 0.92, 0.0, TAU, 40, Color(0.84, 0.66, 0.30, fade * 0.62), 3.2 * fade + 0.8, true)
		draw_arc(c, r * 0.82, 0.0, TAU, 36, Color(0.16, 0.14, 0.12, fade * 0.28), 6.0 * fade + 1.0, true)
