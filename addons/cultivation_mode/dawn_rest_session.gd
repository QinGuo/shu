extends "res://addons/cultivation_mode/morning_lesson_session.gd"

const REST := "rest_practice"
const DAWN_PREFIX := "rest-to-dawn:"


func dawn_rest_preview(from_journey := false) -> Dictionary:
	var action := _dawn_action(from_journey)
	if action.is_empty():
		return {}
	var effects := _project_action_effects(action)
	return {"duration": action.duration, "after": effects.time,
		"energy_before": int(state.stats.energy), "energy_after": int(effects.stats.energy)}


func rest_to_dawn(run_id: String, revision: int, from_journey := false) -> Dictionary:
	if state.run_id != run_id or int(state.revision) != revision:
		return _failure("时辰已变，请重新看过再歇息。", "stale_operation")
	var action := _dawn_action(from_journey)
	if action.is_empty():
		return _failure("此时无法歇至明早。", "not_available")
	var before := state
	if from_journey:
		var acknowledged := acknowledge_result()
		if not acknowledged.ok:
			return acknowledged
	var prepared := _prepare_action(REST, action, DAWN_PREFIX + _next_operation_id(), "action", {})
	if not prepared.ok:
		state = before
		return _failure(prepared.reason, prepared.code)
	state = prepared.state
	last_error = ""
	return prepared.result.duplicate(true)


func _dawn_action(from_journey: bool) -> Dictionary:
	var phase := PHASE_RESULT if from_journey else PHASE_READY
	if state.get("phase") != phase or state.get("scene") not in ["tingyu_corridor", "back_mountain"]:
		return {}
	if from_journey and (state.scene != "tingyu_corridor" or state.last_result.get("action_id") != INSCRIBE \
			or state.flags.morning_lesson_done or lesson_day() <= int(state.day)):
		return {}
	var rest: Dictionary = pack.actions[REST]
	# Only the ordinary one-slot recovery rule can be extended to the whole evening.
	if int(rest.duration) != 1 or not rest.costs.is_empty() or rest.gains.keys() != ["energy"] \
			or not rest.bonuses.is_empty() or not rest.set_flags.is_empty() or not str(rest.once_key).is_empty() \
			or not str(rest.event).is_empty() or not str(rest.target_scene).is_empty() or rest.has("presentation"):
		return {}
	var offered := rest.merged({"menu": false}, true) if from_journey else rest
	if not _check_action(REST, offered, not from_journey, phase).ok:
		return {}
	var action := rest.duplicate(true)
	action.duration = pack.rules.clock.slots.size() - int(state.slot)
	action.gains.energy = int(rest.gains.energy) * int(action.duration)
	action.label = "歇至明早"
	action.result = "余下时辰用来歇息。晨光到了，照常安排今日功课。"
	return action


func last_dawn_receipt() -> Dictionary:
	var receipt: Dictionary = state.get("last_result", {})
	return receipt if receipt.get("action_id") == REST and str(receipt.get("operation_id", "")).begins_with(DAWN_PREFIX) else {}


func corridor_action_after_receipt() -> String:
	if state.get("phase") != PHASE_RESULT or state.get("scene") != "tingyu_corridor":
		return ""
	match str(state.last_result.get("action_id", "")):
		"return_from_town":
			return "open_journey_home_tray" if journey_home_opening() == "open_journey_home_tray" else ""
		REPORT_PASS, RELAY_REPORT_PASS, RELAY_REPORT_CLOSE:
			return journey_home_opening()
		INSCRIBE, REST:
			if (state.last_result.action_id == INSCRIBE or not last_dawn_receipt().is_empty()) \
					and lesson_day() > 0 and int(state.day) >= lesson_day() and not state.flags.morning_lesson_done:
				return OPEN_LESSON
	return ""


func open_corridor_followup(action: String, run_id: String, revision: int) -> Dictionary:
	if state.run_id != run_id or int(state.revision) != revision or action.is_empty() \
			or action != corridor_action_after_receipt():
		return _failure("行程已变，请重新查看回报。", "stale_operation")
	var before := state
	var acknowledged := acknowledge_result()
	if not acknowledged.ok:
		return acknowledged
	var result := select_action(action)
	if not result.ok:
		state = before
	return result


func day_recap(day: int) -> Dictionary:
	var growth := {}
	var highlights := PackedStringArray()
	for item: Dictionary in state.journal:
		if int(item.before.day) != day or item.action_id == REST:
			continue
		for stat: String in item.delta.stats:
			if stat != "energy":
				growth[stat] = int(growth.get(stat, 0)) + int(item.delta.stats[stat])
		if int(item.delta.slots) > 0 or item.action_id in [INSCRIBE, REPORT_PASS, REPORT_CLOSE, RELAY_REPORT_PASS, RELAY_REPORT_CLOSE]:
			if item.action_label not in highlights:
				highlights.append(item.action_label)
	return {"growth": growth, "highlights": highlights}
