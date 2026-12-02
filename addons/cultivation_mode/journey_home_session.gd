extends "res://addons/cultivation_mode/evening_tray_session.gd"

const INSCRIBE := "inscribe_journey"
const OPENINGS := ["open_journey_home_bridge", "open_journey_home_relay", "open_journey_home_road", "open_journey_home_tray"]
const EVENTS := ["journey_home_bridge", "journey_home_relay", "journey_home_road", "journey_home_tray"]


func available_actions(include_forecast: bool = false) -> Array[Dictionary]:
	var offered := journey_home_opening()
	return super.available_actions(include_forecast).filter(func(action: Dictionary) -> bool:
		return action.id not in OPENINGS or action.id == offered
	)


func journey_home_opening() -> String:
	if state.flags.journey_home_recorded:
		return ""
	var outcome := _resolved_outcome(state.flags)
	var index := EVENTS.find(outcome)
	return OPENINGS[index] if index >= 0 else ""


func journey_record() -> Dictionary:
	if not state.flags.journey_home_recorded:
		return {}
	var techniques := sword_techniques()
	var learned := PackedStringArray()
	var handling := ""
	var brought_knot := false
	for entry: Dictionary in state.journal:
		var id: String = entry.action_id
		if techniques.has(id):
			var label: String = techniques[id].label
			if label not in learned:
				learned.append(label)
		match id:
			"herb_delivery_review", "herb_delivery_sort":
				handling = str(entry.action_label)
			STUDY_KNOT:
				brought_knot = true
			INSCRIBE:
				var event: Dictionary = pack.events[entry.event_id]
				return {
					"title": event.title, "summary": event.summary, "time": entry.before,
					"learned": learned, "handling": handling, "brought_knot": brought_knot,
				}
	return {}


func _snapshot_error(candidate: Dictionary) -> String:
	var reason := super._snapshot_error(candidate)
	if not reason.is_empty():
		return reason
	var count := int(candidate.counts.get(INSCRIBE, 0))
	if count > 1 or candidate.flags.journey_home_recorded != (count == 1):
		return "归廊记行进度与江湖志记录不一致。"
	if count == 1:
		var expected := _resolved_outcome(candidate.flags)
		for entry: Dictionary in candidate.journal:
			if entry.action_id == INSCRIBE and entry.event_id != expected:
				return "记行所写的来路与此行的实际结果不一致。"
	return ""


func _resolved_outcome(flags: Dictionary) -> String:
	for id: String in OPENINGS:
		var action: Dictionary = pack.actions[id]
		var conditions: Dictionary = action.conditions.flags
		if conditions.keys().all(func(flag: String) -> bool:
			return flag == "journey_home_recorded" or flags.get(flag) == conditions[flag]
		):
			return str(action.event)
	return ""
