extends "res://addons/cultivation_mode/chengdu_southgate_mode_view.gd"
## Local Hangzhou review entry on the existing cultivation Session and town walker.

const RouteWalker := preload("res://addons/cultivation_mode/shu_hupao_walker.gd")
const Spring := preload("res://addons/cultivation_mode/shu_hupao_spring.gd")
const ROUTE := "res://assets/data/hangzhou-hupao-layout.json"
const TYPEFACE := preload("res://assets/fonts/ShuHupaoSerif.ttf")
const WATER_BED := preload("res://assets/audio/ink_practice/stream.ogg")
const PILLAR_ART := preload("res://assets/art/hangzhou_hupao/scripture_pillar.webp")
const JOURNAL_ACTIONS := ["hupao_gate_look", "hupao_pillar_look", "hupao_channel", "hupao_bowl"]

var _route: Dictionary
var _water_audio: AudioStreamPlayer
var _journal_open := false


func _ready() -> void:
	_route = JSON.parse_string(FileAccess.get_file_as_string(_layout_path()))
	_water_audio = AudioStreamPlayer.new()
	var bed := WATER_BED.duplicate() as AudioStreamOggVorbis
	bed.loop = true
	_water_audio.stream = bed
	_water_audio.volume_db = -60.0
	add_child(_water_audio)
	super._ready()
	if not OS.has_feature("web") and DisplayServer.get_name() != "headless":
		_water_audio.play()


func _exit_tree() -> void:
	if is_instance_valid(_water_audio):
		_water_audio.stop()
	super._exit_tree()


func _layout_path() -> String:
	return ROUTE


func _typeface() -> Font:
	return TYPEFACE


func _journal_actions() -> Array:
	return JOURNAL_ACTIONS


func _walk_hint() -> String:
	return "点石路，或用方向键行走。沿林径去泉亭，走近后可点名牌。"


func _make_theme() -> Theme:
	var result := super._make_theme()
	var font := _typeface().duplicate() as Font
	var fallbacks: Array[Font] = []
	if result != null and result.default_font != null:
		fallbacks.append(result.default_font)
		if result.default_font is FontFile:
			for f_prev: Font in (result.default_font as FontFile).fallbacks:
				if f_prev != null and not fallbacks.has(f_prev):
					fallbacks.append(f_prev)
	for fp: String in [
		"res://assets/fonts/ShuChengduDistrictSerif.ttf",
		"res://assets/fonts/ShuChapter1Serif.otf",
		"res://assets/fonts/ShuCultivationEngineSerif.ttf",
		"res://assets/fonts/ShuHangzhouSerif.ttf",
	]:
		if ResourceLoader.exists(fp):
			var f_res := load(fp) as Font
			if f_res != null and not fallbacks.has(f_res):
				fallbacks.append(f_res)
	font.fallbacks = fallbacks
	result.default_font = font
	return result


func _build_header() -> PanelContainer:
	if not _town_scene():
		return super._build_header()
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel_style(PAPER_LIGHT, BORDER, 6, 1, 9))
	var rows := VBoxContainer.new()
	panel.add_child(rows)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	rows.add_child(row)
	var heading := _make_label(_current_scene().label, 24, INK)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(heading)
	var journal := _make_button("手札", "HupaoJournalButton", _open_journal, _snapshot().phase != "ready")
	row.add_child(journal)
	row.add_child(_make_button("菜单", "CityMenuButton", _toggle_menu))
	var status := _status_text if _status_is_error else _next_city_step()
	rows.add_child(_make_label(status, 15, ERROR_RED if _status_is_error else MUTED_INK, true, "StatusLabel"))
	return panel


func _next_city_step() -> String:
	var receipt: Dictionary = _snapshot().get("last_result", {})
	var action := str(receipt.get("action_id", ""))
	if action in _journal_actions():
		return str(receipt.message)
	return _walk_hint()


func _build_scene_surface(scene_info: Dictionary) -> void:
	var state := _snapshot()
	if str(state.run_id) != _visual_run:
		_visual_run = str(state.run_id)
		_visual_state = {"elapsed": 0.0}
	var walker = _create_route_walker()
	_town_walker = walker
	walker.name = "TownWalker"
	walker.painting = load(str(scene_info.background)) as Texture2D
	walker.release_exploration = true
	walker.dynamic = _dynamic
	walker.visual_state = _visual_state
	walker.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_scene_surface.add_child(walker)
	_register_control(walker)
	var scene_id := str(state.scene)
	var enabled: bool = state.phase == "ready" and not _menu_open and _confirmation.is_empty()
	walker.setup(_session, scene_id, _current_pack().walks.scenes[scene_id], _theme_resource.default_font, enabled)
	walker.interaction_requested.connect(_on_town_interaction)
	walker.feedback.connect(_on_town_feedback)
	_install_landmark_details(walker, state.flags)


func _create_route_walker() -> Control:
	return RouteWalker.new()


func _install_landmark_details(walker: Control, flags: Dictionary) -> void:
	_place_pillar(walker)
	Spring.new().install(walker, _route.water, flags)


func _place_pillar(walker: Control) -> void:
	var profile: Dictionary = _route.pillar
	var crop: Array = profile.crop
	var foot: Array = profile.foot
	var art := AtlasTexture.new()
	art.atlas = PILLAR_ART
	art.region = Rect2(crop[0], crop[1], crop[2], crop[3])
	art.filter_clip = true
	var pillar := Sprite2D.new()
	pillar.name = "ScripturePillar"
	pillar.texture = art
	pillar.centered = false
	pillar.offset = Vector2(-float(crop[2]) * 0.5, -float(crop[3]))
	pillar.position = Vector2(foot[0], foot[1])
	pillar.scale = Vector2.ONE * float(profile.height) / float(crop[3])
	walker._foreground.add_child(pillar)


func _on_town_feedback(message: String) -> void:
	var label := ui_control("StatusLabel") as Label
	if label != null:
		label.text = "那里走不到，可以沿着池岸石路走。" if message.contains("走不到") else message


func _layout_portrait() -> void:
	if not is_instance_valid(_portrait_bar):
		return
	var row := _portrait_bar.get_child(0) as HBoxContainer
	row.get_child(0).hide()
	_portrait_bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	var margin := maxf(_horizontal_margin(), (size.x - 690.0) * 0.5)
	_portrait_bar.offset_left = margin
	_portrait_bar.offset_right = -margin
	_portrait_bar.offset_bottom = -66
	_portrait_bar.offset_top = -216


func _journal_entries() -> Array:
	var actions := _journal_actions()
	return _snapshot().journal.filter(func(entry): return entry.action_id in actions)


func _open_journal() -> void:
	_journal_open = true
	_menu_open = true
	_render()


func _toggle_menu() -> void:
	_journal_open = false
	super._toggle_menu()


func _build_city_menu() -> void:
	var cover := ColorRect.new()
	cover.name = "CityMenuCover"
	cover.color = Color(0.12, 0.14, 0.12, 0.46)
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_screen.add_child(cover)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cover.add_child(center)
	var panel := _titled_panel(_current_title() + "手札", "HupaoJournal") if _journal_open else _titled_panel("行旅菜单", "HupaoMenu")
	panel.custom_minimum_size.x = minf(500, size.x - 40.0)
	center.add_child(panel)
	var body := _panel_body(panel)
	if _journal_open:
		_append_journal_entries(body, _journal_entries())
	else:
		var actions := HFlowContainer.new()
		actions.add_theme_constant_override("h_separation", 8)
		body.add_child(actions)
		actions.add_child(_make_button("保存", "SaveButton", _save_current, not _session.can_save()))
		actions.add_child(_make_button("继续存档", "LoadButton", _menu_load, not _store.has_save(_current_pack())))
		actions.add_child(_make_button("重新开始", "NewRunButton", _menu_restart))
		body.add_child(_make_label(_status_text, 15, ERROR_RED if _status_is_error else TEAL, true))
	var close := _make_button("合上", "HupaoJournalClose" if _journal_open else "CityMenuCloseButton", _toggle_menu)
	close.focus_mode = Control.FOCUS_ALL
	body.add_child(close)


func _append_journal_entries(body: VBoxContainer, journal: Array) -> void:
	if journal.is_empty():
		body.add_child(_make_label("这一页还空着。", 16, MUTED_INK))
	for entry: Dictionary in journal.slice(maxi(0, journal.size() - 5)):
		body.add_child(_make_label(entry.message, 16, INK, true))


func _input(event: InputEvent) -> void:
	if not _water_audio.playing and (
		(event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
		or (event is InputEventKey and event.pressed and not event.echo)
		or (event is InputEventScreenTouch and event.pressed)
	):
		_water_audio.play()
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_J and _town_scene():
		if _journal_open:
			_toggle_menu()
		elif not _menu_open and _confirmation.is_empty() and _snapshot().phase == "ready":
			_open_journal()
		get_viewport().set_input_as_handled()
		return
	super._input(event)


func _process(delta: float) -> void:
	if not is_instance_valid(_town_walker):
		return
	var anchor: Array = _route.water.stream_end
	var distance: float = _town_walker.player_position.distance_to(Vector2(anchor[0], anchor[1]))
	var gain := clampf(1.0 - distance / 460.0, 0.001, 1.0) * (0.20 if _town_walker._current() else 0.08)
	_water_audio.volume_db = move_toward(_water_audio.volume_db, linear_to_db(gain), delta * 48.0)
