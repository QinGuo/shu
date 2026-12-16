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

const AchDir := preload("res://scripts/chapter1/shushan_achievements_director.gd")

var entered_from_campaign: bool = false
var _exiting: bool = false
var _journey_banner: PanelContainer
var _night_ensemble_prompt: PanelContainer
var _night_prompt_dismissed: bool = false


func _init() -> void:
	edition_label = "0.1.34 · 杭州行旅"
	save_base_dir = "user://shu_hangzhou_city"
	catalog_path = "res://games/shu_hangzhou_catalog.json"


func _ready() -> void:
	super._ready()
	theme = _theme_resource


func _render() -> void:
	super._render()
	if is_inside_tree():
		var phase := _infer_city_time_phase()
		for n: Node in get_tree().get_nodes_in_group("shu_city_player_actor"):
			if is_ancestor_of(n) and n.has_method("apply_city_lighting_profile"):
				n.call("apply_city_lighting_profile", "hangzhou", phase)
		_refresh_night_ensemble_prompt()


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


func _make_theme() -> Theme:
	var result := super._make_theme()
	if result != null and result.default_font != null:
		var base := result.default_font.duplicate() as Font
		var fallbacks: Array[Font] = [base]
		for f_prev: Font in base.fallbacks:
			if f_prev != null and not fallbacks.has(f_prev):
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
					fallbacks.append(f)
		var f_primary := HANGZHOU_TYPEFACE.duplicate() as FontFile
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
	return panel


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
		prompt_txt = "☾ 西湖雨夜竹斋灯影 · 初遇《藏经斋夜捉暗手》 ▶"
	elif not ("story_ensemble_umbrella_and_wine" in viewed):
		target_sid = "story_ensemble_umbrella_and_wine"
		prompt_txt = "☾ 西湖雨阁茶酒生温 · 初遇《听雨伞与红缨酒》 ▶"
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
	trigger_b.add_theme_font_size_override("font_size", 12)
	trigger_b.add_theme_color_override("font_color", Color("#ffe7a3"))
	trigger_b.pressed.connect(func() -> void: ensemble_story_requested.emit(target_sid))
	row.add_child(trigger_b)
	var skip_b := Button.new()
	skip_b.name = "HangzhouNightEnsembleSkipBtn"
	skip_b.text = "暂缓"
	skip_b.add_theme_font_size_override("font_size", 11)
	skip_b.pressed.connect(func() -> void:
		_night_prompt_dismissed = true
		_refresh_night_ensemble_prompt()
	)
	row.add_child(skip_b)
	if _theme_resource != null:
		p.theme = _theme_resource
	add_child(p)
	_night_ensemble_prompt = p
