extends "res://addons/cultivation_mode/chengdu_first_street_mode_view.gd"
## Full-frame city exploration on the chapter's existing session.

const Book := preload("res://addons/cultivation_mode/shu_book_paper.gd")
const Chart := preload("res://addons/cultivation_mode/shu_chengdu_chart.gd")
const Districts := preload("res://addons/cultivation_mode/shu_chengdu_districts.gd")
const DistrictLife := preload("res://addons/cultivation_mode/shu_chengdu_life.gd")
const DistrictWalker := preload("res://addons/cultivation_mode/shu_chengdu_district_walker.gd")
const DistrictMap := preload("res://addons/cultivation_mode/shu_chengdu_district_map.gd")
const ESTABLISHED_RESIDENTS := "res://assets/data/chengdu-established-residents.json"
const DISTRICT_STORIES := [
	["res://assets/data/chengdu-brocade-route.json", "res://assets/data/chengdu-brocade-story.json"],
	["res://assets/data/chengdu-scale-route.json", "res://assets/data/chengdu-scale-story.json"],
	["res://assets/data/chengdu-ferry-light-route.json", "res://assets/data/chengdu-ferry-light-story.json"],
	["res://assets/data/chengdu-rain-page-route.json", "res://assets/data/chengdu-rain-page-story.json"],
	["res://assets/data/chengdu-links-route.json", "res://assets/data/chengdu-links-story.json"],
	["res://assets/data/chengdu-neighbors-route.json", "res://assets/data/chengdu-neighbors-story.json"],
	["res://assets/data/chengdu-outskirts-route.json", "res://assets/data/chengdu-outskirts-story.json"],
	["res://assets/data/chengdu-city-banks-route.json", "res://assets/data/chengdu-city-banks-story.json"],
	["res://assets/data/chengdu-north-markets-route.json", "res://assets/data/chengdu-north-markets-story.json"],
	["res://assets/data/chengdu-south-water-route.json", "res://assets/data/chengdu-south-water-story.json"],
	["res://assets/data/chengdu-city-loops-route.json", "res://assets/data/chengdu-city-loops-story.json"],
]
const HUD_FONT_SOURCE := "res://assets/fonts/source-chengdu-hud.json"
const Travel := preload("res://addons/cultivation_mode/shu_chengdu_travel.gd")
const CHROME_PAPER := Color("#f6eedc")
const CHROME_LINE := Color("#958366")
const FOCUS_INK := Color("#8c422f")
const PANEL_TITLES := {"map": "成都舆图", "journal": "行旅手札", "menu": "行旅菜单"}
const PANEL_OPENERS := {"map": "CityMapButton", "journal": "CityJournalButton", "menu": "CityMenuButton"}
const TOAST_SECONDS := 2.4

var chapter_view: Control
var _sheet := ""
var _sheet_cover: ColorRect
var _sheet_panel: PanelContainer
var _chart_columns: BoxContainer
var _hud_clock: PanelContainer
var _hud_tools: HBoxContainer
var _toast: PanelContainer
var _toast_text := ""
var _toast_left := 0.0
var _city_window: Window
var _previous_scale_mode: Window.ContentScaleMode
var _previous_scale_factor := 1.0
var _full_chart := false
var _atlas_destination := ""
var _district_residents: Dictionary
var _district_profiles: Dictionary
var _district_story_stops: Dictionary
var _district_story_actions: Dictionary
var _district_story_events: Dictionary


func _ready() -> void:
	_city_window = get_window()
	_previous_scale_mode = _city_window.content_scale_mode
	_previous_scale_factor = _city_window.content_scale_factor
	# Finish the platform resize before changing its active render rectangle.
	_city_window.size_changed.connect(_layout_window, CONNECT_DEFERRED)
	_layout_window.call_deferred()
	_dynamic = chapter_view.opera_motion
	development_tools_enabled = false
	_view_mode = "game"
	_theme_resource = _make_theme()
	var font := _theme_resource.default_font.duplicate() as Font
	var fb_list: Array[Font] = []
	if font is FontFile:
		for f_prev: Font in (font as FontFile).fallbacks:
			if f_prev != null and not fb_list.has(f_prev):
				fb_list.append(f_prev)
	for fp: String in [
		str(chapter_view.JOURNEY_FONT_PATH),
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
		if ResourceLoader.exists(fp):
			var f_res := load(fp) as Font
			if f_res != null and not fb_list.has(f_res):
				fb_list.append(f_res)
	font.fallbacks = fb_list
	_theme_resource.default_font = font
	theme = _theme_resource
	for paths: Array in DISTRICT_STORIES:
		var layout: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(paths[0]))
		var story: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(paths[1]))
		_register_district_residents(layout.residents)
		_district_profiles.merge(story.resident_profiles)
		_district_story_stops.merge(story.stops)
		_district_story_actions.merge(story.actions)
		_district_story_events.merge(story.events)
	_register_district_residents(JSON.parse_string(FileAccess.get_file_as_string(ESTABLISHED_RESIDENTS)))
	show_session()


func _register_district_residents(layout: Dictionary) -> void:
	for district: String in layout:
		var residents: Dictionary = layout[district]
		if _district_residents.has(district):
			_district_residents[district].destinations.merge(residents.destinations)
			_district_residents[district].people.append_array(residents.people)
		else:
			_district_residents[district] = residents


func _exit_tree() -> void:
	if is_instance_valid(_city_window):
		_city_window.size_changed.disconnect(_layout_window)
		_city_window.content_scale_factor = _previous_scale_factor
		_city_window.content_scale_mode = _previous_scale_mode


func _layout_window() -> void:
	# On narrow screens use the real canvas, so the city controls keep their
	# readable type and hit areas instead of scaling down with a 1440px frame.
	var pixel_ratio := maxf(1.0, DisplayServer.screen_get_scale()) if OS.has_feature("web") else 1.0
	var dimensions := Vector2(_city_window.size) / pixel_ratio
	var narrow := dimensions.x < 700.0 or dimensions.x / maxf(dimensions.y, 1.0) < 1.15
	var mode := Window.CONTENT_SCALE_MODE_DISABLED if narrow else _previous_scale_mode
	if _city_window.content_scale_mode != mode:
		_city_window.content_scale_mode = mode
	var factor := _previous_scale_factor * pixel_ratio if narrow else _previous_scale_factor
	if not is_equal_approx(_city_window.content_scale_factor, factor):
		_city_window.content_scale_factor = factor


func show_session() -> void:
	if _session != chapter_view._session:
		_sheet = ""
		_menu_open = false
		_toast_text = ""
		_toast_left = 0.0
		_full_chart = false
		_atlas_destination = ""
	_session = chapter_view._session
	_store = chapter_view._store
	_catalog = chapter_view._catalog
	_active_index = chapter_view._active_index
	_selected_index = _active_index
	_saved_revision = chapter_view._saved_revision
	_render()


func _render() -> void:
	if not Districts.contains(str(_snapshot().get("scene", ""))):
		chapter_view._render()
		return
	if _snapshot().phase != "ready" and _sheet != "menu":
		_sheet = ""
	_sheet_cover = null
	_sheet_panel = null
	_chart_columns = null
	super._render()
	_build_chrome()
	if is_instance_valid(chapter_view) and chapter_view.has_method("_inject_chengdu_hud_buttons"):
		chapter_view.call("_inject_chengdu_hud_buttons")
	if is_instance_valid(_portrait_bar):
		_portrait_bar.add_theme_stylebox_override("panel", Book.paper(Book.SCROLL))
	_sync_sound_state()
	if not _sheet.is_empty() and _sheet != "menu":
		_build_sheet()
	var cancel := ui_control("ConfirmCancelButton")
	if not _sheet.is_empty() or is_instance_valid(cancel):
		_enable_background_input(false)
	if is_instance_valid(cancel):
		_focus_later(cancel)


func _build_header() -> PanelContainer:
	var unused_header := PanelContainer.new()
	unused_header.hide()
	return unused_header


func _build_scene_column() -> Control:
	_scene_panel = PanelContainer.new()
	_scene_panel.name = "ScenePanel"
	_scene_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scene_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_register_control(_scene_panel)
	_scene_surface = Control.new()
	_scene_surface.name = "SceneSurface"
	_scene_surface.clip_contents = true
	_scene_surface.mouse_filter = Control.MOUSE_FILTER_PASS
	_register_control(_scene_surface)
	_scene_panel.add_child(_scene_surface)
	_scene_description = null
	_build_scene_surface(_current_scene())
	return _scene_panel


func _build_scene_surface(scene_info: Dictionary) -> void:
	var state := _snapshot()
	var scene_id := str(state.scene)
	var previous := str(_visual_state.get("district", ""))
	if previous != scene_id:
		_visual_state.erase("camera")
		_visual_state.erase("point")
		if not previous.is_empty():
			_toast_text = str(scene_info.label)
			_toast_left = TOAST_SECONDS
	if scene_id != Travel.SCENE:
		_build_district_surface(scene_id, scene_info, state)
		_add_district_life(state)
		return
	super._build_scene_surface(scene_info)
	_visual_state.district = scene_id
	_town_walker.install_street_roaming()
	_session.southgate_resident_foot = _town_walker.resident_foot
	chapter_view.opera_motion = _dynamic
	chapter_view.add_opera_stage(_town_walker, _town_walker)
	var stand := preload("res://addons/cultivation_mode/shu_city_ink_stand.gd").new()
	stand.setup(_town_walker)
	var stage: Node = _town_walker._stage
	var sound: Node = chapter_view._chengdu_sound
	sound.bind_walker(_town_walker)
	stage.actors.player.foot_planted.connect(sound.foot_planted.bind(_town_walker))
	stage.greeting = preload("res://addons/cultivation_mode/shu_seller_greeting.gd").new()
	var greeting_at_counter: bool = str(_snapshot().get("event", {}).get("id", "")).begins_with("dock_keeper") and stage.keeper_at_counter()
	if not stage.keeper_at_counter():
		_visual_state.greeting = 0.0
		_visual_state.erase("cup_rest")
	stage.greeting.setup(stage, _visual_state, greeting_at_counter)
	_town_walker.place_discovered.connect(_on_place_discovered)
	_style_walk_markers()
	_add_district_life(state)


func _add_district_life(state: Dictionary) -> void:
	var profile := Districts.life_at(str(state.scene))
	if not profile.is_empty():
		var mobile: bool = _town_walker is DistrictWalker and _town_walker.has_resident(profile.speaker)
		DistrictLife.new().install(_town_walker, profile, state, _current_pack().characters, not mobile)


func _build_district_surface(scene_id: String, scene_info: Dictionary, state: Dictionary) -> void:
	if str(state.run_id) != _visual_run:
		_visual_run = str(state.run_id)
		_visual_state = {"elapsed": 0.0}
	_visual_state.district = scene_id
	var walker := DistrictWalker.new()
	_town_walker = walker
	walker.name = "TownWalker"
	walker.painting = load(str(scene_info.background)) as Texture2D
	var composition: Dictionary = Districts.layout().districts[scene_id]
	walker.view_lift = float(composition.get("camera_lift", 0.0))
	walker.view_zoom = float(composition.get("camera_zoom", 1.0))
	walker.release_exploration = true
	walker.dynamic = _dynamic
	walker.visual_state = _visual_state
	walker.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_scene_surface.add_child(walker)
	_register_control(walker)
	var active: bool = state.phase == "ready" and not _menu_open and _confirmation.is_empty()
	var definition: Dictionary = _current_pack().walks.scenes[scene_id].duplicate(true)
	var resident_actions := {}
	for id: String in definition.interactions.keys():
		if not _district_story_stops.has(id):
			continue
		var action: Dictionary = _current_pack().actions[id]
		var flags: Dictionary = action.conditions.flags
		if not flags.keys().all(func(key): return state.flags.get(key, false) == flags[key]):
			definition.interactions.erase(id)
		elif not str(action.character).is_empty():
			resident_actions[action.character] = id
	var residents: Dictionary = _district_residents.get(scene_id, {})
	var daily: Dictionary = Districts.life_at(scene_id)
	if not daily.is_empty() and not daily.art.is_empty() and not resident_actions.has(daily.speaker):
		for person: Dictionary in residents.get("people", []):
			if person.id == daily.speaker:
				resident_actions[person.id] = Districts.life_spot(scene_id)
				break
	walker.setup(_session, scene_id, definition,
		_theme_resource.default_font, active)
	walker.interaction_requested.connect(_on_town_interaction)
	walker.feedback.connect(_on_town_feedback)
	var sound: Node = chapter_view._chengdu_sound
	sound.bind_walker(walker)
	walker._stage.actors.player.foot_planted.connect(sound.foot_planted.bind(walker))
	_style_walk_markers()
	if not residents.is_empty():
		walker.install_residents(residents, resident_actions)
		_session.district_resident_foot = walker.resident_foot_for_scene
		walker.resident_greeted.connect(_greet_district_resident)
	if scene_id == "chengdu_brocade" and state.flags.get("brocade_note_closed", false):
		var signed: bool = state.flags.brocade_note_signed
		_set_district_paper(walker, "BrocadeAttribution", "丁素弦织" if signed else "织坊账",
			Vector2(698, 605) if signed else Vector2(691, 632), -0.034 if signed else -0.14, signed)
	if scene_id == "chengdu_market" and state.flags.get("scale_note_closed", false):
		var public_display: bool = state.flags.scale_note_public
		_set_district_paper(walker, "ScaleNotice", "先称空匣" if public_display else "匣重  货重",
			Vector2(374, 509) if public_display else Vector2(438, 545), -0.032 if public_display else -0.06, public_display)


func _greet_district_resident(id: String) -> void:
	var person: Dictionary = _district_profiles[id]
	_show_toast(_current_pack().characters[id].name + " · " + person.opening_line + "\n" + person.background, 7.0)


func _set_district_paper(walker: Control, node_name: String, text: String, at: Vector2, tilt: float, ochre: bool) -> void:
	var label := _make_label(text, 20, Color("#5f4631"), false)
	label.add_theme_font_override("font", _theme_resource.default_font)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var paper := PanelContainer.new()
	paper.name = node_name
	paper.position = at
	paper.rotation = tilt
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	paper.add_theme_stylebox_override("panel", _panel_style(
		Color("#edd8a6") if ochre else Color("#cdb892"), Color("#795b43"), 1, 1, 5))
	walker._foreground.add_child(paper)
	paper.add_child(label)


func _style_walk_markers() -> void:
	for marker: Button in _town_walker._markers.values():
		Book.bind_slip(marker)
		marker.add_theme_stylebox_override("focus", _focus_style())


func _create_walker() -> Control:
	var walker := super._create_walker()
	walker.release_exploration = true
	return walker


func _build_chrome() -> void:
	var state := _snapshot()
	var clock: Dictionary = _current_pack().rules.clock
	var stamp := "第%d日 · %s    精力 %d" % [int(state.day), str(clock.slots[int(state.slot)]), int(state.stats.energy)]
	if state.scene != Travel.SCENE:
		stamp = str(_current_scene().label) + "   ·   " + stamp
	_hud_clock = _paper("CityClock")
	var time_row := HBoxContainer.new()
	time_row.add_theme_constant_override("separation", 8)
	_hud_clock.add_child(time_row)
	time_row.add_child(_make_label(stamp, 18, INK, false, "CityClockLabel"))
	time_row.add_child(Book.tea_level(state.stats.energy, _current_pack().rules.stats))
	_hud_clock.tooltip_text = _clock_and_location_text()
	_add_chrome(_hud_clock)

	_hud_tools = HBoxContainer.new()
	_hud_tools.name = "CityTools"
	_hud_tools.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_tools.add_theme_constant_override("separation", 6)
	var ready: bool = state.phase == "ready"
	var map := _make_button("舆图", "CityMapButton", _toggle_sheet.bind("map"), not ready)
	map.tooltip_text = "成都舆图 · M"
	_hud_tools.add_child(map)
	var journal := _make_button("手札", "CityJournalButton", _toggle_sheet.bind("journal"), not ready)
	journal.tooltip_text = "行旅手札 · J"
	_hud_tools.add_child(journal)
	var menu := _make_button("菜单", "CityMenuButton", _toggle_menu)
	menu.tooltip_text = "行旅菜单 · Esc"
	_hud_tools.add_child(menu)
	_add_chrome(_hud_tools)

	_toast = _paper("CityFeedback")
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast.add_child(_make_label(_toast_text, 18, INK, false, "StatusLabel"))
	_add_chrome(_toast)
	_toast.visible = _toast_left > 0 and ready and _sheet.is_empty()
	_sync_responsive_sizes()


func _add_chrome(control: Control) -> void:
	_screen.add_child(control)
	for name_of_cover: String in ["SouthgateDialoguePanel", "CityMenuCover", "CityConfirmationCover"]:
		var below := _screen.get_node_or_null(name_of_cover)
		if below != null:
			_screen.move_child(control, below.get_index())
			break


func _paper(node_name: String) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.name = node_name
	panel.add_theme_stylebox_override("panel", Book.paper(Book.BOOKMARK))
	_register_control(panel)
	return panel


func _focus_style() -> StyleBoxFlat:
	var focus := _panel_style(Color.TRANSPARENT, FOCUS_INK, 5, 3, 0)
	focus.draw_center = false
	return focus


func _make_button(text: String, node_name: String, callback: Callable = Callable(), disabled: bool = false) -> Button:
	var button := super._make_button(text, node_name, callback, disabled)
	button.focus_mode = Control.FOCUS_NONE if disabled else Control.FOCUS_ALL
	button.custom_minimum_size.y = 44
	Book.bind_slip(button)
	button.add_theme_stylebox_override("focus", _focus_style())
	return button


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			if not _confirmation.is_empty():
				_cancel_confirmation()
				_focus_later(ui_control("CityMenuButton"))
			elif not _sheet.is_empty():
				_close_sheet()
			else:
				_toggle_menu()
			get_viewport().set_input_as_handled()
			return
		if event.keycode in [KEY_M, KEY_J] and not _menu_open and _confirmation.is_empty() and _snapshot().phase == "ready":
			_toggle_sheet("map" if event.keycode == KEY_M else "journal")
			get_viewport().set_input_as_handled()
			return
	if _sheet.is_empty() and _confirmation.is_empty():
		super._input(event)


func _toggle_menu() -> void:
	_toggle_sheet("menu")


func _toggle_sheet(kind: String) -> void:
	if _sheet == kind:
		_close_sheet()
		return
	if not PANEL_TITLES.has(kind) or not _confirmation.is_empty() or (kind != "menu" and _snapshot().phase != "ready"):
		return
	if not _sheet.is_empty():
		_close_sheet(false)
	_sheet = kind
	_sync_sound_state()
	if kind == "journal": chapter_view.play_journal_sound()
	_menu_open = kind == "menu"
	_build_sheet()


func _close_sheet(restore_focus: bool = true) -> void:
	var opener := str(PANEL_OPENERS.get(_sheet, ""))
	_sheet = ""
	_menu_open = false
	if is_instance_valid(_sheet_cover):
		_sheet_cover.hide()
		_sheet_cover.queue_free()
	_sheet_cover = null
	_sheet_panel = null
	_chart_columns = null
	_enable_background_input(true)
	_sync_sound_state()
	if restore_focus:
		_focus_later(ui_control(opener))


func _focus_later(control: Control) -> void:
	if is_instance_valid(control):
		_focus_if_available.call_deferred(control)


func _focus_if_available(control: Control) -> void:
	if is_instance_valid(control) and control.is_visible_in_tree() and control.focus_mode != Control.FOCUS_NONE:
		control.grab_focus()


func _enable_background_input(enabled: bool) -> void:
	if is_instance_valid(chapter_view) and chapter_view.has_method("set_city_chrome_enabled"):
		chapter_view.call("set_city_chrome_enabled", enabled)
	if is_instance_valid(_town_walker):
		_town_walker.active = enabled and _snapshot().phase == "ready" and _confirmation.is_empty()
		if not enabled:
			_town_walker.cancel_walk()
			_town_walker._clear_input()
	if is_instance_valid(_toast):
		_toast.visible = enabled and _toast_left > 0 and _snapshot().phase == "ready"
	if is_instance_valid(_hud_tools):
		for button: Button in _hud_tools.get_children():
			button.focus_mode = Control.FOCUS_ALL if enabled and not button.disabled else Control.FOCUS_NONE
	if is_instance_valid(_portrait_bar):
		for button: Button in _portrait_bar.find_children("*", "Button", true, false):
			button.focus_mode = Control.FOCUS_ALL if enabled and not button.disabled else Control.FOCUS_NONE


func _build_city_menu() -> void:
	_build_sheet()


func _build_sheet() -> void:
	_enable_background_input(false)
	_sheet_cover = ColorRect.new()
	_sheet_cover.name = "CityMenuCover" if _sheet == "menu" else "CityFieldCover"
	_sheet_cover.color = Color(0.16, 0.15, 0.11, 0.45)
	_sheet_cover.mouse_filter = Control.MOUSE_FILTER_STOP
	_sheet_cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_screen.add_child(_sheet_cover)
	_sheet_panel = _paper("CitySheet")
	_sheet_cover.add_child(_sheet_panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	_sheet_panel.add_child(column)
	var heading := HBoxContainer.new()
	column.add_child(heading)
	var title := _make_label(PANEL_TITLES[_sheet], 23, TEAL, false)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(title)
	var close := _make_button("合上", "CityMenuCloseButton" if _sheet == "menu" else "CitySheetCloseButton", _close_sheet)
	heading.add_child(close)
	var rule := HSeparator.new()
	column.add_child(rule)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 8)
	scroll.add_child(content)
	match _sheet:
		"map": _build_chart_content(content)
		"journal": _build_journal_content(content)
		"menu": _build_menu_content(content)
	_layout_sheet()
	_focus_later(close)


func _layout_sheet() -> void:
	if not is_instance_valid(_sheet_panel):
		return
	var viewport := get_viewport_rect().size
	var atlas_open: bool = _sheet == "map" and (_full_chart or _snapshot().scene != Travel.SCENE)
	var max_width := 1050.0 if atlas_open else (720.0 if _sheet == "map" else 580.0)
	var width := minf(viewport.x - 24.0, max_width)
	var preferred_height := 672.0 if atlas_open else 542.0
	if _sheet == "map" and not atlas_open and width < 455.0:
		preferred_height = 650.0
	elif _sheet == "menu":
		preferred_height = 260.0
	var height := minf(viewport.y - 24.0, preferred_height)
	_sheet_panel.position = ((viewport - Vector2(width, height)) * 0.5).floor()
	_sheet_panel.size = Vector2(width, height)
	if is_instance_valid(_chart_columns):
		_chart_columns.vertical = width < (665.0 if atlas_open else 455.0)


func _build_chart_content(content: VBoxContainer) -> void:
	var scene_id := str(_snapshot().scene)
	if scene_id != Travel.SCENE or _full_chart:
		_build_district_chart(content, scene_id)
		return
	content.add_child(_make_button("看全城图", "CityDistrictChart", _switch_chart.bind(true)))
	content.add_child(_make_label("朱点是你所在。沿街走过的地方，可从舆图直达。", 18, MUTED_INK))
	var stops: Dictionary = _session.chengdu_chart_stops()
	_chart_columns = BoxContainer.new()
	_chart_columns.add_theme_constant_override("separation", 16)
	content.add_child(_chart_columns)
	var overview := Chart.new()
	overview.player = _town_walker.player_position
	overview.destinations = stops
	_chart_columns.add_child(overview)
	var destinations := VBoxContainer.new()
	destinations.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	destinations.size_flags_stretch_ratio = 1.55
	destinations.add_theme_constant_override("separation", 5)
	_chart_columns.add_child(destinations)
	for id: String in stops:
		var stop: Dictionary = stops[id]
		if id in ["bench", "herb"] and not stop.visited:
			continue
		var row := HBoxContainer.new()
		destinations.add_child(row)
		var label := _make_label(stop.label, 19, INK)
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(label)
		var at_stop: bool = _town_walker.player_position.distance_to(Travel.point(stop.point)) <= 2.0
		var button := _make_button("在此" if at_stop else ("直达" if stop.visited else "未到访"), "CityTravel_" + id, _fast_travel.bind(id), at_stop or not stop.visited)
		button.accessibility_name = "直达" + str(stop.label) if not button.disabled else str(stop.label) + " · " + button.text
		button.tooltip_text = button.accessibility_name
		row.add_child(button)
		button.focus_entered.connect(overview.highlight.bind(id))
		button.focus_exited.connect(overview.highlight.bind(""))
		button.mouse_entered.connect(overview.highlight.bind(id))
		button.mouse_exited.connect(overview.highlight.bind(""))
	content.add_child(HSeparator.new())
	var exits := HFlowContainer.new()
	exits.add_theme_constant_override("h_separation", 8)
	content.add_child(exits)
	exits.add_child(_make_button("走到桥头回集镇", "ReturnToJourneyTownButton", _walk_to_bridge_exit))
	_append_life_spot(exits, scene_id)
	_append_district_gates(exits, scene_id)
	for action: Dictionary in _session.available_actions():
		if not action.enabled:
			continue
		var caption := str(action.label)
		if int(action.duration) > 0 or not action.costs.is_empty():
			caption += " · " + _action_preview_text(action)
		exits.add_child(_make_button(caption, "ActionButton_" + str(action.id), _run_journey_action.bind(action.id)))


func _switch_chart(show_full: bool) -> void:
	_full_chart = show_full
	_close_sheet(false)
	_toggle_sheet("map")


func _build_district_chart(content: VBoxContainer, scene_id: String) -> void:
	if scene_id == Travel.SCENE:
		content.add_child(_make_button("看首街图", "CityStreetChart", _switch_chart.bind(false)))
	var chart := DistrictMap.new()
	_chart_columns = chart
	content.add_child(chart)
	chart.setup(scene_id, _atlas_destination, _theme_resource.default_font, _make_button, _follow_atlas)
	var exits := HFlowContainer.new()
	exits.add_theme_constant_override("h_separation", 8)
	content.add_child(exits)
	_append_life_spot(exits, scene_id)
	_append_district_gates(exits, scene_id)


func _follow_atlas(gate_id: String, destination: String) -> void:
	_atlas_destination = destination
	_walk_to_district_gate(gate_id)


func _append_life_spot(row: Control, scene_id: String) -> void:
	var profile := Districts.life_at(scene_id)
	if not profile.is_empty():
		row.add_child(_make_button(str(profile.label), "CityLifeSpot",
			_walk_to_district_gate.bind(Districts.life_spot(scene_id))))


func _append_district_gates(row: Control, scene_id: String) -> void:
	for gate: Dictionary in Districts.gates_for(scene_id):
		var interaction: Dictionary = _town_walker.definition.interactions[gate.id]
		row.add_child(_make_button("走到：" + str(interaction.label), "CityGate_" + str(gate.id),
			_walk_to_district_gate.bind(str(gate.id))))


func _walk_to_district_gate(id: String) -> void:
	_close_sheet(false)
	if is_instance_valid(_town_walker) and _town_walker._current():
		_town_walker._request_interaction(id)


func _fast_travel(id: String) -> void:
	if _sheet != "map" or not is_instance_valid(_town_walker):
		return
	var stop: Dictionary = _session.chengdu_chart_stops().get(id, {})
	if stop.is_empty() or not stop.visited:
		return
	var walking: Dictionary = _session.walk_view()
	var path: Array[Vector2] = _town_walker.navigation.route(_town_walker.player_position.round(), Travel.point(stop.point))
	var result: Dictionary = _session.chengdu_fast_travel(id, path, walking.run_id, walking.revision)
	_close_sheet()
	if not result.ok:
		_show_toast(str(result.reason))
		return
	# The existing walker restores the authoritative feet and re-centers the view.
	_visual_state.erase("camera")
	_show_toast("已到 · " + str(stop.label))
	_render()
	_focus_later(ui_control("CityMapButton"))


func _walk_to_bridge_exit() -> void:
	_close_sheet(false)
	if is_instance_valid(_town_walker) and _town_walker._current():
		_town_walker._request_interaction("dock_exit")


func _run_journey_action(id: String) -> void:
	_close_sheet(false)
	chapter_view._run_action(id)


func _build_journal_content(content: VBoxContainer) -> void:
	var state := _snapshot()
	content.add_child(_make_label("接下来", 20, CINNABAR, false))
	content.add_child(_make_label(_next_city_step(), 19, INK, true, "CityJournalNext"))
	content.add_child(HSeparator.new())
	content.add_child(_make_label("街巷回报", 20, CINNABAR, false))
	var readout: String = chapter_view.city_growth_hud_text()
	if not readout.is_empty():
		content.add_child(_make_label(readout, 18, TEAL, true, "CityGrowthReadout"))
	var all_receipts: Array = state.journal
	var shown := 0
	for index in range(all_receipts.size() - 1, -1, -1):
		var receipt: Dictionary = all_receipts[index]
		var before: String = receipt.get("before", {}).get("scene", "")
		var after: String = receipt.get("after", {}).get("scene", "")
		if not Districts.contains(before) and not Districts.contains(after) and before != "dye_court" and after != "dye_court":
			continue
		if receipt.has("interaction_id") and receipt.get("delta", {}).get("slots", 0) == 0 and receipt.get("delta", {}).get("stats", {}).is_empty() and before == after and not _is_resident_note(receipt) and not _is_district_note(receipt):
			continue # Approaching a speaker is recorded, but their settled choices carry the useful details.
		content.add_child(_make_label(str(receipt.get("message", "")), 18, INK, true, "CityJournalReceipt_" + str(shown)))
		content.add_child(_make_label(_receipt_summary(receipt), 17, TEAL))
		shown += 1
		if shown >= 6:
			break
	if shown == 0:
		content.add_child(_make_label("这一页还空着。", 18, MUTED_INK))
	content.add_child(HSeparator.new())
	content.add_child(_make_label("点石路或用方向键／WASD 行走。按住、双击石路，或按住 Shift 小跑。靠近后可点人物与物件，也可用 Tab 选中、回车确认。", 17, MUTED_INK))


func _is_resident_note(receipt: Dictionary) -> bool:
	var resident_id := str(receipt.get("interaction_id", ""))
	return not resident_id.is_empty() and str(receipt.get("action_id", "")) == "meet_" + resident_id


func _is_district_note(receipt: Dictionary) -> bool:
	var action: String = receipt.get("action_id", "")
	return action.begins_with("district_look_") or not _district_story_actions.get(action, {}).get("set_flags", {}).is_empty()


func _ordinary_result_message(receipt: Dictionary) -> String:
	var message := super._ordinary_result_message(receipt)
	var action := str(receipt.get("action_id", ""))
	var daily_choice := action.begins_with("district_life_") and not action.begins_with("district_life_open_")
	if _is_resident_note(receipt) or _is_district_note(receipt) or daily_choice or action in ["letters_delivered", "letters_withdrawn"]:
		_show_toast(message, 5.0)
	return message


func _next_city_step() -> String:
	var state := _snapshot()
	var north_trade := _north_trade_next_step(state)
	if not north_trade.is_empty():
		return north_trade
	var banks := _banks_next_step(state)
	if not banks.is_empty():
		return banks
	var outskirts := _outskirts_next_step(state)
	if not outskirts.is_empty():
		return outskirts
	var neighbor_story := _neighbors_next_step(state)
	if not neighbor_story.is_empty():
		return neighbor_story
	var local_story := _city_links_next_step(state)
	if not local_story.is_empty():
		return local_story
	var rain_step := _rain_page_next_step(state)
	if not rain_step.is_empty():
		return rain_step
	var ferry_step := _ferry_light_next_step(state)
	if not ferry_step.is_empty():
		return ferry_step
	var scale_step := _scale_next_step(state)
	var brocade := _brocade_next_step(state)
	if not scale_step.is_empty() and (brocade.is_empty() or (
		state.flags.get("scale_note_open", false) and state.scene not in ["chengdu_brocade", "chengdu_willow"]
	)):
		return scale_step
	if not brocade.is_empty():
		return brocade
	if state.scene != Travel.SCENE:
		return str(_current_scene().description)
	var flags: Dictionary = state.flags
	if flags.get("pair_invited", false) and not flags.get("pair_done", false):
		return "听岚在万里桥等你，去桥脚与她过桥。"
	if flags.get("opera_shown", false):
		if not flags.get("shadow_form_insight", false): return "面摊灶灯前，阿圆肯再补演一回。"
		if not flags.get("city_late_ferry_seen", false): return "可到桥脚看末船，或回面摊还凳。"
		return "回面摊还凳，次晨再来认红绳。" if not flags.get("opera_returned", false) else "次晨可回面摊看看，还能问起昨夜那场戏。"
	if flags.get("opera_booked", false):
		if flags.get("opera_split", false):
			return "去桥头接下折。" if flags.get("opera_fold", false) else "先在面摊开上折。"
		return "去染巷小院开场。" if flags.get("opera_yard", false) else "到桥头晚货口开场。"
	if flags.get("opera_prepared", false):
		return "看看药铺门前、桥头货口和小院末排，再回院定场。"
	if flags.get("opera_started", false):
		return "去三岔口进染巷量幕，或到桥头陪程守安试路。"
	if flags.get("tally_carried", false):
		return chapter_view._next_step()
	if _session.chengdu_chart_stops().get("bench", {}).get("visited", false):
		return "面摊边的长凳系了红绳。走近看看。"
	return "沿万里桥过南门，到茶铺一带看看街坊在忙什么。"


func _north_trade_next_step(state: Dictionary) -> String:
	var flags: Dictionary = state.flags
	if state.scene in ["chengdu_north_gate", "chengdu_silk_market"] and not flags.north_trade_silk_closed:
		if not flags.north_trade_silk_open:
			return "到罗城北门问阎衡谷怎么过一担三篮。"
		if not flags.north_trade_silk_list:
			return "在北门棚边看湿牒背面的三道细墨。"
		if not flags.north_trade_silk_weave:
			return "到通真观外看看旧篓编口。"
		if not flags.north_trade_silk_identified:
			return "把湿牒和编口都讲给蚕市的傅洗染。"
		return "请罗桑枝给三家定下交篮的次序。"
	if state.scene in ["chengdu_jiaozi_stall", "chengdu_paper_court"] and not flags.north_trade_cash_closed:
		if not flags.north_trade_cash_open:
			return "到市街交子柜，问乔红签为什么两张纸只兑一笔。"
		if not flags.north_trade_cash_ledger:
			return "翻看柜侧木册里的一笔存交和两联验记。"
		if not flags.north_trade_cash_example:
			return "到净众寺抄纸院，问杜霁秋哪半联交给客人。"
		if not flags.north_trade_cash_identified:
			return "回交子柜，和赖合生一起分辨两联。"
		return "和乔红签定下以后给人核账的办法。"
	return ""


func _banks_next_step(state: Dictionary) -> String:
	var flags: Dictionary = state.flags
	var scene: String = state.scene
	if scene in ["chengdu_jiangnan", "chengdu_kejia"] and not flags.banks_street_closed:
		if flags.banks_street_seen:
			return "回江南馆街坊，和颜晚溪定下给板车留的那一尺。"
		return "去正科甲巷找白知禾，看板车的后轮怎样回身。" if flags.banks_street_open else "到江南馆街坊与颜晚溪看看车辙。"
	if scene in ["chengdu_jinjiang_bridge", "chengdu_xue_river"] and flags.banks_paper_open and not flags.banks_paper_closed:
		if flags.banks_paper_shaded and flags.banks_paper_sunned:
			return "两处光都比过了，回竹汀请沈笺红给细字留一点白。"
		if flags.banks_paper_shaded:
			return "到锦江桥埠，借水光看纸色。"
		return "在竹汀贴着竹影比一比试笺。"
	if scene in ["chengdu_great_east_gate", "chengdu_jinjiang_bridge"] and not flags.banks_rope_closed:
		if flags.banks_rope_seen:
			return "在锦江桥埠找戴横波，定下夜里也能认的渡绳。"
		return "去锦江桥埠看系缆石内侧。" if flags.banks_rope_open else "罗城大东门的耿漏明留着一条旧绳。"
	if scene == "chengdu_xue_river" and not flags.banks_paper_closed:
		return "去江畔竹汀，接过沈笺红的两张试笺。"
	if scene in ["chengdu_tongren", "chengdu_yongling"] and not flags.banks_music_closed:
		if flags.banks_music_pipa and flags.banks_music_pipe:
			return "弦与管都认出来了，到小棚找云画音。"
		return "到永陵外径比对琵琶和排箫两幅旧图。" if flags.banks_music_open else "下同仁路石作院的罗磬生有两张旧图。"
	return ""


func _outskirts_next_step(state: Dictionary) -> String:
	var flags: Dictionary = state.flags
	if state.scene in ["chengdu_northwall", "chengdu_jingyin"] and not flags.out_drain_closed:
		if flags.out_drain_evidence:
			return "两道水线已记明白，在净因寺园林找韦露澄商量如何留记。"
		if flags.out_drain_started:
			return "去净因寺园林，比一比干砖口的浅线。"
		return "在罗城北垣找陶勘溪认墙脚两道水痕。"
	if state.scene in ["chengdu_shengxian", "chengdu_zhaojue"] and not flags.out_letter_closed:
		return "沿北郊道到昭觉寺山门，找释听宏安放送客笺。" if flags.out_letter_started else "升仙桥旁，温南白正给一张送客笺留半页空白。"
	if state.scene in ["chengdu_huanhua", "chengdu_caotang", "chengdu_qingyang_palace"] and not flags.out_poem_closed:
		return "沿溪到杜甫草堂，找井一棠校一页《客至》。" if flags.out_poem_started else "去浣花溪东汀找任穗影，站到溪边多看一回竹影。"
	return ""


func _neighbors_next_step(state: Dictionary) -> String:
	var flags: Dictionary = state.flags
	if state.scene == "chengdu_lanes" and not flags.yard_door_closed:
		return "沿巷往下找邱凝恩，拿空碗试一回门缝。" if flags.yard_door_opened else "枇杷墙边的郭起澜在找门扇停住时留下的湿印。"
	if state.scene in ["chengdu_inner", "chengdu_garden"] and not flags.garden_bench_closed:
		if flags.garden_bench_opened:
			return "去池苑石栏外，请向晚芳看看短凳磨亮的右脚。"
		if state.scene == "chengdu_inner":
			return "子城墙脚，程听溪把短凳倒扣在两桶水之间。"
	if state.scene in ["chengdu_market", "chengdu_willow"] and not flags.lamp_shadow_closed:
		if not flags.lamp_shadow_opened:
			return "" if state.scene == "chengdu_willow" or flags.scale_note_open else "问市街东边卖油灯的花荀，他为什么在灯罩上留了个缺角。"
		if not flags.lamp_shadow_low_seen or not flags.lamp_shadow_high_seen:
			return "到柳岸，分别站在开阔岸阶和高处石埠，比水光与桥栏白角。"
		return "两处都看过了，到柳岸东侧教聂洄认栏边的三角白。"
	return ""


func _city_links_next_step(state: Dictionary) -> String:
	var flags: Dictionary = state.flags
	if state.scene in ["chengdu_fuchun", "chengdu_wanli"] and not flags.get("beat_note_closed", false):
		if flags.get("beat_note_learned", false):
			return "记住轻、轻、重。从万里桥上找到冯伯，迎着风再试三下。"
		return "富春坊檐下，宋竹锦正练两轻一重的板眼。"
	if state.scene in ["chengdu_dongyu", "chengdu_tongjin"] and not flags.get("stone_note_closed", false):
		if flags.get("stone_note_ready", false):
			return "带着留出空圈的抄纸，到通锦桥找何真比认墙脚的刻痕。"
		return "东御街侧巷，秦小满正对着旧样片上一道没认准的笔。"
	return ""


func _rain_page_next_step(state: Dictionary) -> String:
	var flags: Dictionary = state.flags
	if state.scene not in ["chengdu_west_gate", "chengdu_qingyang", "chengdu_baihua", "chengdu_wuhou"] or flags.get("rain_page_closed", false):
		return ""
	if flags.get("rain_page_dry", false):
		return "修门记的淡字已经显出。到祠前同柳知衡商量怎样保存。"
	if flags.get("rain_page_protected", false):
		return "纸已夹好。往百花潭找迟菱，借背风的架托住湿纸。"
	if flags.get("rain_page_collected", false):
		return "去青羊肆找晏疏影，替湿纸备一张衬纸。"
	return "大西门墙脚，邵砾正压着一张湿了的修门记。"


func _ferry_light_next_step(state: Dictionary) -> String:
	var flags: Dictionary = state.flags
	if state.scene not in ["chengdu_yuju", "chengdu_east_gate", "chengdu_heji"] or flags.get("ferry_light_closed", false):
		return ""
	if not flags.get("ferry_light_marked", false):
		return "白汶鱼在玉局观挑菊，正给搭晚船的祖母做路签。"
	if flags.get("ferry_light_tested", false):
		return "柱眼的灯能越过篷沿。去合江亭把结果告诉晁青。"
	return "带着%s到小东门找华子稳，问灯从哪一处能照出来。" % (
		"双结" if flags.get("ferry_light_knot", false) else "燕尾签")


func _scale_next_step(state: Dictionary) -> String:
	var flags: Dictionary = state.flags
	if flags.get("scale_note_closed", false):
		return ""
	if not flags.get("scale_note_open", false):
		return "朱篷左侧，夏松正为两格秤星发愁。" if state.scene == "chengdu_market" else ""
	if flags.get("scale_note_box", false):
		if flags.get("scale_note_paper", false):
			return "旧单与空匣都对过了，回城中市街找夏松复核。"
		return "到文翁石室找徐重禾，看看原单漏抄了哪两个字。"
	if flags.get("scale_note_paper", false):
		return "去大慈寺药市找郑槐，试着称一称两只空匣。"
	return "到药市找郑槐试空匣，再去文翁石室找徐重禾比交接单。"


func _brocade_next_step(state: Dictionary) -> String:
	var flags: Dictionary = state.flags
	if flags.get("brocade_note_closed", false):
		return ""
	if not flags.get("brocade_note_open", false):
		return "织机旁，丁素弦正在翻看样锦边上的朱丝。" if state.scene == "chengdu_brocade" else ""
	var dock: bool = flags.get("brocade_note_dock", false)
	var shop: bool = flags.get("brocade_note_shop", false)
	if dock and shop:
		return "船簿和旧货签都找到了。回织锦坊找素弦议落款。"
	if dock:
		return "去城中市街找小芙，比对样锦的旧货签。"
	if shop:
		return "去柳岸河街找孟潮，抄下船簿上的那一行。"
	return "去柳岸找孟潮核船簿，也去城中市街找小芙对旧货签。"


func _build_menu_content(content: VBoxContainer) -> void:
	var actions := HFlowContainer.new()
	actions.add_theme_constant_override("h_separation", 8)
	content.add_child(actions)
	var safe: bool = _session.can_save() and not _is_performing()
	actions.add_child(_make_button("保存", "SaveButton", _save_current, not safe))
	actions.add_child(_make_button("继续存档", "LoadButton", _menu_load, _is_performing() or not _store.has_save(_current_pack())))
	actions.add_child(_make_button("重新开始", "NewRunButton", _menu_restart, _is_performing()))
	var preferences := HFlowContainer.new()
	preferences.add_theme_constant_override("h_separation", 8)
	content.add_child(preferences)
	if _active_pack_has_voices():
		preferences.add_child(_make_button(_voice_toggle_text(), "VoiceToggleButton", _toggle_voice))
	preferences.add_child(_make_button("景动" if _dynamic else "静景", "SouthgateMotion", _toggle_motion))
	if not _status_text.is_empty():
		content.add_child(_make_label(_status_text, 17, ERROR_RED if _status_is_error else TEAL))
	if not _voice_warning.is_empty():
		content.add_child(_make_label(_voice_warning, 16, CINNABAR))


func _menu_load() -> void:
	_close_sheet(false)
	_request_load_current()


func _menu_restart() -> void:
	_close_sheet(false)
	_request_new_run()


func _perform_launch(index: int, mode: String) -> void:
	chapter_view._perform_launch(index, mode)


func _save_current() -> void:
	chapter_view._save_current()


func _voice_toggle_text() -> String:
	return chapter_view._voice_toggle_text()


func _toggle_voice() -> void:
	chapter_view._toggle_voice()
	var button := ui_control("VoiceToggleButton") as Button
	if is_instance_valid(button):
		button.text = _voice_toggle_text()


func _toggle_motion() -> void:
	super._toggle_motion()
	chapter_view.opera_motion = _dynamic


func _on_town_feedback(message: String) -> void:
	if message in ["沿石路走过去。", "走近后互动。"]:
		return
	_show_toast("那里走不到，请沿桥面和石板路走。" if message.contains("走不到") else message)


func _on_place_discovered(id: String) -> void:
	if id == "bench":
		_show_toast("发现 · 面摊红绳长凳")


func _set_status(message: String, is_error: bool = false) -> void:
	super._set_status(message, is_error)
	if is_error:
		_show_toast(message)


func _show_toast(message: String, seconds: float = TOAST_SECONDS) -> void:
	if message.strip_edges().is_empty():
		return
	_toast_text = message
	_toast_left = seconds
	if not is_instance_valid(_toast):
		return
	var label := ui_control("StatusLabel") as Label
	label.text = message
	_toast.modulate.a = 1.0
	_toast.visible = _sheet.is_empty() and _snapshot().phase == "ready"
	_layout_chrome.call_deferred()


func _process(delta: float) -> void:
	super._process(delta)
	if _toast_left <= 0.0:
		return
	_toast_left -= delta
	if is_instance_valid(_toast):
		_toast.modulate.a = smoothstep(0.0, .32, _toast_left)
	if _toast_left <= 0.0 and is_instance_valid(_toast):
		_toast.hide()


func _sync_responsive_sizes() -> void:
	if is_instance_valid(_body_margin):
		for edge: String in ["left", "right", "top", "bottom"]:
			_body_margin.add_theme_constant_override("margin_" + edge, 0)
	_layout_chrome()
	_layout_portrait()
	_layout_sheet()


func _layout_chrome() -> void:
	if not is_instance_valid(_hud_tools) or not is_instance_valid(_hud_clock):
		return
	var viewport := get_viewport_rect().size
	var inset := 12.0 if viewport.x < 640.0 else 18.0
	var tools_width := _hud_tools.get_combined_minimum_size().x
	var clock_width := _hud_clock.get_combined_minimum_size().x
	var split_rows := clock_width + tools_width + inset * 3.0 > viewport.x
	_hud_clock.position = Vector2(inset, inset)
	_hud_clock.size = _hud_clock.get_combined_minimum_size()
	_hud_tools.position = Vector2(viewport.x - tools_width - inset, inset + (48.0 if split_rows else 0.0))
	_hud_tools.size = _hud_tools.get_combined_minimum_size()
	if is_instance_valid(_toast):
		var label := _toast.get_child(0) as Label
		var font := label.get_theme_font("font")
		var font_size := label.get_theme_font_size("font_size")
		var max_width := maxf(72., viewport.x - inset * 2. - 20.)
		label.autowrap_mode = TextServer.AUTOWRAP_OFF
		label.text = _toast_text
		# Wrap only long feedback. A just-created zero-width label otherwise measures a character per line.
		if font.get_string_size(_toast_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > max_width:
			var line := ""
			var lines := PackedStringArray()
			for letter in _toast_text:
				if font.get_string_size(line + letter, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > max_width:
					lines.append(line)
					line = ""
				line += letter
			lines.append(line)
			label.text = "\n".join(lines)
		_toast.reset_size()
		_toast.position = Vector2(inset, viewport.y - _toast.size.y - inset)
		# Keep interaction feedback above the campaign controls at the riverbank.
		var banner := chapter_view.get_node_or_null("CampaignCityBanner") as Control
		if is_instance_valid(banner) and banner.visible:
			_toast.position.y = maxf(114, viewport.y - maxf(banner.size.y, banner.get_combined_minimum_size().y) - _toast.size.y - 24)


func _layout_portrait() -> void:
	if not is_instance_valid(_portrait_bar):
		return
	var viewport := get_viewport_rect().size
	var inset := 12.0 if viewport.x < 640.0 else 18.0
	var row := _portrait_bar.get_child(0) as HBoxContainer
	var card := row.get_child(0) as PanelContainer
	card.hide()
	var spacing := 0
	row.add_theme_constant_override("separation", spacing)
	var choices := _portrait_bar.find_child("CityChoices", true, false) as HFlowContainer
	if is_instance_valid(choices):
		var card_width := card.get_combined_minimum_size().x + spacing if card.visible else 0.0
		for button: Button in choices.get_children():
			button.custom_minimum_size.x = clampf(viewport.x - inset * 2.0 - card_width - 38.0, 90.0, 350.0)
	if not _portrait_bar.minimum_size_changed.is_connected(_layout_portrait):
		_portrait_bar.minimum_size_changed.connect(_layout_portrait, CONNECT_DEFERRED)
	_portrait_bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_portrait_bar.offset_left = inset
	_portrait_bar.offset_right = -inset
	_portrait_bar.offset_bottom = -inset
	_portrait_bar.offset_top = -_portrait_bar.get_combined_minimum_size().y - inset
	if is_instance_valid(_town_walker):
		var stage := _town_walker.get_node_or_null("OperaStage")
		if stage != null: stage.set_dialogue_panel(_portrait_bar)


func _build_event_content(parent: VBoxContainer, state: Dictionary) -> void:
	var line: Dictionary = _session.event_view()
	var event_id: String = line.get("event_id", "")
	if event_id in ["bench_visit", "wharf_visit", "city_ink_study"] or _district_story_events.has(event_id) or (event_id.begins_with("street_herb_apprentice") and state.flags.get("tally_carried", false)):
		parent.add_child(_make_label(str(line.get("speaker_name", "药铺")), 17, TEAL, false))
	super._build_event_content(parent, state)
	if line.get("type", "") != "choice":
		return
	var choices := parent.get_child(parent.get_child_count() - 1)
	var daily := str(line.get("event_id", "")).begins_with("district_life_")
	var flow := HFlowContainer.new()
	flow.name = "CityChoices"
	flow.add_theme_constant_override("h_separation", 8)
	flow.add_theme_constant_override("v_separation", 5)
	parent.add_child(flow)
	for button: Button in choices.get_children():
		if daily and button.name == "DialogCancelButton":
			continue
		button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		button.reparent(flow)
	parent.remove_child(choices)
	choices.queue_free()
	flow.minimum_size_changed.connect(_layout_portrait)

func _sync_sound_state() -> void:
	chapter_view._chengdu_sound.sync_state(_snapshot(), not _sheet.is_empty() or not _confirmation.is_empty(),
		is_instance_valid(_luo_dialogue))


func _open_luo_talk() -> void:
	super._open_luo_talk()
	_sync_sound_state()


func _close_luo_talk() -> void:
	super._close_luo_talk()
	_sync_sound_state()
