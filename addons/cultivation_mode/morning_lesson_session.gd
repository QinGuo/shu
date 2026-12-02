extends "res://addons/cultivation_mode/first_trial_session.gd"

const EVENT := "morning_lesson"
const OPEN_LESSON := "open_morning_lesson"
const ROOTED := "learn_morning_root"
const STRIDE := "learn_morning_stride"
const ROOT_EFFECT := "首轮开场即有守势，每次受伤减三"
const STRIDE_EFFECT := "首轮移步距离加一格"


func lesson_day() -> int:
	return _lesson_day_for(state)


func _lesson_day_for(candidate: Dictionary) -> int:
	if candidate.flags.get("journey_home_recorded", false):
		for entry: Dictionary in candidate.journal:
			if entry.action_id == INSCRIBE:
				return int(entry.before.day) + 1
	return 0


func opening_stance() -> String:
	if int(state.counts.get(ROOTED, 0)) == 1:
		return "定桩 · " + ROOT_EFFECT
	if int(state.counts.get(STRIDE, 0)) == 1:
		return "活步 · " + STRIDE_EFFECT
	return ""


func available_actions(include_forecast: bool = false) -> Array[Dictionary]:
	var actions := super.available_actions(include_forecast)
	var first_day := lesson_day()
	for action: Dictionary in actions:
		if action.id == OPEN_LESSON:
			actions.erase(action)
			if first_day > 0 and int(state.day) >= first_day and not state.flags.morning_lesson_done:
				actions.push_front(action)
			break
	return actions


func _check_action(action_id: String, action: Dictionary, expected_menu: bool, required_phase: String, walk_event_allowed: bool = false) -> Dictionary:
	var allowed := super._check_action(action_id, action, expected_menu, required_phase, walk_event_allowed)
	if allowed.ok and action_id in [OPEN_LESSON, ROOTED, STRIDE]:
		var first_day := lesson_day()
		if first_day == 0 or int(state.day) < first_day:
			return {"ok": false, "code": "early_lesson", "reason": "归廊记行的次日可练。"}
	return allowed


func event_view() -> Dictionary:
	var view := super.event_view()
	if view.get("type") == "choice" and view.get("event_id") == EVENT:
		var route := _resolved_outcome(state.flags)
		var introduction := str(pack.morning_lesson.introductions.get(route, ""))
		if not introduction.is_empty():
			view.text = introduction + "\n" + str(view.text)
	return view


func _forecasts_choice(event_id: String) -> bool:
	return event_id == EVENT or super._forecasts_choice(event_id)


func _morning_lesson_applies(action_id: String) -> bool:
	return action_id in [START, FORMATION_START]


func _battle_party_definition(action_id: String) -> Dictionary:
	var definition := super._battle_party_definition(action_id)
	if not _morning_lesson_applies(action_id) or not state.flags.morning_lesson_done:
		return definition
	for member: Dictionary in definition.units:
		if member.id == "jiang" and member.team == "player":
			_set_morning_opening(member, ROOTED if int(state.counts.get(ROOTED, 0)) == 1 else STRIDE)
			break
	definition["opening_log"] = "砚秋 · " + opening_stance()
	return definition


func _set_morning_opening(member: Dictionary, lesson: String) -> void:
	if lesson == ROOTED:
		member["opening_guard"] = true
	else:
		member["opening_steps"] = 1


func _snapshot_error(candidate: Dictionary) -> String:
	var reason := super._snapshot_error(candidate)
	if not reason.is_empty():
		return reason
	var count := int(candidate.counts.get(ROOTED, 0)) + int(candidate.counts.get(STRIDE, 0))
	if count > 1 or candidate.flags.morning_lesson_done != (count == 1):
		return "晨课进度与行旅记录不一致。"
	if count == 1:
		var first_day := _lesson_day_for(candidate)
		for entry: Dictionary in candidate.journal:
			if entry.action_id in [ROOTED, STRIDE] and (first_day == 0 or int(entry.before.day) < first_day):
				return "晨课只能从记行次日起修习。"
	return ""
