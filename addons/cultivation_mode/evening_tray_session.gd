extends "res://addons/cultivation_mode/formation_debrief_session.gd"

const OFFER_EVENT := "evening_tray_offer"
const HANDOFF_EVENT := "evening_tray_return"
const OPEN_TRAY := "open_evening_tray"
const ACCEPT_TRAY := "accept_empty_tray"
const RETURN_TRAY := "return_empty_tray"
const STUDY_KNOT := "study_empty_tray_knot"


func _forecasts_choice(event_id: String) -> bool:
	return event_id == HANDOFF_EVENT or super._forecasts_choice(event_id)


func _snapshot_error(candidate: Dictionary) -> String:
	var reason := super._snapshot_error(candidate)
	if not reason.is_empty():
		return reason
	var accepted_count := int(candidate.counts.get(ACCEPT_TRAY, 0))
	var settled_count := int(candidate.counts.get(RETURN_TRAY, 0)) + int(candidate.counts.get(STUDY_KNOT, 0))
	var flags: Dictionary = candidate.flags
	if (accepted_count > 1 or settled_count > accepted_count
			or flags.empty_tray_carried != (accepted_count == 1) or flags.empty_tray_returned != (settled_count == 1)
			or (flags.empty_tray_carried and flags.herb_delivery_done)):
		return "空匾差事进度与行旅记录不一致。"
	var hint_available := false
	for entry: Dictionary in candidate.journal:
		if entry.action_id == STUDY_KNOT:
			hint_available = true
		elif hint_available and has_knot_bonus(entry.action_id):
			hint_available = false
	if flags.tray_knot_hint != hint_available:
		return "扣绳所得与修习记录不一致。"
	return ""


func has_knot_bonus(action_id: String) -> bool:
	var action: Dictionary = pack.actions.get(action_id, {})
	return action.get("bonuses", []).any(func(bonus: Dictionary) -> bool: return bonus.flag == "tray_knot_hint")
