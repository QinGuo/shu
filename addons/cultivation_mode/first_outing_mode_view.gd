extends "res://addons/cultivation_mode/sword_training_mode_view.gd"

const ROUTE_TO_TOWN := ["return_to_corridor", "go_to_town"]


func _init() -> void:
	_planner.offer_sparring = true


func _can_compare_first_outing(state: Dictionary) -> bool:
	return _session is TrainingSession and state.phase == "ready" and state.scene == "back_mountain" \
		and not state.flags.town_visited and _has_case() and int(state.day) == int(_encounter().event_window.day)


func _build_phase_panel() -> PanelContainer:
	var panel := super._build_phase_panel()
	var state := _snapshot()
	if not _can_compare_first_outing(state) or _route.total != 0 or not _confirmation.is_empty():
		return panel
	var content := panel.get_node("PhaseContent")
	var heading := content.get_child(0) as Label
	heading.text = "下山前"
	var hint := content.get_child(1) as Label
	hint.text = "先练剑、试剑，还是赶着去药铺？可以先看看各自什么时候到镇。"
	var open := _make_button("试排首日行程", "FirstOutingPlan", _open_day_plan, _input_busy)
	open.focus_mode = Control.FOCUS_ALL
	content.add_child(open)
	return panel


func _plan_timeline(forecast: Dictionary) -> Control:
	var column := super._plan_timeline(forecast)
	var state := _snapshot()
	if not _can_compare_first_outing(state):
		return column
	if _plan_steps.is_empty():
		var direct: Array[String] = []
		direct.assign(ROUTE_TO_TOWN)
		if _add_first_outing_option(column, "直接下山", "FirstOutingDirect", direct, state):
			_hide_arrival_label(column)
	elif _plan_steps.size() == 1 and _plan_steps.front() in PRACTICES:
		var after_practice := _plan_steps.duplicate()
		after_practice.append_array(ROUTE_TO_TOWN)
		var after_trial := after_practice.duplicate()
		after_trial.insert(1, SparringSession.START)
		if _add_first_outing_option(column, "练完下山", "FirstOutingAfterPractice", after_practice, state):
			_hide_arrival_label(column)
		_add_first_outing_option(column, "练完试剑再下山", "FirstOutingAfterTrial", after_trial, state)
	return column


func _hide_arrival_label(column: Control) -> void:
	var arrival := column.get_node_or_null("DayPlanArrival") as Label
	if arrival != null:
		arrival.hide()


func _add_first_outing_option(column: Control, title: String, id: String, steps: Array[String], state: Dictionary) -> bool:
	var route := _planner.forecast(_session, steps)
	if route.is_empty():
		return false
	var condition := _route_walks.window_position(route.position, _encounter().event_window)
	var text := _first_outing_option_text(title, route, state, condition)
	var button := _make_button(text, id, _choose_first_outing.bind(steps))
	button.focus_mode = Control.FOCUS_ALL
	button.custom_minimum_size.y = 56 if "\n" in text else 46
	if condition == WalksContract.WindowPosition.AFTER:
		button.add_theme_color_override("font_color", CINNABAR)
	column.add_child(button)
	column.move_child(button, column.get_child_count() - 2)
	return true


func _first_outing_option_text(title: String, route: Dictionary, state: Dictionary, condition: int) -> String:
	var labels := ["尚未开簿", "仍可验货", "已经收簿"]
	return "%s · %s到 · %s" % [title, _clock_position_text(route.position, route.position.day != state.day), labels[condition]]


func _choose_first_outing(steps: Array[String]) -> void:
	if not is_instance_valid(_plan_overlay):
		return
	var forecast := _planner.forecast(_session, steps)
	if not forecast.is_empty():
		_plan_steps.assign(steps)
		_draw_day_plan(forecast, "DayPlanStart")
