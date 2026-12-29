extends "res://addons/cultivation_mode/town_mode_view.gd"

## Full-screen 2D Chengdu City host ("成都行旅 · 54坊市与水岸长卷") mounted cleanly
## inside Chapter1ModeView. Supports both 1-click start from the Initial UI and
## seamless round-trip travel from Shushan Mountain / Shanxia Town, plus 3D combat trials.

signal exit_requested(summary: Dictionary)
signal city_battle_requested(city_id: String)
signal city_story_requested(city_id: String)
signal open_build_requested()
signal open_shop_requested(city_id: String)
signal open_daily_trial_requested()
signal open_world_map_requested()
signal journey_action_requested(action_id: String)
signal ensemble_story_requested(scene_id: String)
signal open_chengdu_quests_requested(initial_tab: String)
signal chengdu_main_act_requested(act_id: String)
signal bashu_story_requested(view_id: String, backdrop_path: String)
signal bashu_battle_requested(view_id: String)

const AchDir := preload("res://scripts/chapter1/shushan_achievements_director.gd")
const ChengduBashuViews := preload("res://scripts/chapter1/chengdu_bashu_views_director.gd")
const CityParallaxCls := preload("res://scripts/chapter1/city_roam_parallax_overlay.gd")

const Book := preload("res://addons/cultivation_mode/shu_book_paper.gd")
const CityView := preload("res://addons/cultivation_mode/shu_release_city_view.gd")
const Districts := preload("res://addons/cultivation_mode/shu_chengdu_districts.gd")
const ChengduSession := preload("res://scripts/chapter1/chapter1_chengdu_session.gd")
const ChengduSound := preload("res://addons/cultivation_mode/shu_chengdu_sound.gd")
const OperaStage := preload("res://addons/cultivation_mode/shu_opera_stage.gd")
const WARM_PAPER := preload("res://addons/cultivation_mode/shu_warm_paper.gdshader")
const JOURNEY_FONT_PATH := "res://assets/fonts/ShuFirstJourneySerif.ttf"

var entered_from_campaign: bool = false
var opera_motion: bool = true

var _chengdu_sound: ChengduSound
var _city_view: Control
var _opera_clock: Dictionary = {}
var _opera_stage: Control
var _opera_cue_key: String = ""
var _exiting: bool = false
var _journey_banner: PanelContainer
var _bridge_escort_pending := false
var _city_chrome_enabled := true
var _night_ensemble_prompt: PanelContainer
var _night_prompt_dismissed: bool = false
var _chronicle_btn: Button
var _main_quest_bar: PanelContainer
var _bashu_spot_banner: PanelContainer
var _chengdu_quest_summary: Dictionary = {}
var _more_tools_btn: Button
var _more_tools_popover: PanelContainer
var _more_tools_box: VBoxContainer
var _parallax_overlay: CityParallaxCls

const CHENGDU_SECONDARY_TOOLS := [
	"ChengduBuildButton",
	"ChengduShopButton",
	"ChengduStoryEncounterButton",
	"ChengduEnsembleStoryButton",
	"ChengduEnsembleEmbersButton",
	"ChengduDailyBoardButton",
]
const CHENGDU_NARROW_TOOLS := [
	"CityJournalButton",
	"ChengduBattleTrialButton",
	"ChengduWorldMapButton",
	"ChengduExitHostButton",
]


func _init() -> void:
	edition_label = "0.9.41 · 成都行旅"
	save_base_dir = "user://shu_chengdu_city"
	catalog_path = "res://games/shu_release_catalog.json"


func _create_session(_pack: Dictionary) -> RefCounted:
	return ChengduSession.new()


static func _sharpen_font_file(ff: FontFile, embolden_strength: float = 0.11) -> void:
	if ff == null:
		return
	ff.hinting = TextServer.HINTING_NORMAL
	ff.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	ff.set_embolden(0, embolden_strength)


func _make_theme() -> Theme:
	var theme := super._make_theme()
	if theme.default_font != null:
		var font := theme.default_font.duplicate() as FontFile
		_sharpen_font_file(font)
		var fallbacks: Array[Font] = []
		for f_prev: Font in font.fallbacks:
			if f_prev != null and not fallbacks.has(f_prev):
				if f_prev is FontFile:
					_sharpen_font_file(f_prev as FontFile)
				fallbacks.append(f_prev)
		for p: String in [
			JOURNEY_FONT_PATH,
			"res://assets/fonts/ShuChapter1Serif.otf",
			"res://assets/fonts/ShuCultivationEngineSerif.ttf",
			"res://assets/fonts/ShuCultivationSwordSerif.ttf",
			"res://assets/fonts/ShuDemoSerif.ttf",
			"res://assets/fonts/ShuDialogueLabSerif.ttf",
			"res://assets/fonts/ShuChengduHUDSerif.ttf",
			"res://assets/fonts/ShuChengduDistrictSerif.ttf",
			"res://assets/fonts/ShuChengduFirstStreetSerif.ttf",
			"res://assets/fonts/ShuChengduSouthgateSerif.ttf",
			"res://assets/fonts/ShuChengduSerif.ttf",
			"res://assets/fonts/ShuHangzhouSerif.ttf",
		]:
			if ResourceLoader.exists(p):
				var f := load(p) as Font
				if f != null and not fallbacks.has(f):
					if f is FontFile:
						_sharpen_font_file(f as FontFile)
					fallbacks.append(f)
		font.fallbacks = fallbacks
		theme.default_font = font
	return theme


func _ready() -> void:
	_chengdu_sound = ChengduSound.new()
	_chengdu_sound.name = "ChengduSound"
	add_child(_chengdu_sound)
	super._ready()
	theme = _theme_resource
	if get_viewport() != null and not get_viewport().size_changed.is_connected(_sync_responsive_city_chrome):
		get_viewport().size_changed.connect(_sync_responsive_city_chrome)
	if not _catalog.is_empty() and bool(_catalog[0].get("ok", false)):
		var mode := "continue" if bool(_store.call("has_save", _catalog[0].pack)) else "new"
		_perform_launch(0, mode)


func _perform_launch(index: int, mode: String) -> void:
	super._perform_launch(index, mode)
	var cs := _session as ChengduSession
	if cs != null:
		cs.enter_chengdu_if_outside()
	_render()
	_refresh_night_ensemble_prompt()


func exploration_summary() -> Dictionary:
	var cs := _session as ChengduSession
	if cs != null:
		return cs.exploration_summary()
	return {"city": "chengdu", "visited_stops": 0, "stories_closed": 0, "journal_entries": 0}


func request_exit_host() -> void:
	if _exiting:
		return
	_exiting = true
	var cs := _session as ChengduSession
	if cs != null:
		if str(_snapshot().get("scene", "")) == "shanxia_town":
			cs.enter_chengdu_if_outside()
		if bool(cs.can_save()):
			_save_current()
	if _chengdu_sound != null:
		_chengdu_sound.sync_state({}, true, false)
	exit_requested.emit(exploration_summary())


func _render() -> void:
	if _exiting:
		return
	if _view_mode == "game" and _session != null:
		var state := _snapshot()
		var scene_id := str(state.get("scene", ""))
		# If player walked to "桥头 · 回集镇" (dock_exit -> shanxia_town), return back to Shushan cleanly!
		if scene_id == "shanxia_town":
			request_exit_host()
			return
		if Districts.contains(scene_id):
			if is_instance_valid(_city_view):
				_city_view.show_session()
				_inject_chengdu_hud_buttons()
				_refresh_chengdu_header_btn()
				_refresh_chengdu_main_quest_bar()
				_refresh_bashu_spot_banner()
				_sync_city_parallax_overlay()
				return
			if is_instance_valid(_town_walker):
				_town_walker.active = false
				_town_walker.cancel_walk()
			_town_walker = null
			if is_instance_valid(_screen):
				_screen.hide()
				_screen.queue_free()
				_screen = null
			_control_registry.clear()
			_stop_voice("city_travel", true)
			_city_view = CityView.new()
			_city_view.chapter_view = self
			_city_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			add_child(_city_view)
			_inject_chengdu_hud_buttons()
			_refresh_chengdu_header_btn()
			_refresh_chengdu_main_quest_bar()
			_refresh_bashu_spot_banner()
			_sync_city_parallax_overlay()
			return
	if is_instance_valid(_city_view):
		_city_view.hide()
		_city_view.process_mode = Node.PROCESS_MODE_DISABLED
		_city_view.queue_free()
		_city_view = null
	super._render()
	if _view_mode == "game" and _session != null and str(_snapshot().get("scene", "")) == "dye_court":
		_layout_dye_court_stage()
	if is_inside_tree():
		var phase := _infer_city_time_phase()
		for n: Node in get_tree().get_nodes_in_group("shu_city_player_actor"):
			if is_ancestor_of(n) and n.has_method("apply_city_lighting_profile"):
				n.call("apply_city_lighting_profile", "chengdu", phase)
		_refresh_chengdu_header_btn()
		_refresh_chengdu_main_quest_bar()
		_refresh_bashu_spot_banner()
	if _chengdu_sound != null:
		_chengdu_sound.sync_state(_snapshot() if _view_mode == "game" else {}, not _confirmation.is_empty(), false)
	_sync_city_parallax_overlay()


func _sync_city_parallax_overlay() -> void:
	if not is_inside_tree():
		return
	if _parallax_overlay == null or not is_instance_valid(_parallax_overlay):
		_parallax_overlay = CityParallaxCls.new()
		add_child(_parallax_overlay)
	else:
		move_child(_parallax_overlay, get_child_count() - 1)
	_parallax_overlay.configure("chengdu", _infer_city_time_phase(), self)


func _infer_city_time_phase() -> String:
	var st := _snapshot() if _session != null else {}
	var txt := "%s %s %s %s" % [str(st.get("scene", "")), str(st.get("hour", "")), str(st.get("time", "")), str(st.get("weather", ""))]
	if "雨" in txt or "rain" in txt:
		return "rain"
	if "夜" in txt or "子" in txt or "night" in txt:
		return "night"
	if "暮" in txt or "夕" in txt or "酉" in txt or "昏" in txt or "dusk" in txt:
		return "dusk"
	return "day"


func _inject_chengdu_hud_buttons() -> void:
	if not is_instance_valid(_city_view):
		return
	var tools := _city_view.get("_hud_tools") as HBoxContainer
	if tools == null or tools.has_node("ChengduMoreToolsButton"):
		return
	# The city rebuilds its tools on every district change. Never keep stale callbacks.
	if is_instance_valid(_more_tools_box):
		for old in _more_tools_box.get_children():
			_more_tools_box.remove_child(old)
			old.queue_free()
	var menu_btn := tools.find_child("CityMenuButton", true, false) as Button
	var insert_at := menu_btn.get_index() if menu_btn != null else tools.get_child_count()

	var battle_btn: Button = _city_view.call("_make_button", "锦江试锋", "ChengduBattleTrialButton", func() -> void:
		city_battle_requested.emit("chengdu")
	, false) as Button
	battle_btn.tooltip_text = "进入 3D HD-2D 万里桥畔立体战棋切磋（剑心行囊配装与经脉实时生效）"
	battle_btn.add_theme_color_override("font_color", Color("#74281f"))
	tools.add_child(battle_btn)
	tools.move_child(battle_btn, insert_at)
	insert_at += 1

	var sum_c := _quest_summary()
	var chron_btn: Button = _city_view.call("_make_button", "★ 成都志 %d/5·%d/10" % [int(sum_c.get("main_cleared", 0)), int(sum_c.get("both_done", 0))], "ChengduChronicleButton", func() -> void:
		open_chengdu_quests_requested.emit("main")
	, false) as Button
	chron_btn.tooltip_text = "打开锦官成都总志，游览城志五幕、支线奇遇与巴蜀十景。"
	chron_btn.add_theme_color_override("font_color", Color("#7d2e20"))
	_chronicle_btn = chron_btn
	tools.add_child(chron_btn)
	tools.move_child(chron_btn, insert_at)
	insert_at += 1

	var build_btn: Button = _city_view.call("_make_button", "剑心[K]", "ChengduBuildButton", func() -> void:
		open_build_requested.emit()
	, false) as Button
	build_btn.tooltip_text = "打开「剑心·行囊」查看经脉、名剑、信物与剑匣"
	tools.add_child(build_btn)
	tools.move_child(build_btn, insert_at)
	insert_at += 1

	var shop_btn: Button = _city_view.call("_make_button", "行商铺面", "ChengduShopButton", func() -> void:
		open_shop_requested.emit("chengdu")
	, false) as Button
	shop_btn.tooltip_text = "锦官城药铺、铁匠铺与茶馆：用钱文买下药散续备、剑穗与赠礼"
	tools.add_child(shop_btn)
	tools.move_child(shop_btn, insert_at)
	insert_at += 1

	var story_btn: Button = _city_view.call("_make_button", "★ 城中偶遇", "ChengduStoryEncounterButton", func() -> void:
		city_story_requested.emit("chengdu")
	, false) as Button
	story_btn.tooltip_text = "探访成都万里桥与蜀锦古织坊偶遇故事，寻得「锦江断流剑」与名器「蜀锦云织袍」"
	story_btn.add_theme_color_override("font_color", Color("#8a2b1c"))
	tools.add_child(story_btn)
	tools.move_child(story_btn, insert_at)
	insert_at += 1

	var ens_btn: Button = _city_view.call("_make_button", "◆ 锦里夜话", "ChengduEnsembleStoryButton", func() -> void:
		ensemble_story_requested.emit("story_ensemble_wanli_scabbard")
	, false) as Button
	ens_btn.tooltip_text = "醉仙居老灶火锅围炉：开启群像合演《万里桥典鞘换酒》"
	ens_btn.add_theme_color_override("font_color", Color("#5e241b"))
	tools.add_child(ens_btn)
	tools.move_child(ens_btn, insert_at)
	insert_at += 1

	var emb_btn: Button = _city_view.call("_make_button", "◆ 青城残火", "ChengduEnsembleEmbersButton", func() -> void:
		ensemble_story_requested.emit("story_ensemble_qingcheng_embers")
	, false) as Button
	emb_btn.tooltip_text = "蜀山夜雨旧卷重提：开启群像合演《青城残火夜》"
	emb_btn.add_theme_color_override("font_color", Color("#2c3846"))
	tools.add_child(emb_btn)
	tools.move_child(emb_btn, insert_at)
	insert_at += 1

	var board_btn: Button = _city_view.call("_make_button", "江湖试剑榜", "ChengduDailyBoardButton", func() -> void:
		open_daily_trial_requested.emit()
	, false) as Button
	board_btn.tooltip_text = "茶肆江湖试剑榜：查看今日「每日蜀山试剑帖」高分与开帖迎战"
	board_btn.add_theme_color_override("font_color", Color("#2d6355"))
	tools.add_child(board_btn)
	tools.move_child(board_btn, insert_at)
	insert_at += 1

	var map_btn: Button = _city_view.call("_make_button", "山河舆图", "ChengduWorldMapButton", func() -> void:
		open_world_map_requested.emit()
	, false) as Button
	map_btn.tooltip_text = "展开宋代山河大地图，点击任一州府山门即可跨城前往"
	map_btn.add_theme_color_override("font_color", Color("#1f5a47"))
	tools.add_child(map_btn)
	tools.move_child(map_btn, insert_at)
	insert_at += 1

	var exit_lbl := "返蜀山集镇" if entered_from_campaign else "返回主界面"
	var exit_btn: Button = _city_view.call("_make_button", exit_lbl, "ChengduExitHostButton", request_exit_host, false) as Button
	exit_btn.tooltip_text = "保存成都行旅进度并" + exit_lbl
	tools.add_child(exit_btn)
	tools.move_child(exit_btn, insert_at)
	insert_at += 1

	var more_btn: Button = _city_view.call("_make_button", "更多 ·", "ChengduMoreToolsButton", func() -> void:
		if is_instance_valid(_more_tools_popover):
			_more_tools_popover.visible = not _more_tools_popover.visible
	, false) as Button
	more_btn.visible = false
	more_btn.add_theme_color_override("font_color", Color("#2b4b63"))
	_more_tools_btn = more_btn
	tools.add_child(more_btn)
	tools.move_child(more_btn, insert_at)

	if not is_instance_valid(_more_tools_popover):
		var pop := PanelContainer.new()
		pop.name = "ChengduMoreToolsPopover"
		pop.visible = false
		pop.anchor_left = 1.0
		pop.anchor_right = 1.0
		pop.anchor_top = 0.0
		pop.anchor_bottom = 0.0
		pop.offset_left = -216
		pop.offset_right = -12
		pop.offset_top = 56
		pop.offset_bottom = 340
		pop.z_index = 65
		var pst := StyleBoxFlat.new()
		pst.bg_color = Color(0.97, 0.94, 0.86, 0.96)
		pst.border_color = Color("#b8893a")
		pst.set_border_width_all(2)
		pst.set_corner_radius_all(8)
		pst.set_content_margin_all(8)
		pop.add_theme_stylebox_override("panel", pst)
		var scroll := ScrollContainer.new()
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.follow_focus = true
		pop.add_child(scroll)
		var box := VBoxContainer.new()
		box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		box.add_theme_constant_override("separation", 6)
		scroll.add_child(box)
		if _theme_resource != null:
			pop.theme = _theme_resource
		add_child(pop)
		_more_tools_popover = pop
		_more_tools_box = box

	_city_view.call_deferred("_layout_chrome")
	_sync_responsive_city_chrome()


func _sync_responsive_city_chrome() -> void:
	if _exiting or not is_inside_tree() or get_viewport() == null:
		return
	var vp := get_viewport().get_visible_rect().size
	if vp.x <= 0.0:
		return
	var compact := vp.x < 1520.0
	var narrow := vp.x < 760.0
	if is_instance_valid(_city_view):
		var tools := _city_view.get("_hud_tools") as HBoxContainer
		if tools != null and is_instance_valid(_more_tools_box) and is_instance_valid(_more_tools_btn):
			_more_tools_btn.visible = compact
			if not compact:
				_more_tools_popover.hide()
			_more_tools_popover.offset_top = 116 if vp.x < 1120 else 68
			_more_tools_popover.offset_bottom = minf(vp.y - 12, _more_tools_popover.offset_top + (516 if narrow else 316))
			for bname: String in CHENGDU_SECONDARY_TOOLS + CHENGDU_NARROW_TOOLS:
				var folded := compact if bname in CHENGDU_SECONDARY_TOOLS else narrow
				var from_box: BoxContainer = tools if folded else _more_tools_box
				var b := from_box.get_node_or_null(bname) as Button
				if b == null:
					continue
				b.reparent(_more_tools_box if folded else tools, false)
				b.size_flags_horizontal = Control.SIZE_EXPAND_FILL if folded else Control.SIZE_SHRINK_CENTER
				if not folded:
					tools.move_child(b, 1 if bname == "CityJournalButton" else _more_tools_btn.get_index())
			for b: Button in tools.get_children():
				b.add_theme_font_size_override("font_size", 16 if narrow else 18)
			var trial := ui_control("ChengduBattleTrialButton") as Button
			if is_instance_valid(trial):
				trial.visible = not _bridge_escort_pending
			_refresh_chengdu_header_btn()
			_city_view.call_deferred("_layout_chrome")

	if is_instance_valid(_main_quest_bar):
		_main_quest_bar.offset_left = 12 if narrow else 18
		_main_quest_bar.offset_right = 12 + minf(612.0, vp.x - 24.0) if narrow else minf(630.0, vp.x - 24.0)
	if is_instance_valid(_bashu_spot_banner):
		_bashu_spot_banner.offset_left = 12 if narrow else 18
		_bashu_spot_banner.offset_right = 12 + minf(572.0, vp.x - 24.0) if narrow else minf(590.0, vp.x - 24.0)
	_layout_journey_controls(vp)


func set_city_chrome_enabled(enabled: bool) -> void:
	_city_chrome_enabled = enabled
	if not enabled and is_instance_valid(_more_tools_popover):
		_more_tools_popover.hide()
	_layout_journey_controls(get_viewport_rect().size)


func _layout_journey_controls(vp: Vector2) -> void:
	var pill := get_node_or_null("CityCompanionBanterPill") as PanelContainer
	var show_hud := _city_chrome_enabled and str(_snapshot().get("phase", "")) == "ready"
	for item in [_journey_banner, _bashu_spot_banner, _night_ensemble_prompt, pill]:
		if is_instance_valid(item):
			item.visible = show_hud
	if is_instance_valid(_main_quest_bar):
		_main_quest_bar.visible = show_hud and not _bridge_escort_pending
	if not is_instance_valid(_journey_banner):
		return
	# Anchor the actual minimum height, including wrapped text, above the bottom edge.
	_journey_banner.offset_left = 12
	_journey_banner.offset_right = minf(vp.x - 12, 466)
	_journey_banner.offset_top = -14
	_journey_banner.offset_bottom = -14
	if not is_instance_valid(pill):
		return
	var stacked := vp.x < 770
	pill.grow_vertical = Control.GROW_DIRECTION_END if stacked else Control.GROW_DIRECTION_BEGIN
	pill.set_anchors_preset(Control.PRESET_TOP_RIGHT if stacked else Control.PRESET_BOTTOM_RIGHT)
	pill.offset_left = -minf(vp.x - (12 if stacked else 478), 446)
	pill.offset_right = -12
	var edge := -88 if is_instance_valid(_night_ensemble_prompt) else -14
	if stacked:
		edge = 118
		if is_instance_valid(_main_quest_bar) and _main_quest_bar.visible:
			edge = ceili(_main_quest_bar.get_rect().end.y) + 10
	pill.offset_top = edge
	pill.offset_bottom = edge


func _layout_dye_court_stage() -> void:
	if not is_instance_valid(_screen) or not is_instance_valid(_scene_surface):
		return
	var bg := _scene_surface.get_node_or_null("SceneBackground") as CanvasItem
	if bg != null:
		var flags: Dictionary = _snapshot().get("flags", {})
		var dusk := 0.73 if bool(flags.get("opera_shown", false)) and not bool(flags.get("opera_returned", false)) else 0.0
		_finish_scene_paper(bg, 0.0, dusk)
	var tone := _scene_surface.get_node_or_null("SceneTone") as CanvasItem
	if tone != null:
		tone.hide()
	add_opera_stage(_scene_surface, null)

	if is_instance_valid(_left_column):
		_left_column.hide()
	var right_col := _right_column
	if is_instance_valid(right_col):
		right_col.custom_minimum_size.x = 220


func _build_header() -> PanelContainer:
	var panel := super._build_header()
	if _view_mode == "game" and _session != null and str(_snapshot().get("scene", "")) == "dye_court":
		var top_row := panel.find_child("HeaderTopRow", true, false) as HBoxContainer
		if top_row != null and top_row.find_child("ChengduExitHostButton", true, false) == null:
			var map_btn := _make_button("山河舆图", "ChengduWorldMapButton", func() -> void:
				open_world_map_requested.emit()
			, false)
			map_btn.tooltip_text = "展开宋代山河大地图，点击任一州府山门即可跨城前往"
			map_btn.add_theme_color_override("font_color", Color("#1f5a47"))
			top_row.add_child(map_btn)
			var exit_lbl := "返蜀山集镇" if entered_from_campaign else "返回主界面"
			var exit_btn := _make_button(exit_lbl, "ChengduExitHostButton", request_exit_host, false)
			top_row.add_child(exit_btn)
	return panel


func add_opera_stage(surface: Control, city: Control) -> void:
	var state := _snapshot()
	var event: Dictionary = state.get("event", {})
	var beat := str(event.get("node", ""))
	var key := "%s/%s" % [str(state.get("run_id", "")), str(state.get("revision", -1))]
	var place := "%s/%s" % [str(state.get("run_id", "")), str(state.get("scene", ""))]
	var shot := "%s/%s/%s" % [place, str(event.get("id", "")), OperaStage.performance_beat(beat)]
	if _opera_clock.get("shot", "") != shot:
		var ambient := float(_opera_clock.get("ambient_elapsed", 0.0)) if _opera_clock.get("place", "") == place else 0.0
		_opera_clock = {"shot": shot, "place": place, "elapsed": 0.0, "ambient_elapsed": ambient}
	var staging := OperaStage.new()
	staging.name = "OperaStage"
	staging.cue_reached.connect(_play_opera_cue.bind(key, staging))
	staging.setup(surface, state, city, opera_motion, _opera_clock)
	_opera_stage = staging


func _finish_scene_paper(canvas: CanvasItem, portrait: float, dusk := 0.0) -> void:
	var finish := ShaderMaterial.new()
	finish.shader = WARM_PAPER
	finish.set_shader_parameter("portrait", portrait)
	finish.set_shader_parameter("dusk", dusk)
	canvas.material = finish


func _play_opera_cue(cue: StringName, key: String, staging: Control) -> void:
	var state := _snapshot()
	if staging != _opera_stage or key != "%s/%s" % [str(state.get("run_id", "")), str(state.get("revision", -1))] or key == _opera_cue_key:
		return
	_opera_cue_key = key
	if _voice_player != null and bool(_voice_player.call("is_voice_enabled")) and cue == &"opening_gong" and _chengdu_sound != null:
		_chengdu_sound.play_shadow_gong()


func city_growth_hud_text() -> String:
	var cs := _session as ChengduSession
	if cs == null:
		return ""
	var readout := cs.city_growth_hud()
	var parts: Array[String] = []
	var receipt: Dictionary = readout.get("cost_receipt", {})
	if not receipt.is_empty():
		parts.append(str(receipt.get("action_label", "")) + " · " + _receipt_summary(receipt))
	var clues: Array[String] = []
	for clue: Dictionary in readout.get("clues", []):
		clues.append(str(clue.get("label", "")))
	if not clues.is_empty():
		parts.append("见闻 · " + "、".join(clues))
	return "  ".join(parts)


func _next_step() -> String:
	var f: Dictionary = _snapshot().get("flags", {})
	if bool(f.get("opera_returned", false)):
		return "成都 · 首街与五十四坊市皆可漫步寻访，或点右上「锦江试锋」切磋。"
	if bool(f.get("opera_shown", false)):
		return "出染巷往面摊还凳，也可按 [M] 开成都舆图漫游全城。"
	return "沿万里桥逛逛成都五十四坊市；点空地行走，点人物交谈，右上「返山」随时回蜀山。"


func play_journal_sound() -> void:
	if _chengdu_sound != null:
		_chengdu_sound.play_journal()


func _voice_toggle_text() -> String:
	return "声音：开" if (_voice_player != null and bool(_voice_player.call("is_voice_enabled"))) else "声音：关"


func _toggle_voice() -> void:
	if _chengdu_sound != null and _voice_player != null:
		_chengdu_sound.set_enabled(not bool(_voice_player.call("is_voice_enabled")))
	super._toggle_voice()


func audit_snapshot() -> Dictionary:
	if is_instance_valid(_city_view):
		return _city_view.audit_snapshot()
	return super.audit_snapshot()


func ui_control(control_name: String) -> Control:
	if is_instance_valid(_city_view):
		var c := _city_view.ui_control(control_name) as Control
		if c != null:
			return c
	return super.ui_control(control_name)


func set_journey_banner(info: Dictionary) -> void:
	if is_instance_valid(_journey_banner):
		if _journey_banner.get_parent() != null:
			_journey_banner.get_parent().remove_child(_journey_banner)
		_journey_banner.queue_free()
		_journey_banner = null
	_bridge_escort_pending = str(info.get("next_id", "")) == "_journey_city_battle_chengdu"
	if info.is_empty():
		_sync_responsive_city_chrome()
		return
	var display := info.duplicate()
	if _bridge_escort_pending:
		display["steps"] = ["击退唐震和弓手，护船家与货船靠岸。\n松院看落点，问天断蓄势。避开箭路，破轰天雷。"]
		display["heroine_hint"] = ""
		display["next_label"] = "万里桥护船战 ▶"
	elif not str(info.get("heroine_hint", "")).is_empty():
		display["heroine_hint"] = "也可到锦里醉仙居结识祝红缨。"
	var DirectorCls := preload("res://scripts/chapter1/chapter1_full_journey_director.gd")
	_journey_banner = DirectorCls.build_city_campaign_banner(
		display,
		false,
		func() -> void: city_story_requested.emit("chengdu"),
		func(aid: String) -> void: journey_action_requested.emit(aid)
	)
	_journey_banner.theme = _theme_resource
	_journey_banner.grow_vertical = Control.GROW_DIRECTION_BEGIN
	for line: Label in _journey_banner.find_children("*", "Label", true, false):
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for chip: Button in _journey_banner.find_children("BannerScenicBtn_*", "Button", true, false):
		chip.custom_minimum_size = Vector2(0, 34)
	var story := _journey_banner.find_child("BannerCityStoryBtn", true, false) as Button
	if _bridge_escort_pending and not bool(info.get("heroine_met", false)):
		story.text = "结识红缨"
		story.tooltip_text = str(info.get("heroine_hint", ""))
	var next := _journey_banner.find_child("BannerNextBattleBtn", true, false) as Button
	if next != null:
		next.custom_minimum_size.y = 44
	add_child(_journey_banner)
	_sync_responsive_city_chrome()


func _refresh_night_ensemble_prompt() -> void:
	if is_instance_valid(_night_ensemble_prompt):
		if _night_ensemble_prompt.get_parent() != null:
			_night_ensemble_prompt.get_parent().remove_child(_night_ensemble_prompt)
		_night_ensemble_prompt.queue_free()
		_night_ensemble_prompt = null
	if _exiting or _night_prompt_dismissed or _session == null:
		return
	var viewed := AchDir.load_records().get("theatre_scenes_viewed", []) as Array
	var target_sid := ""
	var prompt_txt := ""
	if not ("story_ensemble_wanli_scabbard" in viewed):
		target_sid = "story_ensemble_wanli_scabbard"
		prompt_txt = "◆ 锦里雪夜炉火亮起 · 初遇《万里桥典鞘换酒》 ▶"
	elif not ("story_ensemble_qingcheng_embers" in viewed):
		target_sid = "story_ensemble_qingcheng_embers"
		prompt_txt = "◆ 蜀山夜雨旧卷重提 · 初遇《青城残火夜》 ▶"
	if target_sid.is_empty():
		return
	var fl := _snapshot().get("flags", {}) as Dictionary
	var phase := _infer_city_time_phase()
	if not (phase in ["dusk", "night", "rain"] or bool(fl.get("opera_shown", false))):
		return
	var p := PanelContainer.new()
	p.name = "ChengduNightEnsemblePrompt"
	p.anchor_left = 1.0
	p.anchor_right = 1.0
	p.anchor_top = 1.0
	p.anchor_bottom = 1.0
	p.offset_left = -430
	p.offset_right = -16
	p.offset_top = -76
	p.offset_bottom = -16
	p.z_index = 42
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.11, 0.08, 0.07, 0.92)
	st.border_color = Color("#d8b668")
	st.set_border_width_all(2)
	st.set_corner_radius_all(8)
	st.set_content_margin_all(8)
	p.add_theme_stylebox_override("panel", st)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	p.add_child(row)
	var trigger_b := Button.new()
	trigger_b.name = "ChengduNightEnsembleTriggerBtn"
	trigger_b.text = prompt_txt
	trigger_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	trigger_b.add_theme_font_size_override("font_size", 14)
	trigger_b.add_theme_color_override("font_color", Color("#ffe7a3"))
	trigger_b.pressed.connect(func() -> void: ensemble_story_requested.emit(target_sid))
	row.add_child(trigger_b)
	var skip_b := Button.new()
	skip_b.name = "ChengduNightEnsembleSkipBtn"
	skip_b.text = "暂缓"
	skip_b.add_theme_font_size_override("font_size", 13)
	skip_b.pressed.connect(func() -> void:
		_night_prompt_dismissed = true
		_refresh_night_ensemble_prompt()
	)
	row.add_child(skip_b)
	if _theme_resource != null:
		p.theme = _theme_resource
	add_child(p)
	_night_ensemble_prompt = p


func set_chengdu_quest_summary(summary: Dictionary) -> void:
	_chengdu_quest_summary = summary.duplicate(true)
	if is_inside_tree() and not _exiting:
		_refresh_chengdu_header_btn()
		_refresh_chengdu_main_quest_bar()
		_refresh_bashu_spot_banner()


func _quest_summary() -> Dictionary:
	return _chengdu_quest_summary if not _chengdu_quest_summary.is_empty() else ChengduBashuViews.chengdu_quest_summary()


func resolve_scene_backdrop(scene_id: String) -> String:
	if scene_id.is_empty():
		return ""
	var d_info: Variant = Districts.layout().get("districts", {}).get(scene_id, {})
	if d_info is Dictionary and not str((d_info as Dictionary).get("background", "")).is_empty():
		return str((d_info as Dictionary).get("background", ""))
	return ""


func visit_bashu_view(view_id: String) -> void:
	var item := ChengduBashuViews.view_by_id(view_id)
	var cs := _session as ChengduSession
	if item.is_empty() or cs == null:
		return
	var target_scene := str(item.get("scene_id", ""))
	var res := cs.jump_to_district(target_scene)
	if bool(res.get("ok", false)):
		_render()


func _refresh_chengdu_header_btn() -> void:
	if is_instance_valid(_chronicle_btn):
		var sum := _quest_summary()
		_chronicle_btn.text = "★ 成都志 %d/5·%d/10" % [int(sum.get("main_cleared", 0)), int(sum.get("both_done", 0))]
		if get_viewport_rect().size.x < 760.0:
			_chronicle_btn.text = "成都志"


func _refresh_chengdu_main_quest_bar() -> void:
	if is_instance_valid(_main_quest_bar):
		if _main_quest_bar.get_parent() != null:
			_main_quest_bar.get_parent().remove_child(_main_quest_bar)
		_main_quest_bar.queue_free()
		_main_quest_bar = null
	if _exiting or _session == null:
		return
	var sum := _quest_summary()
	var m_done := int(sum.get("main_cleared", 0))
	var m_tot := int(sum.get("main_total", ChengduBashuViews.CHENGDU_MAIN_ACTS.size()))
	var s_done := int(sum.get("side_cleared", 0))
	var s_tot := int(sum.get("side_total", ChengduBashuViews.CHENGDU_SIDE_QUESTS.size()))
	var next_id := str(sum.get("next_main_act_id", ""))

	var p := PanelContainer.new()
	p.name = "ChengduMainQuestBar"
	p.anchor_left = 0.0
	p.anchor_right = 0.0
	p.anchor_top = 0.0
	p.anchor_bottom = 0.0
	p.offset_left = 18
	p.offset_right = 630
	p.offset_top = 118
	p.offset_bottom = 166
	p.z_index = 42
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.97, 0.94, 0.86, 0.94)
	st.border_color = Color("#8c2d23") if next_id != "" else Color("#2d6355")
	st.set_border_width_all(2)
	st.set_corner_radius_all(8)
	st.set_content_margin_all(8)
	p.add_theme_stylebox_override("panel", st)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	p.add_child(row)

	var info_l := Label.new()
	var bar_tag := "◇ 成都城志" if entered_from_campaign else "★ 成都主线"
	if next_id != "":
		var act := ChengduBashuViews.main_act_by_id(next_id)
		var step_verb := "可选：" if entered_from_campaign else "下一步："
		info_l.text = "%s %d/%d · %s%s" % [bar_tag, m_done, m_tot, step_verb, str(act.get("title", next_id))]
	else:
		info_l.text = "%s %d/%d 已圆满 · 支线 %d/%d · 巴蜀风物 %d/10" % [bar_tag, m_done, m_tot, s_done, s_tot, int(sum.get("both_done", 0))]
	info_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_l.add_theme_font_size_override("font_size", 14 if (get_viewport() != null and get_viewport().get_visible_rect().size.x < 720.0) else 15)
	info_l.add_theme_color_override("font_color", Color("#2a2016"))
	row.add_child(info_l)

	if next_id != "":
		var adv_btn := _make_button("推进此幕", "MainQuestAdvanceBtn", func() -> void:
			chengdu_main_act_requested.emit(next_id)
		, false)
		adv_btn.add_theme_color_override("font_color", Color("#8c2d23"))
		row.add_child(adv_btn)

	var all_btn := _make_button("主/支线总志", "MainQuestChronicleBtn", func() -> void:
		open_chengdu_quests_requested.emit("main" if next_id != "" else "side")
	, false)
	all_btn.add_theme_color_override("font_color", Color("#1e5b47"))
	row.add_child(all_btn)

	if _theme_resource != null:
		p.theme = _theme_resource
	add_child(p)
	_main_quest_bar = p
	p.resized.connect(func() -> void: _layout_journey_controls(get_viewport_rect().size))
	_sync_responsive_city_chrome()


func _refresh_bashu_spot_banner() -> void:
	if is_instance_valid(_bashu_spot_banner):
		if _bashu_spot_banner.get_parent() != null:
			_bashu_spot_banner.get_parent().remove_child(_bashu_spot_banner)
		_bashu_spot_banner.queue_free()
		_bashu_spot_banner = null
	if _exiting or _session == null:
		return
	var cur_sid := str(_snapshot().get("scene", ""))
	var view := ChengduBashuViews.view_for_chengdu_scene(cur_sid)
	if view.is_empty():
		return
	var vid := str(view.get("id", ""))
	var vname := str(view.get("name", ""))
	var sum := _quest_summary()
	var s_done := bool((sum.get("stories", {}) as Dictionary).get(vid, false))
	var b_done := bool((sum.get("battles", {}) as Dictionary).get(vid, false))
	var backdrop := resolve_scene_backdrop(cur_sid)

	var p := PanelContainer.new()
	p.name = "ChengduBashuSpotBanner"
	p.anchor_left = 0.0
	p.anchor_right = 0.0
	p.anchor_top = 0.0
	p.anchor_bottom = 0.0
	p.offset_left = 18
	p.offset_right = 590
	p.offset_top = 172
	p.offset_bottom = 220
	p.z_index = 42
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.96, 0.92, 0.82, 0.94)
	st.border_color = Color("#b8893a")
	st.set_border_width_all(2)
	st.set_corner_radius_all(8)
	st.set_content_margin_all(8)
	p.add_theme_stylebox_override("panel", st)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	p.add_child(row)

	var info_l := Label.new()
	info_l.text = "◆ 巴蜀风物 · %s（剧情%s · 试剑%s）" % [vname, "✓" if s_done else "未阅", "✓" if b_done else "未破"]
	info_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_l.add_theme_font_size_override("font_size", 14 if (get_viewport() != null and get_viewport().get_visible_rect().size.x < 720.0) else 15)
	info_l.add_theme_color_override("font_color", Color("#2a2016"))
	row.add_child(info_l)

	var s_btn := _make_button("★ 本景剧情", "BashuSpotStoryBtn", func() -> void:
		bashu_story_requested.emit(vid, backdrop)
	, false)
	s_btn.add_theme_color_override("font_color", Color("#1e5b47"))
	row.add_child(s_btn)

	var b_btn := _make_button("★ 本景试剑", "BashuSpotBattleBtn", func() -> void:
		bashu_battle_requested.emit(vid)
	, false)
	b_btn.add_theme_color_override("font_color", Color("#8a281d"))
	row.add_child(b_btn)

	if _theme_resource != null:
		p.theme = _theme_resource
	add_child(p)
	_bashu_spot_banner = p
	_sync_responsive_city_chrome()
