extends "res://addons/cultivation_mode/shu_hangzhou_mode_view.gd"

## Full-screen 2D Hangzhou City host ("杭州行旅 · 临安舆图54地与百位居民")
## mounted cleanly inside Chapter1ModeView. Supports 1-click entry from Initial UI
## or Shushan travel, plus launching 3D HD-2D tactical sword duels at West Lake.

signal exit_requested(summary: Dictionary)
signal city_battle_requested(city_id: String)
signal city_story_requested(city_id: String)
signal open_build_requested()
signal open_shop_requested(city_id: String)
signal open_daily_trial_requested()
signal open_world_map_requested()
signal journey_action_requested(action_id: String)
signal ensemble_story_requested(scene_id: String)
signal open_westlake_ten_views_requested()
signal open_hangzhou_quests_requested(initial_tab: String)
signal hangzhou_main_act_requested(act_id: String)
signal westlake_story_requested(view_id: String, backdrop_path: String)
signal westlake_battle_requested(view_id: String)

const AchDir := preload("res://scripts/chapter1/shushan_achievements_director.gd")
const WestLakeTenViews := preload("res://scripts/chapter1/westlake_ten_views_director.gd")
const CityParallaxCls := preload("res://scripts/chapter1/city_roam_parallax_overlay.gd")

var entered_from_campaign: bool = false
var _exiting: bool = false
var _journey_banner: PanelContainer
var _night_ensemble_prompt: PanelContainer
var _night_prompt_dismissed: bool = false
var _westlake_spot_banner: PanelContainer
var _ten_views_btn: Button
var _atlas_ten_view_box: PanelContainer
var _main_quest_bar: PanelContainer
var _hangzhou_quest_summary: Dictionary = {}
var _hz_tools_row: HBoxContainer
var _more_tools_btn: Button
var _more_tools_popover: PanelContainer
var _more_tools_box: VBoxContainer
var _parallax_overlay: CityParallaxCls

const HANGZHOU_SECONDARY_TOOLS := [
	"HangzhouBuildButton",
	"HangzhouShopButton",
	"HangzhouStoryEncounterButton",
	"HangzhouEnsembleStoryButton",
	"HangzhouEnsembleDualButton",
	"HangzhouDailyBoardButton",
]


func _init() -> void:
	edition_label = "0.1.34 · 杭州行旅"
	save_base_dir = "user://shu_hangzhou_city"
	catalog_path = "res://games/shu_hangzhou_catalog.json"


func _ready() -> void:
	super._ready()
	theme = _theme_resource
	if get_viewport() != null and not get_viewport().size_changed.is_connected(_sync_responsive_city_chrome):
		get_viewport().size_changed.connect(_sync_responsive_city_chrome)


func _render() -> void:
	super._render()
	if is_inside_tree():
		var phase := _infer_city_time_phase()
		for n: Node in get_tree().get_nodes_in_group("shu_city_player_actor"):
			if is_ancestor_of(n) and n.has_method("apply_city_lighting_profile"):
				n.call("apply_city_lighting_profile", "hangzhou", phase)
		_refresh_westlake_header_btn()
		_refresh_westlake_spot_banner()
		_refresh_hangzhou_main_quest_bar()
		_refresh_atlas_ten_view_box()
		_refresh_night_ensemble_prompt()
		_sync_city_parallax_overlay()


func _sync_city_parallax_overlay() -> void:
	if not is_inside_tree():
		return
	if _parallax_overlay == null or not is_instance_valid(_parallax_overlay):
		_parallax_overlay = CityParallaxCls.new()
		add_child(_parallax_overlay)
	else:
		move_child(_parallax_overlay, get_child_count() - 1)
	_parallax_overlay.configure("hangzhou", _infer_city_time_phase(), self)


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


static func _sharpen_font_file(ff: FontFile, embolden_strength: float = 0.11) -> void:
	if ff == null:
		return
	ff.hinting = TextServer.HINTING_NORMAL
	ff.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	ff.set_embolden(0, embolden_strength)


func _make_theme() -> Theme:
	var result := super._make_theme()
	if result != null and result.default_font != null:
		var base := result.default_font.duplicate() as Font
		if base is FontFile:
			_sharpen_font_file(base as FontFile)
		var fallbacks: Array[Font] = [base]
		for f_prev: Font in base.fallbacks:
			if f_prev != null and not fallbacks.has(f_prev):
				if f_prev is FontFile:
					_sharpen_font_file(f_prev as FontFile)
				fallbacks.append(f_prev)
		for p: String in [
			"res://assets/fonts/ShuHangzhouSerif.ttf",
			"res://assets/fonts/ShuHupaoSerif.ttf",
			"res://assets/fonts/ShuJiuxiSerif.ttf",
			"res://assets/fonts/ShuChapter1Serif.otf",
			"res://assets/fonts/ShuCultivationEngineSerif.ttf",
			"res://assets/fonts/ShuCultivationSwordSerif.ttf",
			"res://assets/fonts/ShuDemoSerif.ttf",
			"res://assets/fonts/ShuDialogueLabSerif.ttf",
			"res://assets/fonts/ShuFirstJourneySerif.ttf",
			"res://assets/fonts/ShuChengduDistrictSerif.ttf",
			"res://assets/fonts/ShuChengduHUDSerif.ttf",
			"res://assets/fonts/ShuChengduSouthgateSerif.ttf",
		]:
			if ResourceLoader.exists(p):
				var f := load(p) as Font
				if f != null and not fallbacks.has(f):
					if f is FontFile:
						_sharpen_font_file(f as FontFile)
					fallbacks.append(f)
		var f_primary := HANGZHOU_TYPEFACE.duplicate() as FontFile
		_sharpen_font_file(f_primary)
		f_primary.fallbacks = fallbacks
		result.default_font = f_primary
	return result


func _build_header() -> PanelContainer:
	var panel := super._build_header()
	if _view_mode == "game" and _session != null and panel.get_child_count() > 0:
		var rows := panel.get_child(0)
		if rows != null and rows.get_child_count() > 0 and rows.get_child(0) is HBoxContainer:
			var row := rows.get_child(0) as HBoxContainer
			var menu_btn := row.find_child("CityMenuButton", true, false) as Button
			var insert_at := menu_btn.get_index() if menu_btn != null else row.get_child_count()

			if row.find_child("HangzhouBattleTrialButton", true, false) == null:
				var battle_btn := _make_button("★ 西湖试剑", "HangzhouBattleTrialButton", func() -> void:
					city_battle_requested.emit("hangzhou")
				, _input_busy or _is_performing())
				battle_btn.tooltip_text = "开启 3D HD-2D 西湖烟雨竹径试剑（剑心行囊配装实时生效）"
				battle_btn.add_theme_color_override("font_color", Color("#74281f"))
				row.add_child(battle_btn)
				row.move_child(battle_btn, insert_at)
				insert_at += 1

			if row.find_child("HangzhouWestLakeTenViewsButton", true, false) == null:
				var sum_w := _quest_summary()
				var tv_btn := _make_button("★ 杭州志 %d/5 · 十景%d/10" % [int(sum_w.get("main_cleared", 0)), int(sum_w.get("both_done", 0))], "HangzhouWestLakeTenViewsButton", func() -> void:
					open_hangzhou_quests_requested.emit("main")
				, _input_busy or _is_performing())
				tv_btn.tooltip_text = "打开「临安杭州总志」：五幕主线剧情与决战、十一卷红颜支线、西湖十景"
				tv_btn.add_theme_color_override("font_color", Color("#7d2e20"))
				_ten_views_btn = tv_btn
				row.add_child(tv_btn)
				row.move_child(tv_btn, insert_at)
				insert_at += 1
			else:
				_ten_views_btn = row.find_child("HangzhouWestLakeTenViewsButton", true, false) as Button

			if row.find_child("HangzhouBuildButton", true, false) == null:
				var build_btn := _make_button("剑心[K]", "HangzhouBuildButton", func() -> void:
					open_build_requested.emit()
				, _input_busy or _is_performing())
				build_btn.tooltip_text = "打开「剑心·行囊」查看经脉、名剑、信物与剑匣"
				row.add_child(build_btn)
				row.move_child(build_btn, insert_at)
				insert_at += 1

			if row.find_child("HangzhouShopButton", true, false) == null:
				var shop_btn := _make_button("行商铺面", "HangzhouShopButton", func() -> void:
					open_shop_requested.emit("hangzhou")
				, _input_busy or _is_performing())
				shop_btn.tooltip_text = "临安书坊、茶庄与墨肆：用钱文淘剑谱残卷与赠礼"
				row.add_child(shop_btn)
				row.move_child(shop_btn, insert_at)
				insert_at += 1

			if row.find_child("HangzhouStoryEncounterButton", true, false) == null:
				var story_btn := _make_button("★ 城中偶遇", "HangzhouStoryEncounterButton", func() -> void:
					city_story_requested.emit("hangzhou")
				, _input_busy or _is_performing())
				story_btn.tooltip_text = "探访西湖孤山梅亭与虎跑清泉偶遇故事，寻得名器「孤山梅影剑」与「虎跑灵泉佩」"
				story_btn.add_theme_color_override("font_color", Color("#8a2b1c"))
				row.add_child(story_btn)
				row.move_child(story_btn, insert_at)
				insert_at += 1

			if row.find_child("HangzhouEnsembleStoryButton", true, false) == null:
				var ens_btn := _make_button("◆ 夜斋合演", "HangzhouEnsembleStoryButton", func() -> void:
					ensemble_story_requested.emit("story_ensemble_secret_keepers")
				, _input_busy or _is_performing())
				ens_btn.tooltip_text = "子夜竹廊暗室茶香：开启群像合演《藏经斋夜捉暗手》"
				ens_btn.add_theme_color_override("font_color", Color("#243f54"))
				row.add_child(ens_btn)
				row.move_child(ens_btn, insert_at)
				insert_at += 1

			if row.find_child("HangzhouEnsembleDualButton", true, false) == null:
				var dual_btn := _make_button("◆ 伞与红缨", "HangzhouEnsembleDualButton", func() -> void:
					ensemble_story_requested.emit("story_ensemble_umbrella_and_wine")
				, _input_busy or _is_performing())
				dual_btn.tooltip_text = "西湖听雨阁双姝夜话：开启群像合演《听雨伞与红缨酒》"
				dual_btn.add_theme_color_override("font_color", Color("#5e2438"))
				row.add_child(dual_btn)
				row.move_child(dual_btn, insert_at)
				insert_at += 1

			if row.find_child("HangzhouDailyBoardButton", true, false) == null:
				var board_btn := _make_button("江湖试剑榜", "HangzhouDailyBoardButton", func() -> void:
					open_daily_trial_requested.emit()
				, _input_busy or _is_performing())
				board_btn.tooltip_text = "临安茶肆江湖试剑榜：查看今日「每日蜀山试剑帖」积分并随时开战"
				board_btn.add_theme_color_override("font_color", Color("#2d6355"))
				row.add_child(board_btn)
				row.move_child(board_btn, insert_at)
				insert_at += 1

			if row.find_child("HangzhouWorldMapButton", true, false) == null:
				var map_btn := _make_button("山河舆图", "HangzhouWorldMapButton", func() -> void:
					open_world_map_requested.emit()
				, false)
				map_btn.tooltip_text = "展开宋代山河大地图，点击任一州府山门即可跨城前往"
				map_btn.add_theme_color_override("font_color", Color("#1f5a47"))
				row.add_child(map_btn)
				row.move_child(map_btn, insert_at)
				insert_at += 1

			if row.find_child("HangzhouExitHostButton", true, false) == null:
				var exit_lbl := "返蜀山集镇" if entered_from_campaign else "返回主界面"
				var exit_btn := _make_button(exit_lbl, "HangzhouExitHostButton", request_exit_host, false)
				exit_btn.tooltip_text = "保存杭州行旅进度并" + exit_lbl
				row.add_child(exit_btn)
				row.move_child(exit_btn, insert_at)
				insert_at += 1

			_hz_tools_row = row
			if row.find_child("HangzhouMoreToolsButton", true, false) == null:
				var more_btn := _make_button("更多 ·", "HangzhouMoreToolsButton", func() -> void:
					if is_instance_valid(_more_tools_popover):
						_more_tools_popover.visible = not _more_tools_popover.visible
				, false)
				more_btn.visible = false
				more_btn.add_theme_color_override("font_color", Color("#2b4b63"))
				_more_tools_btn = more_btn
				row.add_child(more_btn)
				row.move_child(more_btn, insert_at)

			if not is_instance_valid(_more_tools_popover):
				var pop := PanelContainer.new()
				pop.name = "HangzhouMoreToolsPopover"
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
				var box := VBoxContainer.new()
				box.add_theme_constant_override("separation", 6)
				pop.add_child(box)
				if _theme_resource != null:
					pop.theme = _theme_resource
				add_child(pop)
				_more_tools_popover = pop
				_more_tools_box = box
			call_deferred("_sync_responsive_city_chrome")
	return panel


func _sync_responsive_city_chrome() -> void:
	if _exiting or not is_inside_tree() or get_viewport() == null:
		return
	var vp := get_viewport().get_visible_rect().size
	if vp.x <= 0.0:
		return
	var compact := vp.x < 1040.0
	if is_instance_valid(_hz_tools_row) and is_instance_valid(_more_tools_box) and is_instance_valid(_more_tools_btn):
		_more_tools_btn.visible = compact
		if compact:
			for bname: String in HANGZHOU_SECONDARY_TOOLS:
				var b := _hz_tools_row.get_node_or_null(bname) as Button
				if b != null:
					_hz_tools_row.remove_child(b)
					b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					_more_tools_box.add_child(b)
		else:
			if is_instance_valid(_more_tools_popover):
				_more_tools_popover.visible = false
			var map_b := _hz_tools_row.get_node_or_null("HangzhouWorldMapButton")
			var ins := map_b.get_index() if map_b != null else _hz_tools_row.get_child_count()
			for bname: String in HANGZHOU_SECONDARY_TOOLS:
				var b := _more_tools_box.get_node_or_null(bname) as Button
				if b != null:
					_more_tools_box.remove_child(b)
					b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
					_hz_tools_row.add_child(b)
					_hz_tools_row.move_child(b, ins)
					ins += 1

	var narrow := vp.x < 720.0
	if is_instance_valid(_main_quest_bar):
		_main_quest_bar.offset_left = 12 if narrow else 18
		_main_quest_bar.offset_right = 12 + minf(622.0, vp.x - 24.0) if narrow else minf(640.0, vp.x - 24.0)
	if is_instance_valid(_westlake_spot_banner):
		_westlake_spot_banner.offset_left = 12 if narrow else 16
		_westlake_spot_banner.offset_right = 12 + minf(544.0, vp.x - 24.0) if narrow else minf(560.0, vp.x - 24.0)


func exploration_summary() -> Dictionary:
	if _session == null:
		return {"city": "hangzhou", "journal_entries": 0, "flags_true": 0}
	var state := _snapshot()
	var flags_true := 0
	var flags: Dictionary = state.get("flags", {})
	for k: Variant in flags.keys():
		if bool(flags[k]):
			flags_true += 1
	return {
		"city": "hangzhou",
		"scene": str(state.get("scene", "")),
		"flags_true": flags_true,
		"journal_entries": _array_or_empty(state.get("journal", [])).size(),
	}


func request_exit_host() -> void:
	if _exiting:
		return
	_exiting = true
	if is_instance_valid(_landmark_sound):
		_landmark_sound.stop()
	if is_instance_valid(_water_audio):
		_water_audio.stop()
	_street_sound.blend(0.0, false, 0.0, {}, false)
	_north_calls.update(false, false, 0.0, [])
	if _session != null and bool(_session.can_save()):
		_save_current()
	exit_requested.emit(exploration_summary())


func _array_or_empty(value: Variant) -> Array:
	return value if value is Array else []


func set_journey_banner(info: Dictionary) -> void:
	if is_instance_valid(_journey_banner):
		if _journey_banner.get_parent() != null:
			_journey_banner.get_parent().remove_child(_journey_banner)
		_journey_banner.queue_free()
		_journey_banner = null
	if info.is_empty():
		return
	var DirectorCls := preload("res://scripts/chapter1/chapter1_full_journey_director.gd")
	_journey_banner = DirectorCls.build_city_campaign_banner(
		info,
		true,
		func() -> void: city_story_requested.emit("hangzhou"),
		func(aid: String) -> void: journey_action_requested.emit(aid)
	)
	_journey_banner.theme = _theme_resource
	add_child(_journey_banner)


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
	if not ("story_ensemble_secret_keepers" in viewed):
		target_sid = "story_ensemble_secret_keepers"
		prompt_txt = "◆ 西湖雨夜竹斋灯影 · 初遇《藏经斋夜捉暗手》 ▶"
	elif not ("story_ensemble_umbrella_and_wine" in viewed):
		target_sid = "story_ensemble_umbrella_and_wine"
		prompt_txt = "◆ 西湖雨阁茶酒生温 · 初遇《听雨伞与红缨酒》 ▶"
	if target_sid.is_empty():
		return
	if not (_infer_city_time_phase() in ["dusk", "night", "rain"]):
		return
	var p := PanelContainer.new()
	p.name = "HangzhouNightEnsemblePrompt"
	p.anchor_left = 1.0
	p.anchor_right = 1.0
	p.anchor_top = 1.0
	p.anchor_bottom = 1.0
	p.offset_left = -430
	p.offset_right = -16
	p.offset_top = -108
	p.offset_bottom = -48
	p.z_index = 42
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.08, 0.11, 0.14, 0.92)
	st.border_color = Color("#d8b668")
	st.set_border_width_all(2)
	st.set_corner_radius_all(8)
	st.set_content_margin_all(8)
	p.add_theme_stylebox_override("panel", st)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	p.add_child(row)
	var trigger_b := Button.new()
	trigger_b.name = "HangzhouNightEnsembleTriggerBtn"
	trigger_b.text = prompt_txt
	trigger_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	trigger_b.add_theme_font_size_override("font_size", 14)
	trigger_b.add_theme_color_override("font_color", Color("#ffe7a3"))
	trigger_b.pressed.connect(func() -> void: ensemble_story_requested.emit(target_sid))
	row.add_child(trigger_b)
	var skip_b := Button.new()
	skip_b.name = "HangzhouNightEnsembleSkipBtn"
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


func resolve_scene_backdrop(scene_id: String) -> String:
	var pack := _current_pack()
	var scenes_v: Variant = pack.get("scenes") if pack != null else null
	if scenes_v is Dictionary:
		var sc: Variant = (scenes_v as Dictionary).get(scene_id, null)
		if sc is Dictionary:
			return str((sc as Dictionary).get("background", ""))
		elif sc != null and sc is Object:
			var bg: Variant = (sc as Object).get("background")
			return "" if bg == null else str(bg)
	return ""


func visit_westlake_view(view_id: String) -> void:
	var item := WestLakeTenViews.view_by_id(view_id)
	if item.is_empty() or _session == null:
		return
	var target_scene := str(item.get("scene_id", ""))
	var visit_act := str(item.get("visit_action", ""))
	if _session.current_scene_id() == target_scene:
		_render()
		return
	if _session.current_scene_id() != "hangzhou_linan":
		_session.call("select_action", "hangzhou_return_map", "")
	if not visit_act.is_empty():
		_run_action(visit_act)
	else:
		_render()


func set_hangzhou_quest_summary(summary: Dictionary) -> void:
	_hangzhou_quest_summary = summary.duplicate(true)
	if is_inside_tree() and not _exiting:
		_refresh_westlake_header_btn()
		_refresh_hangzhou_main_quest_bar()


func _quest_summary() -> Dictionary:
	return _hangzhou_quest_summary if not _hangzhou_quest_summary.is_empty() else WestLakeTenViews.hangzhou_quest_summary()


func _refresh_westlake_header_btn() -> void:
	if is_instance_valid(_ten_views_btn):
		var sum := _quest_summary()
		_ten_views_btn.text = "★ 杭州志 %d/5 · 十景%d/10" % [int(sum.get("main_cleared", 0)), int(sum.get("both_done", 0))]


func _refresh_hangzhou_main_quest_bar() -> void:
	if is_instance_valid(_main_quest_bar):
		if _main_quest_bar.get_parent() != null:
			_main_quest_bar.get_parent().remove_child(_main_quest_bar)
		_main_quest_bar.queue_free()
		_main_quest_bar = null
	if _exiting or _session == null:
		return
	var sum := _quest_summary()
	var m_done := int(sum.get("main_cleared", 0))
	var m_tot := int(sum.get("main_total", WestLakeTenViews.HANGZHOU_MAIN_ACTS.size()))
	var s_done := int(sum.get("side_cleared", 0))
	var s_tot := int(sum.get("side_total", WestLakeTenViews.HANGZHOU_SIDE_QUESTS.size()))
	var next_id := str(sum.get("next_main_act_id", ""))

	var p := PanelContainer.new()
	p.name = "HangzhouMainQuestBar"
	p.anchor_left = 0.0
	p.anchor_right = 0.0
	p.anchor_top = 1.0
	p.anchor_bottom = 1.0
	p.offset_left = 18
	p.offset_right = 620
	p.offset_top = -104
	p.offset_bottom = -52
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
	var bar_tag := "◇ 杭州城志" if entered_from_campaign else "★ 杭州主线"
	if next_id != "":
		var act := WestLakeTenViews.main_act_by_id(next_id)
		var step_verb := "可选：" if entered_from_campaign else "下一步："
		info_l.text = "%s %d/%d · %s%s" % [bar_tag, m_done, m_tot, step_verb, str(act.get("title", next_id))]
	else:
		info_l.text = "%s %d/%d 已圆满 · 支线 %d/%d · 十景 %d/10" % [bar_tag, m_done, m_tot, s_done, s_tot, int(sum.get("both_done", 0))]
	info_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_l.add_theme_font_size_override("font_size", 14 if (get_viewport() != null and get_viewport().get_visible_rect().size.x < 720.0) else 15)
	info_l.add_theme_color_override("font_color", Color("#2a2016"))
	row.add_child(info_l)

	if next_id != "":
		var adv_btn := _make_button("推进此幕", "MainQuestAdvanceBtn", func() -> void:
			hangzhou_main_act_requested.emit(next_id)
		, false)
		adv_btn.add_theme_color_override("font_color", Color("#8c2d23"))
		row.add_child(adv_btn)

	var all_btn := _make_button("主/支线总志", "MainQuestChronicleBtn", func() -> void:
		open_hangzhou_quests_requested.emit("main" if next_id != "" else "side")
	, false)
	all_btn.add_theme_color_override("font_color", Color("#1e5b47"))
	row.add_child(all_btn)

	if _theme_resource != null:
		p.theme = _theme_resource
	add_child(p)
	_main_quest_bar = p
	_sync_responsive_city_chrome()


func _refresh_westlake_spot_banner() -> void:
	if is_instance_valid(_westlake_spot_banner):
		if _westlake_spot_banner.get_parent() != null:
			_westlake_spot_banner.get_parent().remove_child(_westlake_spot_banner)
		_westlake_spot_banner.queue_free()
		_westlake_spot_banner = null
	if _exiting or _session == null:
		return
	var cur_sid := str(_session.current_scene_id())
	var view := WestLakeTenViews.view_for_hangzhou_scene(cur_sid)
	if view.is_empty():
		return
	var vid := str(view.get("id", ""))
	var vname := str(view.get("name", ""))
	var sum := WestLakeTenViews.completion_summary()
	var s_done := bool((sum.get("stories", {}) as Dictionary).get(vid, false))
	var b_done := bool((sum.get("battles", {}) as Dictionary).get(vid, false))
	var backdrop := resolve_scene_backdrop(cur_sid)

	var p := PanelContainer.new()
	p.name = "HangzhouWestLakeSpotBanner"
	p.anchor_left = 0.0
	p.anchor_right = 0.0
	p.anchor_top = 1.0
	p.anchor_bottom = 1.0
	p.offset_left = 16
	p.offset_right = 560
	p.offset_top = -108
	p.offset_bottom = -48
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
	info_l.text = "◆ 西湖十景 · %s（剧情%s · 试剑%s）" % [vname, "✓" if s_done else "未阅", "✓" if b_done else "未破"]
	info_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_l.add_theme_font_size_override("font_size", 14 if (get_viewport() != null and get_viewport().get_visible_rect().size.x < 720.0) else 15)
	info_l.add_theme_color_override("font_color", Color("#2a2016"))
	row.add_child(info_l)

	var s_btn := _make_button("★ 本景剧情", "WestLakeSpotStoryBtn", func() -> void:
		westlake_story_requested.emit(vid, backdrop)
	, false)
	s_btn.add_theme_color_override("font_color", Color("#1e5b47"))
	row.add_child(s_btn)

	var b_btn := _make_button("★ 本景试剑", "WestLakeSpotBattleBtn", func() -> void:
		westlake_battle_requested.emit(vid)
	, false)
	b_btn.add_theme_color_override("font_color", Color("#8a281d"))
	row.add_child(b_btn)

	if _theme_resource != null:
		p.theme = _theme_resource
	add_child(p)
	_westlake_spot_banner = p
	_sync_responsive_city_chrome()


func _select_place(id: String) -> void:
	super._select_place(id)
	_refresh_atlas_ten_view_box()


func _refresh_atlas_ten_view_box() -> void:
	if is_instance_valid(_atlas_ten_view_box):
		if _atlas_ten_view_box.get_parent() != null:
			_atlas_ten_view_box.get_parent().remove_child(_atlas_ten_view_box)
		_atlas_ten_view_box.queue_free()
		_atlas_ten_view_box = null
	if _exiting or not is_instance_valid(_departure) or _departure.get_parent() == null:
		return
	if not _places.has(_selected_place):
		return
	var place: Dictionary = _places[_selected_place] as Dictionary
	var sc_id := str(place.get("scene", ""))
	var wl := WestLakeTenViews.view_for_hangzhou_scene(sc_id)
	if wl.is_empty():
		return
	var vid := str(wl.get("id", ""))
	var vname := str(wl.get("name", ""))
	var comp_n := str(wl.get("companion_name", "林楚汐"))
	var opp := str(wl.get("opponent_summary", ""))
	var sum := WestLakeTenViews.completion_summary()
	var s_done := bool((sum.get("stories", {}) as Dictionary).get(vid, false))
	var b_done := bool((sum.get("battles", {}) as Dictionary).get(vid, false))
	var backdrop := resolve_scene_backdrop(sc_id)

	var box := PanelContainer.new()
	box.name = "HangzhouAtlasTenViewBox"
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.95, 0.91, 0.81, 0.96)
	st.border_color = Color("#b8893a")
	st.set_border_width_all(1)
	st.set_corner_radius_all(6)
	st.set_content_margin_all(8)
	box.add_theme_stylebox_override("panel", st)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 5)
	box.add_child(col)

	var t_lbl := Label.new()
	t_lbl.text = "◆ 西湖十景 · %s（剧情%s · 试剑%s）" % [vname, "✓" if s_done else "未阅", "✓" if b_done else "未破"]
	t_lbl.add_theme_font_size_override("font_size", 15)
	t_lbl.add_theme_color_override("font_color", Color("#7d2e20"))
	t_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(t_lbl)

	var sub_lbl := Label.new()
	sub_lbl.text = "同行：%s · %s" % [comp_n, opp]
	sub_lbl.add_theme_font_size_override("font_size", 14)
	sub_lbl.add_theme_color_override("font_color", Color("#4e4236"))
	sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(sub_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 6)
	col.add_child(btn_row)

	var s_btn := _make_button("★ 本景剧情", "HangzhouAtlasTenViewStoryBtn", func() -> void:
		westlake_story_requested.emit(vid, backdrop)
	, false)
	s_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s_btn.add_theme_color_override("font_color", Color("#1e5b47"))
	btn_row.add_child(s_btn)

	var b_btn := _make_button("★ 本景试剑", "HangzhouAtlasTenViewBattleBtn", func() -> void:
		westlake_battle_requested.emit(vid)
	, false)
	b_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_btn.add_theme_color_override("font_color", Color("#8a281d"))
	btn_row.add_child(b_btn)

	if _theme_resource != null:
		box.theme = _theme_resource
	var parent_box := _departure.get_parent()
	parent_box.add_child(box)
	parent_box.move_child(box, _departure.get_index() + 1)
	_atlas_ten_view_box = box
