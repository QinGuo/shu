extends "res://addons/cultivation_mode/bridge_rehearsal_mode_view.gd"

const Planner := preload("res://addons/cultivation_mode/day_plan.gd")
const PLAN_BUTTON := "DayPlanOpen"

var _planner := Planner.new()
var _plan_overlay: ColorRect
var _plan_center: CenterContainer
var _plan_sheet: PanelContainer
var _plan_steps: Array[String] = []
var _prior_focus_behavior := Control.FOCUS_BEHAVIOR_INHERITED


func _build_header() -> PanelContainer:
	var header := super._build_header()
	if _view_mode != "game" or not _session is ReflectionSession or _town_scene():
		return header
	var locked: bool = _snapshot().phase != "ready" or not _confirmation.is_empty() or _input_busy
	var button := _make_button("今日行程", PLAN_BUTTON, _open_day_plan, locked)
	button.custom_minimum_size.x = 99
	button.focus_mode = Control.FOCUS_ALL
	var row := _panel_body(header).get_node("HeaderTopRow")
	row.add_child(button)
	row.move_child(button, row.get_node("SwordManualButton").get_index())
	return header


func _build_itinerary(state: Dictionary, window: Dictionary, _available: Array, now: Dictionary,
		_travel_slots: int, via_corridor: bool) -> PanelContainer:
	var panel := _titled_panel("下山时辰", "MountainItinerary")
	var content := _panel_body(panel)
	var end := {"day": int(window.day), "slot": int(window.last_slot)}
	content.add_child(_make_label("药铺收货至%s" % _clock_position_text(end, true), 14, MUTED_INK))
	var arrival := _make_label("", 15, TEAL, true, "ItineraryNow")
	_show_arrival(arrival, "经听雨廊下山" if via_corridor else "现在下山", now, window, int(state.day))
	content.add_child(arrival)
	return panel


func _open_day_plan() -> void:
	if is_instance_valid(_plan_overlay) or is_instance_valid(_manual) or _input_busy or not _confirmation.is_empty():
		return
	_plan_steps.assign(_initial_day_plan_steps())
	var forecast := _planner.forecast(_session as ReflectionSession, _plan_steps)
	if forecast.is_empty():
		return
	_plan_overlay = ColorRect.new()
	_plan_overlay.color = Color("#243930d8")
	_plan_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_plan_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_prior_focus_behavior = _screen.focus_behavior_recursive
	_screen.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
	_plan_overlay.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_ENABLED
	_screen.add_child(_plan_overlay)
	_plan_center = CenterContainer.new()
	_plan_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_plan_overlay.add_child(_plan_center)
	_draw_day_plan(forecast, "DayPlanClose")


func _initial_day_plan_steps() -> Array[String]:
	return []


func _draw_day_plan(forecast: Dictionary, focus: String) -> void:
	if is_instance_valid(_plan_sheet):
		_plan_center.remove_child(_plan_sheet)
		_plan_sheet.queue_free()
	_plan_sheet = PanelContainer.new()
	_plan_sheet.name = "DayPlanPanel"
	_plan_sheet.custom_minimum_size = Vector2(1100, 540)
	_plan_sheet.add_theme_stylebox_override("panel", _panel_style(PAPER_LIGHT, TEAL, 9, 2, 22))
	_plan_center.add_child(_plan_sheet)
	_register_control(_plan_sheet)
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 14)
	_plan_sheet.add_child(page)
	var heading := HBoxContainer.new()
	page.add_child(heading)
	var title := _make_label("今日行程", 28, INK, false)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(title)
	var close := _make_button("合上行程", "DayPlanClose", _close_day_plan)
	close.custom_minimum_size = Vector2(130, 46)
	close.focus_mode = Control.FOCUS_ALL
	heading.add_child(close)
	var origin := _snapshot()
	page.add_child(_make_label("%s · 精力 %d" % [
		_clock_position_text(origin, true), int(origin.stats.energy)], 17, TEAL))
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 24)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(body)
	body.add_child(_plan_actions(forecast))
	body.add_child(_plan_timeline(forecast))
	var focused := _plan_sheet.find_child(focus, true, false) as Control
	if focused == null or (focused is Button and focused.disabled):
		focused = close
	focused.grab_focus()


func _plan_actions(forecast: Dictionary) -> Control:
	var column := VBoxContainer.new()
	column.custom_minimum_size.x = 455
	column.add_theme_constant_override("separation", 8)
	if forecast.position.scene == "shanxia_town":
		column.add_child(_make_label("抵达集镇", 20, INK, false))
		_add_plan_arrival(column, forecast.position)
		column.add_child(_make_label("到镇后，沿街找人或查看物件。", 16, MUTED_INK))
		return column
	column.add_child(_make_label("可安排的行动", 20, INK, false))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	column.add_child(grid)
	for option: Dictionary in forecast.options.values():
		var text := str(option.label)
		var energy: int = int(option.forecast.stats.get("energy", 0))
		var details := "%d%s" % [int(option.duration), _clock_unit()]
		if energy != 0:
			details += " · 精力%s%d" % ["+" if energy > 0 else "−", absi(energy)]
		var button := _make_button(text + "\n" + details, "DayPlanAdd_" + str(option.id),
			_change_day_plan.bind(str(option.id)), _plan_steps.size() == Planner.LIMIT)
		button.tooltip_text = str(option.get("lesson_effect", ""))
		button.focus_mode = Control.FOCUS_ALL
		button.custom_minimum_size = Vector2(214, 54)
		grid.add_child(button)
	return column


func _plan_timeline(forecast: Dictionary) -> Control:
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 8)
	column.add_child(_make_label("试排 %d / %d 步" % [_plan_steps.size(), Planner.LIMIT], 20, INK, false))
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 8)
	rows.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(rows)
	for row: Dictionary in forecast.rows:
		var receipt: Dictionary = row.receipt
		var label := "%s · %s · 精力 %d" % [row.label, _clock_position_text(receipt.after, true), row.energy]
		var change := _stat_changes_text(receipt.delta.stats, true)
		var details := PackedStringArray()
		if change != "无":
			details.append(change)
		var lesson_effect: String = row.get("lesson_effect", "")
		if not lesson_effect.is_empty():
			details.append(lesson_effect)
		if not details.is_empty():
			label += "\n" + " · ".join(details)
		var slip := PanelContainer.new()
		slip.add_theme_stylebox_override("panel", _panel_style(Color("#f0e7d4"), BORDER, 5, 1, 7))
		rows.add_child(slip)
		slip.add_child(_make_label(label, 17, INK))
	if forecast.rows.is_empty():
		rows.add_child(_make_label("先选一件事，看看后面还来得及做什么。", 16, MUTED_INK))
	if forecast.position.scene != "shanxia_town":
		_add_plan_arrival(column, forecast.position)
	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation", 8)
	column.add_child(controls)
	var undo := _make_button("撤回末步", "DayPlanUndo", _change_day_plan.bind(""), _plan_steps.is_empty())
	var first: Dictionary = forecast.rows.front() if not forecast.rows.is_empty() else {}
	var start_text := "做第一步"
	if not first.is_empty():
		var referral: String = first.get("referral", "")
		var opening := "开始" if first.choice.is_empty() else "去找听岚"
		start_text = "%s · %s" % [opening if referral.is_empty() else referral, first.label]
	var start := _make_button(start_text, "DayPlanStart", _start_planned_step.bind(first), first.is_empty())
	for button: Button in [undo, start]:
		button.focus_mode = Control.FOCUS_ALL
		button.custom_minimum_size.y = 46
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		controls.add_child(button)
	return column


func _add_plan_arrival(column: VBoxContainer, position: Dictionary) -> void:
	if not _has_case():
		return
	var window: Dictionary = _encounter().event_window
	if _snapshot().flags.get(window.resolved_flag, false):
		return
	var at := position
	var label := "药铺验货"
	if position.scene != "shanxia_town":
		var actions: Dictionary = _current_pack().actions
		var travel := int(actions[_journal_content.travel_action].duration)
		if position.scene == "back_mountain":
			travel += int(actions.return_to_corridor.duration)
		at = _session.call("forecast_time", int(position.day), int(position.slot), travel)
		label = "做完再下山" if not _plan_steps.is_empty() else "现在下山"
	var arrival := _make_label("", 17, TEAL, true, "DayPlanArrival")
	_show_arrival(arrival, label, at, window, int(_snapshot().day))
	column.add_child(arrival)


func _change_day_plan(id: String) -> void:
	var proposed := _plan_steps.duplicate()
	if id.is_empty():
		proposed.pop_back()
	else:
		proposed.append(id)
	var forecast := _planner.forecast(_session as ReflectionSession, proposed)
	if forecast.is_empty():
		return
	_plan_steps.assign(proposed)
	_draw_day_plan(forecast, "DayPlanUndo" if id.is_empty() else "DayPlanStart")


func _start_planned_step(first: Dictionary) -> void:
	if first.is_empty() or not is_instance_valid(_plan_overlay):
		return
	_close_day_plan(false)
	_run_planned_step(first)


func _run_planned_step(first: Dictionary) -> void:
	_run_action(str(first.menu))
	if not str(first.choice).is_empty():
		var choice := ui_control("ChoiceButton_" + str(first.choice)) as Button
		if choice == null or choice.disabled:
			return
		for alternative: Node in choice.get_parent().get_children():
			if alternative is Button and not alternative.disabled:
				alternative.focus_mode = Control.FOCUS_ALL
		choice.call_deferred("grab_focus")


func _close_day_plan(restore_focus: bool = true) -> void:
	if not is_instance_valid(_plan_overlay):
		return
	_plan_overlay.hide()
	_plan_overlay.queue_free()
	_plan_overlay = null
	_plan_center = null
	_plan_sheet = null
	_plan_steps.clear()
	_screen.focus_behavior_recursive = _prior_focus_behavior
	if restore_focus:
		var launcher := ui_control(PLAN_BUTTON)
		if launcher != null:
			launcher.grab_focus()


func _render() -> void:
	_close_day_plan(false)
	super._render()


func _input(event: InputEvent) -> void:
	if not is_instance_valid(_plan_overlay):
		super._input(event)
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		_close_day_plan()
		get_viewport().set_input_as_handled()
