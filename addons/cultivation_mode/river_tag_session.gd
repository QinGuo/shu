extends "res://addons/cultivation_mode/dawn_rest_session.gd"

const TAG_EVENTS := ["river_tag_offer", "river_tag_zhou", "river_tag_inn"]
const TAKE_TAG := "take_river_tag"
const RETURN_TAG := "return_tag_to_zhou"
const LEAVE_TAG := "leave_tag_at_inn"


func tag_stage() -> String:
	var flags: Dictionary = state.flags
	if not flags.journey_home_recorded:
		return ""
	if flags.river_tag_returned:
		return "returned"
	if flags.river_tag_left_at_inn:
		return "inn"
	return "carried" if flags.river_tag_found else "offer"


func tag_counter_open(slot: int) -> bool:
	var window: Dictionary = pack.river_tag
	return slot >= int(window.first_slot) and slot <= int(window.last_slot)


func _check_action(action_id: String, action: Dictionary, expected_menu: bool, required_phase: String, walk_event_allowed: bool = false) -> Dictionary:
	var allowed := super._check_action(action_id, action, expected_menu, required_phase, walk_event_allowed)
	if allowed.ok and action_id == RETURN_TAG and not tag_counter_open(int(state.slot)):
		return {"ok": false, "reason": "北巷辰时至午时点货。", "code": "counter_closed"}
	return allowed


func _forecasts_choice(event_id: String) -> bool:
	return event_id in TAG_EVENTS or super._forecasts_choice(event_id)


func event_view() -> Dictionary:
	var view := super.event_view()
	if view.get("type") == "choice" and view.get("event_id") == "river_tag_zhou":
		var slot := int(state.slot)
		var window: Dictionary = pack.river_tag
		if not tag_counter_open(slot):
			view.text = window.early_zhou if slot < int(window.first_slot) else window.late_zhou
	return view


func _snapshot_error(candidate: Dictionary) -> String:
	var reason := super._snapshot_error(candidate)
	if not reason.is_empty():
		return reason
	var counts: Dictionary = candidate.counts
	var found := int(counts.get(TAKE_TAG, 0))
	var returned := int(counts.get(RETURN_TAG, 0))
	var at_inn := int(counts.get(LEAVE_TAG, 0))
	if found > 1 or returned + at_inn > found or candidate.flags.river_tag_found != (found == 1) \
			or candidate.flags.river_tag_returned != (returned == 1) or candidate.flags.river_tag_left_at_inn != (at_inn == 1):
		return "河畔遗签记录与木签去处不一致。"
	var noted := false
	var taken := false
	for entry: Dictionary in candidate.journal:
		match entry.action_id:
			INSCRIBE:
				noted = true
			TAKE_TAG:
				if not noted:
					return "先归廊记行，再到茶棚取签。"
				taken = true
			RETURN_TAG, LEAVE_TAG:
				if not taken or (entry.action_id == RETURN_TAG and not tag_counter_open(int(entry.before.slot))):
					return "木签交接次序或北巷收件时辰不符。"
	return ""
