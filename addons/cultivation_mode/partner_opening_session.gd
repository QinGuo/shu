extends "res://addons/cultivation_mode/tray_mark_session.gd"

const PARTNER_EVENT := "partner_opening"
const PARTNER_OPEN := "open_partner_opening"
const PARTNER_LEARN := "learn_partner_opening"
const DRILL_ACTIONS := ["drill_with_tinglan", "drill_basket_cover"]


func partner_lesson_available() -> bool:
	return state.flags.morning_lesson_done and not state.flags.partner_opening_done \
		and (state.flags.companion_swap_learned or state.flags.companion_cover_learned)


func partner_stance() -> String:
	return "活步 · " + STRIDE_EFFECT if _jiang_rooted() else "定桩 · " + ROOT_EFFECT


func available_actions(include_forecast: bool = false) -> Array[Dictionary]:
	var actions := super.available_actions(include_forecast)
	for action: Dictionary in actions:
		if action.id == PARTNER_OPEN:
			actions.erase(action)
			if partner_lesson_available():
				actions.push_front(action)
			break
	return actions


func _check_action(action_id: String, action: Dictionary, expected_menu: bool, required_phase: String, walk_event_allowed: bool = false) -> Dictionary:
	var allowed := super._check_action(action_id, action, expected_menu, required_phase, walk_event_allowed)
	if allowed.ok and action_id in [PARTNER_OPEN, PARTNER_LEARN] and not partner_lesson_available():
		return _failure("学过晨课并和听岚合练过换位或护篓，才能同练起手。", "partner_lesson_not_ready")
	return allowed


func _forecasts_choice(event_id: String) -> bool:
	return event_id == PARTNER_EVENT or super._forecasts_choice(event_id)


func event_view() -> Dictionary:
	var view := super.event_view()
	if view.get("type") == "choice" and view.get("event_id") == PARTNER_EVENT:
		var introduction: String = pack.partner_opening.root if _jiang_rooted() else pack.partner_opening.stride
		view.text = introduction + "\n" + str(view.text)
	return view


func _battle_party_definition(action_id: String) -> Dictionary:
	var definition := super._battle_party_definition(action_id)
	if not state.flags.partner_opening_done or action_id not in [START, FORMATION_START]:
		return definition
	for member: Dictionary in definition.units:
		if member.id == "tinglan" and member.team == "player":
			if _jiang_rooted():
				member["opening_steps"] = 1
			else:
				member["opening_guard"] = true
			definition["opening_log"] += "\n听岚 · " + partner_stance()
			break
	return definition


func _snapshot_error(candidate: Dictionary) -> String:
	var reason := super._snapshot_error(candidate)
	if not reason.is_empty():
		return reason
	var had_morning := false
	var had_drill := false
	var trained := 0
	for entry: Dictionary in candidate.journal:
		var id: String = entry.action_id
		if id in [ROOTED, STRIDE]:
			had_morning = true
		elif id in DRILL_ACTIONS:
			had_drill = true
		elif id == PARTNER_LEARN:
			if not had_morning or not had_drill:
				return "同门先手须在晨课和同门合练之后习得。"
			trained += 1
	if trained > 1 or candidate.flags.partner_opening_done != (trained == 1):
		return "同门先手进度与行旅记录不一致。"
	return ""


func _jiang_rooted() -> bool:
	return int(state.counts.get(ROOTED, 0)) > 0
