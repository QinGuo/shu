extends "res://addons/cultivation_mode/town_route_mode_view.gd"


func _action_forecast_text(action: Dictionary, current_day: int) -> String:
	var preview := super._action_forecast_text(action, current_day)
	if action.id == SparringSession.DUEL_START and not _snapshot().flags.get("mountain_duel_won", false):
		var victory: Dictionary = _current_pack().actions[SparringSession.DUEL_PASS]
		return preview + "\n初胜 · 剑术+%d" % int(victory.gains.sword)
	return preview


func _build_information_column() -> Control:
	var column := super._build_information_column()
	var state := _snapshot()
	if not _has_case() or state.phase != "ready" or not _confirmation.is_empty():
		return column
	var window: Dictionary = _encounter().event_window
	if state.flags.get(window.resolved_flag, false) or int(state.day) > int(window.day):
		return column
	var travel_id: String = _journal_content.travel_action
	var via_corridor := str(state.scene) == "back_mountain"
	var first_leg_id := "return_to_corridor" if via_corridor else travel_id
	var available: Array = _session.call("available_actions", true)
	var first_legs := available.filter(func(action: Dictionary) -> bool:
		return action.id == first_leg_id and action.has("forecast")
	)
	if first_legs.is_empty():
		return column
	var first_leg: Dictionary = first_legs.front()
	var travel_slots := int(_current_pack().actions[travel_id].duration)
	if via_corridor:
		travel_slots += int(first_leg.duration)
	var now: Dictionary = _session.call("forecast_time", int(state.day), int(state.slot), travel_slots)
	var panel := _build_itinerary(state, window, available, now, travel_slots, via_corridor)
	column.add_child(panel)
	column.move_child(panel, 1)
	return column


func _build_itinerary(state: Dictionary, window: Dictionary, available: Array, now: Dictionary,
		travel_slots: int, via_corridor: bool) -> PanelContainer:
	var panel := _titled_panel("下山时辰", "MountainItinerary")
	var content := _panel_body(panel)
	content.add_theme_constant_override("separation", 6)
	var end := {"day": int(window.day), "slot": int(window.last_slot)}
	content.add_child(_make_label("药铺收货至%s" % _clock_position_text(end, true), 14, MUTED_INK))
	var initial := _make_label("", 15, TEAL, true, "ItineraryNow")
	content.add_child(initial)
	var departure := "经听雨廊下山" if via_corridor else "现在下山"
	var current_day := int(state.day)
	_show_arrival(initial, departure, now, window, current_day)
	if _route_walks.window_position(now, window) == WalksContract.WindowPosition.AFTER:
		return panel

	var picker := OptionButton.new()
	picker.name = "ItineraryAction"
	picker.custom_minimum_size.y = 36
	picker.add_theme_font_size_override("font_size", 15)
	picker.add_theme_color_override("font_color", INK)
	picker.add_theme_color_override("font_hover_color", INK)
	picker.add_theme_color_override("font_pressed_color", INK)
	picker.add_theme_color_override("font_focus_color", INK)
	picker.add_theme_stylebox_override("normal", _panel_style(PAPER_DEEP, BORDER, 5, 1, 7))
	picker.add_theme_stylebox_override("hover", _panel_style(PAPER_DEEP, TEAL, 5, 1, 7))
	picker.add_theme_stylebox_override("pressed", _panel_style(PAPER_DEEP, TEAL, 5, 1, 7))
	picker.fit_to_longest_item = false
	picker.add_item("先做一件事…")
	var arrivals: Array[Dictionary] = [{}]
	for action: Dictionary in available:
		var definition: Dictionary = _current_pack().actions[action.id]
		if not action.has("forecast") or int(action.duration) == 0:
			continue
		if not str(definition.target_scene).is_empty() or not str(definition.event).is_empty():
			continue
		var finished: Dictionary = action.forecast.time
		arrivals.append(_session.call("forecast_time", int(finished.day), int(finished.slot), travel_slots))
		picker.add_item(str(action.label))
	if arrivals.size() == 1:
		picker.free()
		return panel
	var options := picker.get_popup()
	options.add_theme_font_override("font", _theme_resource.default_font)
	options.add_theme_font_size_override("font_size", 15)
	options.add_theme_color_override("font_color", INK)
	options.add_theme_color_override("font_hover_color", INK)
	options.add_theme_stylebox_override("panel", _panel_style(PAPER_LIGHT, TEAL, 5, 1, 6))
	options.add_theme_stylebox_override("hover", _panel_style(PAPER_DEEP, BORDER, 5, 1, 4))
	picker.select(0)
	_register_control(picker)
	content.add_child(picker)
	var comparison := _make_label("选一项试算，右侧照常选行动。", 14, MUTED_INK, true, "ItineraryAfter")
	content.add_child(comparison)
	picker.item_selected.connect(func(index: int) -> void:
		if index == 0:
			comparison.text = "选一项试算，右侧照常选行动。"
			comparison.add_theme_color_override("font_color", MUTED_INK)
		else:
			_show_arrival(comparison, "做完再下山", arrivals[index], window, current_day)
	)
	return panel


func _show_arrival(label: Label, departure: String, at: Dictionary, window: Dictionary, current_day: int) -> void:
	var position := _route_walks.window_position(at, window)
	var hints := ["尚未开簿", "仍可验货", "已经收簿"]
	label.text = "%s\n%s到 · %s" % [departure, _clock_position_text(at, int(at.day) != current_day), hints[position]]
	label.add_theme_color_override("font_color", CINNABAR if position == WalksContract.WindowPosition.AFTER else TEAL)
