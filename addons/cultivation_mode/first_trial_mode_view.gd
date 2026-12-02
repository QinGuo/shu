extends "res://addons/cultivation_mode/skill_roster_mode_view.gd"

const FirstTrialSession := preload("res://addons/cultivation_mode/first_trial_session.gd")
const FIRST_DEPARTURE_STEPS: Array[String] = ["return_to_corridor", "go_to_town"]

@export var first_departure_shortcut := false
@export var first_trial_preparation := false


func _create_session(pack: Dictionary) -> RefCounted:
	if not pack.has("bridge_reflection"):
		return super._create_session(pack)
	var session := FirstTrialSession.new()
	session.swordbook_training = _swordbook
	return session


func _build_goals_panel() -> PanelContainer:
	if not _session is FirstTrialSession or _town_scene():
		return super._build_goals_panel()
	var flags: Dictionary = _snapshot().flags
	var panel := _titled_panel("师门功课", "GoalsPanel")
	var column := _panel_body(panel)
	column.add_theme_constant_override("separation", 3)
	var flags_and_labels := [
		["mentor_lesson_heard", "听叶知闲指点"],
		["mentor_practice_finished", "到后山练一式"],
		["mentor_reported", "回听雨廊复命"],
	]
	for step: Array in flags_and_labels:
		var done := bool(flags.get(step[0], false))
		var row := HBoxContainer.new()
		column.add_child(row)
		var title := _make_label(step[1], 15, INK, true)
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(title)
		row.add_child(_make_label("已成" if done else "待做", 14, TEAL if done else MUTED_INK, false, "OpeningGoal_" + step[0]))
	return panel


func _build_action_column() -> Control:
	var column := super._build_action_column()
	var state := _snapshot()
	if not _session is FirstTrialSession or state.scene != "back_mountain" or state.phase != "ready" or state.flags.mentor_practice_finished:
		return column
	var list := column.find_child("ActionList", true, false)
	for index in PRACTICES.size():
		var button := list.get_node("ActionButton_" + PRACTICES[index])
		list.move_child(button, index)
	return column


func _build_result_content(parent: VBoxContainer, state: Dictionary) -> void:
	super._build_result_content(parent, state)
	var session := _session as FirstTrialSession
	if session == null:
		return
	var move := session.first_practice()
	if move.is_empty():
		if first_departure_shortcut and _continues_first_departure(state):
			_add_town_departure(parent, state)
		return
	var trial: Dictionary = _current_pack().actions[SparringSession.START]
	var finish := parent.get_node("ResultContinueButton") as Button
	var sample := parent.get_node(TRIAL_BUTTON) as Button
	sample.text = "木人坪试招 · 免费"
	var preview := _first_trial_travel(state, int(trial.duration))
	if preview != null:
		parent.add_child(preview)
		parent.move_child(preview, finish.get_index())
	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation", 8)
	parent.add_child(controls)
	var start_copy := "先看竹径布阵 · 免费" if first_trial_preparation else (
		"带「%s」守药篓 · %d%s" % [move.label, int(trial.duration), _clock_unit()])
	var start := _make_button(start_copy, "FirstPracticeTrial",
		_start_first_trial.bind(str(state.run_id), int(state.revision)), not _confirmation.is_empty())
	start.focus_mode = Control.FOCUS_ALL
	controls.add_child(start)
	if first_departure_shortcut and _route.total == 0 and _has_case() and not state.flags.town_visited:
		var journey := _planner.forecast_after_result(session, FIRST_DEPARTURE_STEPS)
		if not journey.is_empty():
			var depart := _first_departure_button("回廊准备下山", "FirstDepartureReturn", FIRST_DEPARTURE_STEPS, state)
			controls.add_child(depart)
	finish.reparent(controls, false)


func _continues_first_departure(state: Dictionary) -> bool:
	if not _has_case() or state.scene != "tingyu_corridor" or state.flags.town_visited \
			or state.last_result.get("action_id") != FIRST_DEPARTURE_STEPS[0]:
		return false
	if _route.total != 0:
		return _route.remaining == [FIRST_DEPARTURE_STEPS[1]]
	var journal: Array = state.journal
	return journal.size() >= 2 and journal[-2].action_id in PRACTICES


func _add_town_departure(parent: VBoxContainer, state: Dictionary) -> void:
	var steps: Array[String] = [FIRST_DEPARTURE_STEPS[1]]
	var forecast := _planner.forecast_after_result(_session as FirstTrialSession, steps)
	if forecast.is_empty():
		return
	var finish := parent.get_node("ResultContinueButton") as Button
	var travel := int(forecast.rows[0].receipt.delta.slots)
	var arrival := _make_label("", 15, TEAL, true, "FirstDepartureArrival")
	_show_arrival(arrival, "从听雨廊出发", forecast.position, _encounter().event_window, int(state.day))
	parent.add_child(arrival)
	parent.move_child(arrival, finish.get_index())
	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation", 8)
	parent.add_child(controls)
	controls.add_child(_first_departure_button("下山去集镇 · %d%s" % [travel, _clock_unit()], "FirstDepartureTown", steps, state))
	finish.reparent(controls, false)


func _first_departure_button(copy: String, id: String, steps: Array[String], state: Dictionary) -> Button:
	var button := _make_button(copy, id, _run_first_departure_step.bind(steps, str(state.run_id), int(state.revision)),
		not _confirmation.is_empty())
	button.focus_mode = Control.FOCUS_ALL
	return button


func _run_first_departure_step(steps: Array[String], run_id: String, revision: int) -> void:
	var session := _session as FirstTrialSession
	var state := _snapshot()
	if session == null or _input_busy or _is_performing() or is_instance_valid(_manual) or not _confirmation.is_empty() \
			or state.run_id != run_id or int(state.revision) != revision:
		return
	var preparing := steps.size() == FIRST_DEPARTURE_STEPS.size()
	if preparing:
		if not _has_case() or state.flags.town_visited or _route.total != 0 or session.first_practice().is_empty():
			return
	elif not _continues_first_departure(state):
		return
	var forecast := _planner.forecast_after_result(session, steps)
	if forecast.is_empty() or not session.acknowledge_result().ok:
		return
	if preparing or _route.total == 0:
		_route.begin(session, steps)
	_run_planned_step(forecast.rows[0])


func _first_trial_travel(state: Dictionary, trial_slots: int) -> Label:
	var timing := _first_trial_arrivals(state, trial_slots)
	if timing.is_empty():
		return null
	var text := "现在下山 %s\n先试剑再下山 %s" % [timing.now, timing.after]
	return _make_label(text, 15, CINNABAR if timing.late else TEAL, true, "FirstTrialTravel")


func _first_trial_arrivals(state: Dictionary, trial_slots: int) -> Dictionary:
	if not _has_case():
		return {}
	var window: Dictionary = _encounter().event_window
	if int(state.day) > int(window.day) or state.flags.get(window.resolved_flag, false):
		return {}
	var actions: Dictionary = _current_pack().actions
	var travel := int(actions.return_to_corridor.duration) + int(actions[_journal_content.travel_action].duration)
	var now: Dictionary = _session.forecast_time(int(state.day), int(state.slot), travel)
	var now_position := _route_walks.window_position(now, window)
	if now_position == WalksContract.WindowPosition.AFTER:
		return {}
	var after: Dictionary = _session.forecast_time(int(state.day), int(state.slot), travel + trial_slots)
	var after_position := _route_walks.window_position(after, window)
	var labels := ["尚未开簿", "仍可验货", "已经收簿"]
	return {
		"now": "%s · %s" % [_clock_position_text(now, int(now.day) != int(state.day)), labels[now_position]],
		"after": "%s · %s" % [_clock_position_text(after, int(after.day) != int(state.day)), labels[after_position]],
		"late": after_position == WalksContract.WindowPosition.AFTER,
	}


func _start_first_trial(run_id: String, revision: int) -> void:
	var session := _session as FirstTrialSession
	if session == null or _input_busy or not _confirmation.is_empty() or is_instance_valid(_manual):
		return
	var result := session.trial_from_practice(run_id, revision)
	_set_status(("" if first_trial_preparation else "已登上剑坪。") if result.ok else str(result.reason), not result.ok)
	_render()
