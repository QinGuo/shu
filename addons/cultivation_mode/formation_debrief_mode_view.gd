extends "res://addons/cultivation_mode/formation_trial_mode_view.gd"

const DebriefSession := preload("res://addons/cultivation_mode/formation_debrief_session.gd")


func _create_session(pack: Dictionary) -> RefCounted:
	if not pack.has(DebriefSession.DEBRIEF):
		return super._create_session(pack)
	var session := DebriefSession.new()
	session.swordbook_training = _swordbook
	return session


func _action_forecast_text(action: Dictionary, current_day: int) -> String:
	var text := super._action_forecast_text(action, current_day)
	var flags: Dictionary = _snapshot().flags
	if (action.id == "return_to_corridor" and flags.get("formation_cleared", false)
			and not flags.get("formation_debrief_done", true)):
		return text + "\n回廊可向师父复盘"
	return text


func _choice_option_label(option: Dictionary) -> String:
	var text := super._choice_option_label(option)
	if not option.has("forecast"):
		return text
	var forecast: Dictionary = option.forecast
	var growth := _stat_changes_text(forecast.stats, true)
	if forecast.duration == 0 and growth == "无":
		return text
	var time := _clock_position_text(forecast.time, int(forecast.time.day) != int(_snapshot().day))
	var cost := "%d%s · 至%s" % [forecast.duration, _clock_unit(), time]
	if growth != "无":
		text += " · " + growth
	return text + "\n" + cost


func _show_choice_cancel(event_view: Dictionary) -> bool:
	return event_view.get("event_id") != DebriefSession.DEBRIEF and super._show_choice_cancel(event_view)


func _build_choice_prompt(parent: VBoxContainer, event_view: Dictionary) -> void:
	super._build_choice_prompt(parent, event_view)
	if event_view.get("event_id") == DebriefSession.DEBRIEF:
		_build_training_arrival_warning(parent, event_view, "复盘后下山", "DebriefTravelForecast")


func _build_training_arrival_warning(parent: VBoxContainer, event_view: Dictionary, label: String, node_id: String) -> void:
	if not _has_case():
		return
	var state := _snapshot()
	var window: Dictionary = _encounter().event_window
	if state.flags.get(window.resolved_flag, false):
		return
	var travel := int(_current_pack().actions[_journal_content.travel_action].duration)
	var now: Dictionary = _session.call("forecast_time", int(state.day), int(state.slot), travel)
	if _route_walks.window_position(now, window) == WalksContract.WindowPosition.AFTER:
		return
	for option: Dictionary in event_view.options:
		if not option.has("forecast"):
			continue
		var end: Dictionary = option.forecast.time
		var after: Dictionary = _session.call("forecast_time", int(end.day), int(end.slot), travel)
		if _route_walks.window_position(after, window) == WalksContract.WindowPosition.AFTER:
			var warning := _make_label("", 14, CINNABAR, true, node_id)
			_show_arrival(warning, label, after, window, int(state.day))
			parent.add_child(warning)
			break
