extends "res://addons/cultivation_mode/chengdu_southgate_mode_view.gd"
const MotionEditor = preload("res://addons/cultivation_mode/town_npc_motion_editor.gd")
const Citizen = preload("res://addons/cultivation_mode/chengdu_first_street_citizen.gd")
var _motion_editor: Control
var _luo_dialogue: CanvasLayer
const LUO_TALK = "res://assets/data/chengdu-first-street-luo-talk.json"

func ui_control(control_name: String) -> Control:
	if is_instance_valid(_luo_dialogue):
		var found: Node=_luo_dialogue.find_child(control_name,true,false)
		if found is Control:return found as Control
	return super.ui_control(control_name)
var development_tools_enabled := true
var motion_save_path := Citizen.Motion.SAVE_PATH
const StreetWalker = preload("res://addons/cultivation_mode/chengdu_first_street_walker.gd")
const STREET_LAYOUT = "res://assets/data/chengdu-first-street-layout.json"
const STREET_FONT = "res://assets/fonts/ShuChengduFirstStreetSerif.ttf"
const STREET_FONT_SOURCE = "res://assets/fonts/source-chengdu-first-street.json"
const STREET_ART_SOURCE = "res://assets/art/chengdu_first_street_20261114/source.json"
const StreetLife = preload("res://addons/cultivation_mode/chengdu_first_street_life.gd")

func _init() -> void:
	_life = StreetLife.new()

var _navigation_review: Dictionary = {"enabled":false}

func _build_scene_surface(scene_info: Dictionary) -> void:
	super._build_scene_surface(scene_info)
	if is_instance_valid(_town_walker) and _town_walker is StreetWalker:
		_life.citizens.bind_navigation(_town_walker.navigation)
		_town_walker.cook_talk_requested.connect(func():_life.citizens.luo.request_talk())
		_town_walker._stage.present_life(_life)
		if development_tools_enabled:
			var placements: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Citizen.PLACEMENTS))
			_apply_city_motion(Citizen.Motion.read_overrides(placements.people, motion_save_path).people)
			_town_walker.set_navigation_review(_navigation_review)
		_town_walker._stage.set_city_flags(_snapshot().get("flags",{}))
		_town_walker._stage.face_worker(str(_session.event_view().get("speaker","")))

func _build_scene_column() -> Control:
	var column := super._build_scene_column()
	if not _town_scene():
		return column
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",12)
	column.add_child(row)
	if development_tools_enabled:
		row.add_child(_make_button("通行范围：开" if _navigation_review.enabled else "通行范围：关","NavigationReviewToggle",_toggle_navigation_review))
	row.add_child(_make_button("去面摊","NoodleStallStop",_go_to_noodle_stall))
	if development_tools_enabled:
		row.add_child(_make_button("人物动态", "EditNpcMotion", _open_npc_motion))
	row.add_child(_make_label("绿：通行  黄：余量  红：阻挡" if _navigation_review.enabled else "街坊营生 · 近前看看",14,MUTED_INK,false,"CitizenLifeHint"))
	return column

func _toggle_navigation_review() -> void:
	_navigation_review.enabled = not bool(_navigation_review.enabled)
	if is_instance_valid(_town_walker):
		_town_walker.set_navigation_review(_navigation_review)
	var button := ui_control("NavigationReviewToggle") as Button
	if button != null:
		button.text = "通行范围：开" if _navigation_review.enabled else "通行范围：关"
	var hint := ui_control("CitizenLifeHint") as Label
	if hint != null: hint.text = "绿：通行  黄：余量  红：阻挡" if _navigation_review.enabled else "街坊营生 · 近前看看"

func _layout_path() -> String:
	return STREET_LAYOUT

func _create_walker() -> Control:
	return StreetWalker.new()

func _make_theme() -> Theme:
	var result := super._make_theme()
	result.default_font = load(STREET_FONT)
	return result

func _build_header() -> PanelContainer:
	var panel := super._build_header()
	if _session!=null and _view_mode=="game":
		panel.get_child(0).get_child(0).get_child(0).text = "蜀 · 南门首街"
	return panel

func _render() -> void:
	super._render()
	if not is_instance_valid(_portrait_bar):return
	var speaker := str(_session.event_view().get("speaker",""))
	if not speaker.begins_with("street_"):return
	var card := _portrait_bar.find_child("SouthgateNarration",true,false) as Label
	if card!=null:
		var character: Dictionary = _current_pack().characters.get(speaker,{})
		card.text = str(character.get("name","街坊"))+"\n"+str(character.get("role",""))
		card.set_meta("speaker",speaker)

func _open_npc_motion() -> void:
	if is_instance_valid(_motion_editor) or _menu_open or not _town_scene() or _snapshot().phase != "ready": return
	var placements: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Citizen.PLACEMENTS))
	var loaded := Citizen.Motion.read_overrides(placements.people, motion_save_path)
	_motion_editor = MotionEditor.new()
	_motion_editor.people = loaded.people
	_motion_editor.texture_provider = Citizen.preview_textures
	_motion_editor.apply_text = "保存到城里"
	_motion_editor.theme = _theme_resource
	_motion_editor.commit = func(people: Array) -> String:
		return Citizen.Motion.save_overrides(people, motion_save_path)
	_motion_editor.applied.connect(_apply_city_motion)
	_menu_open = true
	var walker: Control = _town_walker
	var was_active: bool = walker.active
	walker.active = false
	_town_walker.cancel_walk()
	_town_walker._clear_keyboard()
	var layer := CanvasLayer.new()
	layer.layer = 90
	add_child(layer)
	_motion_editor.closed.connect(func():
		_menu_open = false
		if is_instance_valid(walker): walker.active = was_active
		_motion_editor.queue_free()
		layer.queue_free())
	layer.add_child(_motion_editor)
	if not str(loaded.error).is_empty(): _motion_editor.status.text = loaded.error

func _input(event: InputEvent) -> void:
	if is_instance_valid(_luo_dialogue):
		if event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE:
			_close_luo_talk()
			get_viewport().set_input_as_handled()
		return
	if is_instance_valid(_motion_editor):
		if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
			_motion_editor.request_close()
			get_viewport().set_input_as_handled()
		return
	super._input(event)

func _apply_city_motion(people: Array) -> void:
	if not is_instance_valid(_town_walker): return
	for person: Dictionary in people:
		var citizen: Node3D = _town_walker._stage.painted_citizens[str(person.id)]
		citizen.profile.motion = Citizen.Motion.config(person)
		citizen.present_motion(_life.elapsed)

func _go_to_noodle_stall() -> void:
	if not is_instance_valid(_town_walker) or not _town_walker._current():return
	var at: Array = _life.citizens.noodle.config.observer
	_town_walker.walk_only(Vector2(at[0],at[1]))

func _process(delta: float) -> void:
	super._process(delta)
	if _life.citizens.luo.phase=="greet" and _life.citizens.luo.talk_requested and not is_instance_valid(_luo_dialogue):
		_open_luo_talk()
	if _navigation_review.enabled or not is_instance_valid(_town_walker):return
	var hint := ui_control("CitizenLifeHint") as Label
	if hint == null:return
	var service: RefCounted = _life.citizens.noodle
	var luo: RefCounted=_life.citizens.luo
	hint.text = "罗师傅 · "+str(luo.config.labels.get(luo.phase,"歇手")) if luo.phase!="idle" else ("面摊 · "+str(service.config.labels[service.phase]) if service.valid else "街坊营生 · 近前看看")

func _open_luo_talk() -> void:
	if _menu_open or not is_instance_valid(_town_walker) or not _town_walker._current():return
	var data: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(LUO_TALK))
	_menu_open=true
	_town_walker.active=false
	_town_walker.cancel_walk()
	_town_walker._clear_keyboard()
	_luo_dialogue=CanvasLayer.new()
	_luo_dialogue.layer=90
	add_child(_luo_dialogue)
	var block:=ColorRect.new()
	block.color=Color(0,0,0,.04)
	block.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_luo_dialogue.add_child(block)
	var panel:=PanelContainer.new()
	panel.name="LuoConversation"
	panel.theme=_theme_resource
	panel.add_theme_stylebox_override("panel",_panel_style(PAPER,BORDER,6,1,0))
	panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	panel.offset_left=24
	panel.offset_right=-24
	panel.offset_top=-190
	panel.offset_bottom=-16
	_luo_dialogue.add_child(panel)
	var margin:=MarginContainer.new()
	for side: String in ["left","right","top","bottom"]:margin.add_theme_constant_override("margin_"+side,16)
	panel.add_child(margin)
	var column:=VBoxContainer.new()
	column.add_theme_constant_override("separation",10)
	margin.add_child(column)
	column.add_child(_make_label(str(data.speaker)+" · "+str(data.role),20,INK,false,"LuoTalkName"))
	var text:=_make_label(str(data.greeting),18,INK,true,"LuoTalkText")
	column.add_child(text)
	var row:=HBoxContainer.new()
	row.add_theme_constant_override("separation",12)
	column.add_child(row)
	for choice: Dictionary in data.choices:
		var reply:=str(choice.reply)
		row.add_child(_make_button(str(choice.label),"LuoTalk_"+str(choice.id),func():text.text=reply))
	row.add_child(_make_button(str(data.leave),"LuoTalkClose",_close_luo_talk))

func _close_luo_talk() -> void:
	if not is_instance_valid(_luo_dialogue):return
	for control_name: String in ["LuoTalkName","LuoTalkText","LuoTalk_cat","LuoTalk_work","LuoTalkClose"]:
		_control_registry.erase(control_name)
	_luo_dialogue.queue_free()
	_luo_dialogue=null
	_menu_open=false
	_life.citizens.luo.finish_talk()
	if is_instance_valid(_town_walker):_town_walker.active=_snapshot().phase=="ready"
