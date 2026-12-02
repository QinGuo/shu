extends "res://addons/cultivation_mode/sparring_session.gd"

const DEBRIEF := "formation_debrief"
const OPEN_DEBRIEF := "open_formation_debrief"
const BLADE := "debrief_blade"
const TEAM := "debrief_team"


func available_actions(include_forecast: bool = false) -> Array[Dictionary]:
	var actions := super.available_actions(include_forecast)
	if not state.flags.formation_cleared or state.flags.formation_debrief_done:
		return actions.filter(func(action: Dictionary) -> bool: return action.id != OPEN_DEBRIEF)
	return actions


func event_view() -> Dictionary:
	var view := super.event_view()
	if view.get("type") != "choice" or not _forecasts_choice(str(view.event_id)):
		return view
	for option: Dictionary in view.options:
		if not option.enabled or option.action.is_empty():
			continue
		var action: Dictionary = pack.actions[option.action]
		var effects := _project_action_effects(action)
		option["forecast"] = {"duration": int(action.duration), "stats": effects.delta, "time": effects.time}
	return view


func _forecasts_choice(event_id: String) -> bool:
	return event_id == DEBRIEF


func _snapshot_error(candidate: Dictionary) -> String:
	var reason := super._snapshot_error(candidate)
	if not reason.is_empty():
		return reason
	var count := int(candidate.counts.get(BLADE, 0)) + int(candidate.counts.get(TEAM, 0))
	if count > 1 or candidate.flags.formation_debrief_done != (count == 1) or (count == 1 and not candidate.flags.formation_cleared):
		return "阵后问剑进度与行旅记录不一致。"
	return ""
