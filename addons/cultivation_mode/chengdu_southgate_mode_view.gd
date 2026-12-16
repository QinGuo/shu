extends "res://addons/cultivation_mode/chengdu_mode_view.gd"
const Walker = preload("res://addons/cultivation_mode/chengdu_southgate_walker.gd")
const DATA = "res://assets/data/chengdu-southgate-layout.json"
const PORTRAITS = "res://assets/data/dock-corner-dialogue-ui.json"
const FONT_SOURCE = "res://assets/fonts/source-chengdu-southgate.json"
const ART_SOURCE = "res://assets/art/chengdu_southgate_walk_20261114/source.json"
const Life = preload("res://addons/cultivation_mode/chengdu_southgate_life.gd")
var _life := Life.new()
var _portrait_bar: PanelContainer
var _dynamic := true
var _visual_state: Dictionary = {"elapsed":0.0}
var _visual_run := ""

func _layout_path() -> String:
	return DATA

func _create_walker() -> Control:
	return Walker.new()

func _make_theme() -> Theme:
	var theme := super._make_theme()
	theme.default_font = load("res://assets/fonts/ShuChengduSouthgateSerif.ttf")
	return theme

func _next_city_step() -> String:
	var state := _snapshot()
	var receipt: Dictionary = state.get("last_result",{})
	if str(state.get("phase",""))=="ready" and bool(receipt.get("ok",false)):
		return _ordinary_result_message(receipt)
	return "WASD / 方向键移动，或点石路 · 点茶商交谈 · 菜单保存" if _town_scene() else "听雨廊 · 可请教师父，或下山去南门桥头"

func _build_header() -> PanelContainer:
	var panel := super._build_header()
	if _session != null and _view_mode=="game":
		panel.get_child(0).get_child(0).get_child(0).text = "蜀 · 南门桥街"
	return panel

func _build_scene_surface(scene_info: Dictionary) -> void:
	if str(_snapshot().get("scene",""))!="chengdu_southgate":
		super._build_scene_surface(scene_info)
		return
	_town_walker = _create_walker()
	_town_walker.name = "TownWalker"
	_town_walker.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_scene_surface.add_child(_town_walker)
	_register_control(_town_walker)
	var state := _snapshot()
	if str(state.run_id)!=_visual_run:
		_visual_run = str(state.run_id)
		_visual_state = {"elapsed":0.0}
		_life.reset()
	_town_walker.dynamic = _dynamic
	_town_walker.visual_state = _visual_state
	_town_walker.life = _life
	_town_walker.setup(_session,"chengdu_southgate",_current_pack().walks.scenes.chengdu_southgate,_theme_resource.default_font,state.phase=="ready" and not _menu_open and _confirmation.is_empty())
	_town_walker.interaction_requested.connect(_on_town_interaction)
	_town_walker.feedback.connect(_on_town_feedback)
	if str(state.get("event",{}).get("id","")).begins_with("dock_keeper"):
		_town_walker._stage.face_keeper()

func _process(delta: float) -> void:
	if is_instance_valid(_town_walker) and _town_walker is Walker:
		_life.advance(delta,_dynamic,not _town_walker._current(),_town_walker.observer_position(),"afternoon")

func _show_walk_controls() -> bool:
	return _town_scene()

func _build_scene_column() -> Control:
	var column := super._build_scene_column()
	if not _show_walk_controls():
		return column
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",10)
	column.add_child(row)
	for stop: Dictionary in _walk_shortcuts():
		if stop.get("hide_shortcut", false):
			continue
		row.add_child(_make_button(str(stop.label),"SouthgateStop_"+str(stop.id),_walk_stop.bind(stop.point)))
	row.add_child(_make_button("景动" if _dynamic else "静景","SouthgateMotion",_toggle_motion))
	row.add_child(_make_label("步行与交谈不耗时",14,MUTED_INK,false))
	return column

func _walk_shortcuts() -> Array:
	var layout: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(_layout_path()))
	return layout.stops

func _walk_stop(at: Array) -> void:
	if is_instance_valid(_town_walker) and not _menu_open and _confirmation.is_empty():
		_town_walker.walk_only(Vector2(at[0],at[1]))

func _on_town_feedback(message: String) -> void:
	var label := ui_control("StatusLabel") as Label
	if label!=null:
		label.text = "那里走不到，请沿桥面和石板路走。" if message.contains("走不到") else message

func _toggle_motion() -> void:
	_dynamic = not _dynamic
	if is_instance_valid(_town_walker):
		_town_walker.dynamic = _dynamic
	var button := ui_control("SouthgateMotion") as Button
	if button!=null:
		button.text = "景动" if _dynamic else "静景"

func _build_phase_panel() -> PanelContainer:
	if str(_snapshot().get("phase",""))=="event":
		var empty := PanelContainer.new()
		empty.name = "PhasePanel"
		empty.visible = false
		return empty
	return super._build_phase_panel()

func _render() -> void:
	_finish_ordinary_flow()
	super._render()
	_portrait_bar = null
	if _session==null or _view_mode!="game" or str(_snapshot().get("phase",""))!="event":
		return
	var event: Dictionary = _session.event_view()
	_portrait_bar = PanelContainer.new()
	_portrait_bar.name = "SouthgateDialoguePanel"
	_portrait_bar.add_theme_stylebox_override("panel",_panel_style(Color("#f5eddb"),BORDER,10,2,14))
	_screen.add_child(_portrait_bar)
	_register_control(_portrait_bar)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",20)
	_portrait_bar.add_child(row)
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(150,180)
	card.add_theme_stylebox_override("panel",_panel_style(PAPER_DEEP,BORDER,6,1,5))
	row.add_child(card)
	var portraits: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PORTRAITS)).portraits
	var speaker := str(event.get("speaker",""))
	if portraits.has(speaker):
		var record: Dictionary = portraits[speaker]
		var crop := AtlasTexture.new()
		crop.atlas = load(str(record.texture))
		var region: Array = record.region
		crop.region = Rect2(region[0],region[1],region[2],region[3])
		var image := TextureRect.new()
		image.name = "SouthgatePortrait"
		image.texture = crop
		image.set_meta("speaker",speaker)
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(image)
	else:
		card.add_child(_make_label("见闻",24,TEAL,false,"SouthgateNarration"))
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(content)
	_build_event_content(content,_snapshot())
	for cover_name: String in ["CityMenuCover","CityConfirmationCover"]:
		var cover := _screen.get_node_or_null(cover_name)
		if cover!=null:
			_screen.move_child(_portrait_bar,cover.get_index())
	_layout_portrait()

func _finish_ordinary_flow() -> void:
	# Only terminal narration and settled receipts are automatic. Spoken lines,
	# choices, performances and unfinished quests retain their existing gates.
	if _session==null or _view_mode!="game" or _input_busy or _menu_open or not _confirmation.is_empty() or _is_quest_active():
		return
	var state := _snapshot()
	if str(state.get("phase",""))=="event":
		var event: Dictionary = _session.event_view()
		if str(event.get("type",""))!="end":
			return
		var ended: Dictionary = _session.continue_event(str(state.run_id),int(state.revision))
		if not bool(ended.get("ok",false)):
			_set_status(str(ended.get("reason","")),true)
			return
		state = _snapshot()
	if str(state.get("phase",""))!="result":
		return
	var receipt: Dictionary = state.get("last_result",{})
	var closed: Dictionary = _session.acknowledge_result()
	if not bool(closed.get("ok",false)):
		_set_status(str(closed.get("reason","")),true)
		return
	_set_status(_ordinary_result_message(receipt))

func _ordinary_result_message(receipt: Dictionary) -> String:
	var message := str(receipt.get("message",""))
	var delta: Dictionary = receipt.get("delta",{})
	if int(delta.get("slots",0))!=0 or not delta.get("stats",{}).is_empty():
		message += " · " + _receipt_summary(receipt)
	return message

func _build_event_content(parent: VBoxContainer, state: Dictionary) -> void:
	super._build_event_content(parent,state)
	# A spoken line advances the conversation; terminal nodes never need a button.
	var button := parent.find_child("DialogContinueButton",true,false) as Button
	if button!=null and str(_session.event_view().get("type",""))=="say":
		button.text = "继续"

func _sync_responsive_sizes() -> void:
	super._sync_responsive_sizes()
	_layout_portrait()

func _layout_portrait() -> void:
	if not is_instance_valid(_portrait_bar):
		return
	_portrait_bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_portrait_bar.offset_left = _horizontal_margin()
	_portrait_bar.offset_right = -_horizontal_margin()
	_portrait_bar.offset_bottom = -62 if _town_scene() else -16
	_portrait_bar.offset_top = _portrait_bar.offset_bottom-238
