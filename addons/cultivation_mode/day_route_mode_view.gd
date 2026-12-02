extends "res://addons/cultivation_mode/day_plan_mode_view.gd"

const DayRoute := preload("res://addons/cultivation_mode/day_route.gd")

var _route := DayRoute.new()


func _render() -> void:
	_route.reconcile(_session)
	super._render()


func _initial_day_plan_steps() -> Array[String]:
	var valid: Array[String] = []
	if _route.remaining.is_empty():
		return valid
	var preview := _planner.forecast(_session as ReflectionSession, _route.remaining, true)
	for row: Dictionary in preview.get("rows", []):
		valid.append(row.id)
	return valid


func _start_planned_step(first: Dictionary) -> void:
	if not first.is_empty() and is_instance_valid(_plan_overlay):
		_route.begin(_session, _plan_steps)
	super._start_planned_step(first)


func _build_phase_panel() -> PanelContainer:
	var panel := super._build_phase_panel()
	var state := _snapshot()
	if _route.total == 0 or state.phase not in ["ready", "result"]:
		return panel
	var content := panel.get_node("PhaseContent") as VBoxContainer
	var done := _route.total - _route.remaining.size()
	var progress := "行程走完" if done == _route.total else "随行 %d / %d" % [done, _route.total]
	content.add_child(_make_label(progress, 16, TEAL, false, "DayRouteProgress"))
	if state.phase == "result":
		var summary := content.get_node("DayRouteProgress")
		content.move_child(summary, maxi(0, summary.get_index() - 1))
		if done == _route.total and state.scene == "shanxia_town":
			var arrival := _route_arrival(content, state, state, "实际到镇")
			if arrival != null:
				content.move_child(arrival, summary.get_index() + 1)
		return panel
	_build_route_next(content, state)
	return panel


func _build_route_next(content: VBoxContainer, state: Dictionary) -> void:
	var preview := _planner.forecast(_session as ReflectionSession, _route.remaining, true)
	var rows: Array = preview.get("rows", [])
	var first: Dictionary = rows.front() if not rows.is_empty() else {}
	if not first.is_empty():
		var time := _clock_position_text(first.receipt.after, true)
		var next_summary := "%s · %s · 精力 %d" % [first.label, time, first.energy]
		content.add_child(_make_label(next_summary, 15, INK, true, "DayRouteNext"))
	var blocked: String = preview.get("blocked", _route.remaining.front())
	if not blocked.is_empty():
		var action: Dictionary = _current_pack().actions[blocked]
		var hint := "返山后可重排。" if _town_scene() else "打开行程可重排。"
		content.add_child(_make_label("%s暂不可做，%s" % [action.label, hint],
			14, CINNABAR, true, "DayRouteBlocked"))
	elif preview.get("position", {}).get("scene") == "shanxia_town":
		_route_arrival(content, state, preview.position, "按余下行程")
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 8)
	content.add_child(buttons)
	var locked: bool = not _confirmation.is_empty() or _input_busy
	if not first.is_empty():
		var go := _make_button("做下一步", "DayRouteNextButton",
			_continue_day_route.bind(first, int(state.revision)), locked)
		go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		go.focus_mode = Control.FOCUS_ALL
		buttons.add_child(go)
	if not _town_scene():
		var edit := _make_button("调整行程", "DayRouteEdit", _open_day_plan, locked)
		edit.focus_mode = Control.FOCUS_ALL
		buttons.add_child(edit)
	var close := _make_button("收起路线", "DayRouteClear", _clear_day_route, locked)
	close.focus_mode = Control.FOCUS_ALL
	buttons.add_child(close)


func _route_arrival(content: VBoxContainer, state: Dictionary, at: Dictionary, label: String) -> Label:
	if not _has_case():
		return null
	var window: Dictionary = _encounter().event_window
	if state.flags.get(window.resolved_flag, false):
		return null
	var arrival := _make_label("", 14, TEAL, true, "DayRouteArrival")
	_show_arrival(arrival, label, at, window, int(state.day))
	content.add_child(arrival)
	return arrival


func _continue_day_route(first: Dictionary, revision: int) -> void:
	var state := _snapshot()
	if int(state.revision) != revision or state.phase != "ready" or _route.remaining.is_empty():
		return
	if _route.remaining.front() == first.id and _confirmation.is_empty():
		_run_planned_step(first)


func _clear_day_route() -> void:
	_route.clear()
	_render()
