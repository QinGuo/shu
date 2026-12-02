extends "res://addons/cultivation_mode/evening_tray_mode_view.gd"

const Examples := preload("res://addons/cultivation_mode/sword_manual_examples.gd")
const PAINTING := preload("res://assets/art/back_mountain_training/far.png")
const PRACTICES := ["pine_wind", "listening_rain", "returning_tide", "rising_peak", "swift_swallow"]

var _examples := Examples.new()
var _manual: ColorRect
var _manual_center: CenterContainer
var _sheet: PanelContainer
var _techniques: Dictionary = {}
var _practice_id := ""
var _stone := false


func _build_header() -> PanelContainer:
	var header := super._build_header()
	if _view_mode != "game" or not _session is SparringSession or _town_scene() or not _current_pack().has("evening_tray"):
		return header
	var locked: bool = _snapshot().phase != "ready" or not _confirmation.is_empty() or _input_busy
	var button := _make_button("剑谱", "SwordManualButton", _open_manual, locked)
	button.custom_minimum_size.x = 68
	button.focus_mode = Control.FOCUS_ALL
	var row := _panel_body(header).get_node("HeaderTopRow")
	row.add_child(button)
	row.move_child(button, row.get_node("SwitchPackButton").get_index())
	return header


func _input(event: InputEvent) -> void:
	if not is_instance_valid(_manual):
		super._input(event)
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		_close_manual()
		get_viewport().set_input_as_handled()


func _render() -> void:
	_close_manual(false)
	super._render()


func _open_manual() -> void:
	if is_instance_valid(_manual) or _snapshot().phase != "ready" or not _confirmation.is_empty() or _input_busy:
		return
	_open_manual_page(PRACTICES[0])


func _open_manual_page(practice: String) -> void:
	_techniques = (_session as SparringSession).sword_techniques()
	if PRACTICES.any(func(id: String) -> bool: return not _techniques.has(id)):
		return
	_body_margin.hide()
	_manual = ColorRect.new()
	_manual.color = Color("#263c34cd")
	_manual.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_manual.mouse_filter = Control.MOUSE_FILTER_STOP
	_screen.add_child(_manual)
	_manual_center = CenterContainer.new()
	_manual_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_manual.add_child(_manual_center)
	_select_practice(practice)


func _close_manual(restore_focus: bool = true) -> void:
	if not is_instance_valid(_manual):
		return
	_manual.hide()
	_manual.queue_free()
	_manual = null
	_manual_center = null
	_sheet = null
	_body_margin.show()
	if restore_focus:
		var button := super.ui_control("SwordManualButton")
		if button != null:
			button.grab_focus()


func _select_practice(practice_id: String) -> void:
	_practice_id = practice_id
	_stone = false
	_draw_manual("SwordManual_" + practice_id)


func _toggle_stone() -> void:
	_stone = not _stone
	_draw_manual("SwordManualStone")


func _draw_manual(focus: String) -> void:
	if is_instance_valid(_sheet):
		_manual_center.remove_child(_sheet)
		_sheet.queue_free()
	_sheet = PanelContainer.new()
	_sheet.name = "SwordManualPanel"
	_sheet.custom_minimum_size = Vector2(1090, 600)
	_sheet.add_theme_stylebox_override("panel", _panel_style(PAPER_LIGHT, TEAL, 9, 2, 22))
	_manual_center.add_child(_sheet)
	_register_control(_sheet)
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 16)
	_sheet.add_child(page)
	var heading := HBoxContainer.new()
	page.add_child(heading)
	var title := _make_label(_manual_title(), 30, INK, false)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(title)
	_add_manual_page_links(heading)
	var close := _make_button("合上剑谱", "SwordManualClose", _close_manual)
	close.custom_minimum_size = Vector2(145, 48)
	close.focus_mode = Control.FOCUS_ALL
	heading.add_child(close)
	_build_manual_body(page)
	var focused := super.ui_control(focus)
	if focused != null and focused.focus_mode != Control.FOCUS_NONE:
		focused.grab_focus()


func _manual_title() -> String:
	return "剑谱"


func _add_manual_page_links(_heading: HBoxContainer) -> void:
	pass


func _build_manual_body(page: VBoxContainer) -> void:
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 18)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(body)
	var list := VBoxContainer.new()
	list.custom_minimum_size.x = 230
	list.add_theme_constant_override("separation", 10)
	body.add_child(list)
	var state := _snapshot()
	var active: Dictionary = _techniques[_practice_id]
	for id: String in PRACTICES:
		var skill: Dictionary = _techniques[id]
		var status := _practice_status(int(state.counts.get(id, 0)))
		var button := _make_button("%s\n%s" % [skill.label, status], "SwordManual_" + id, _select_practice.bind(id))
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size.y = 70
		button.focus_mode = Control.FOCUS_ALL
		if id == _practice_id:
			button.add_theme_stylebox_override("normal", _panel_style(Color("#dfe8dc"), TEAL, 6, 2))
		list.add_child(button)
	var example := _manual_example(active)
	body.add_child(_diagram(example))
	body.add_child(_manual_detail(active, example, state))


func _manual_example(skill: Dictionary) -> Dictionary:
	return _examples.show_example(_practice_id, skill, _stone)


func _diagram(example: Dictionary) -> Control:
	var section := VBoxContainer.new()
	section.add_theme_constant_override("separation", 10)
	section.custom_minimum_size.x = 375
	section.add_child(_make_label("招式推演", 18, TEAL, false))
	if example.is_empty():
		section.add_child(_make_label("此式的推演暂时无法打开。", 16, CINNABAR))
		return section
	section.add_child(_board_grid(example))
	section.add_child(_make_label("金框为命中范围，青格是江砚秋。", 14, MUTED_INK, true))
	if example.has_stone:
		var stone := _make_button("移开山石" if _stone else "放置山石", "SwordManualStone", _toggle_stone)
		stone.custom_minimum_size.y = 48
		stone.focus_mode = Control.FOCUS_ALL
		section.add_child(stone)
	return section


func _board_grid(example: Dictionary) -> PanelContainer:
	var field := PanelContainer.new()
	field.add_theme_stylebox_override("panel", _panel_style(Color("#d9e0d0"), BORDER, 6, 1, 8))
	var backdrop := TextureRect.new()
	backdrop.texture = PAINTING
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	backdrop.modulate.a = 0.38
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	field.add_child(backdrop)
	var grid := GridContainer.new()
	grid.name = "SwordManualGrid"
	grid.columns = example.size.x
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	field.add_child(grid)
	_register_control(grid)
	for y in example.size.y:
		for x in example.size.x:
			grid.add_child(_diagram_tile(example, [x, y]))
	return field


func _diagram_tile(example: Dictionary, cell: Array) -> Control:
	var tile := PanelContainer.new()
	var id := "SwordManualCell_%d_%d" % cell
	tile.name = id
	tile.custom_minimum_size = Vector2(62, 54)
	tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var fill := Color("#ebe8d9d9")
	var text := ""
	if cell == example.stone:
		fill = Color("#aeb5a7")
		text = "山石"
	for unit: Dictionary in example.board.units:
		if unit.pos == cell:
			fill = Color("#bad0bc") if unit.team == "player" else Color("#dcc0a9")
			text = "砚秋" if unit.team == "player" else "木人"
			var damage := int(example.damage_by_target.get(unit.id, 0))
			if damage > 0:
				text += "\n−%d" % damage
			break
	for event: Dictionary in example.events:
		if event.type == "push" and event.amount > 0 and event.to == cell:
			fill = Color("#e5c88d")
			text = "落点"
			break
	var hit: bool = cell in example.cells
	var border := Color("#b0863f") if hit else Color("#aba690")
	tile.add_theme_stylebox_override("panel", _panel_style(fill, border, 4, 3 if hit else 1, 0))
	var label := _make_label(text, 16, INK, false, id + "_label")
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tile.add_child(label)
	_register_control(tile)
	return tile


func _manual_detail(skill: Dictionary, example: Dictionary, state: Dictionary) -> Control:
	var detail := VBoxContainer.new()
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail.add_theme_constant_override("separation", 12)
	detail.add_child(_make_label(skill.label, 26, INK, false))
	detail.add_child(_make_label(skill.description, 18, INK, true))
	if not example.is_empty():
		detail.add_child(_make_label(_example_effect(example), 17, TEAL, true, "SwordManualEffect"))
	var gap := Control.new()
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail.add_child(gap)
	var count := int(state.counts.get(_practice_id, 0))
	var status := _practice_status(count) if count > 0 else "未习 · 练一次即可上场"
	detail.add_child(_make_label(status, 17, TEAL, false, "SwordManualStatus"))
	var available := _practice_action()
	var costs: Dictionary = _current_pack().actions[_practice_id].costs
	var text := "%s · %d%s" % [_stat_changes_text(costs, false), _current_pack().actions[_practice_id].duration, _clock_unit()]
	if available.has("forecast"):
		var forecast: Dictionary = available.forecast
		text = _stat_changes_text(forecast.stats, true) + "\n%d%s · 至%s" % [
			available.duration, _clock_unit(), _clock_position_text(forecast.time, int(forecast.time.day) != int(state.day))]
	detail.add_child(_make_label(text, 17, INK, true, "SwordManualPracticeForecast"))
	if state.scene == "back_mountain":
		var button := _make_button("练习此式", "SwordManualPractice",
			_practice_from_manual.bind(_practice_id, str(state.run_id), int(state.revision)), not available.get("enabled", false))
		button.custom_minimum_size.y = 58
		button.focus_mode = Control.FOCUS_ALL
		detail.add_child(button)
		if button.disabled:
			detail.add_child(_make_label(str(available.get("reason", "当前不能练习。")), 15, CINNABAR, true, "SwordManualPracticeReason"))
	else:
		detail.add_child(_make_label("到后山即可练习。", 15, MUTED_INK))
	return detail


func _example_effect(example: Dictionary, forecast: bool = true) -> String:
	var hit_count := 0
	var damage := 0
	var extras := PackedStringArray()
	for event: Dictionary in example.events:
		match event.type:
			"damage":
				hit_count += 1
				damage += int(event.amount)
			"push":
				extras.append("击退 %d 格" % event.amount if event.amount > 0 else "退路被山石挡住")
			"guard":
				extras.append("收剑守势")
			"interrupt":
				extras.append("截住来势")
	var result := "命中 %d 具木人 · 共 %d 点伤害" % [hit_count, damage]
	if not forecast:
		extras.append("本轮受伤 %d" % example.after)
	elif example.incoming != example.after:
		extras.append("预计受伤 %d → %d" % [example.incoming, example.after])
	return result if extras.is_empty() else result + "\n" + " · ".join(extras)


func _practice_status(count: int) -> String:
	return "已习 · %d 次" % count if count > 0 else "未习"


func _practice_action() -> Dictionary:
	for action: Dictionary in _session.available_actions(true):
		if action.id == _practice_id:
			return action
	return {}


func _practice_from_manual(id: String, run_id: String, revision: int) -> void:
	var state := _snapshot()
	if not is_instance_valid(_manual) or state.run_id != run_id or int(state.revision) != revision or id != _practice_id:
		return
	if _practice_action().get("enabled", false):
		_run_action(id)
