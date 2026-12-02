extends "res://addons/cultivation_mode/sword_training_session.gd"

const HANDOFF := "companion_handoff"
const OPEN_HANDOFF := "open_companion_handoff"
const HANDOFF_SWAP := "learn_handoff_swap"
const HANDOFF_COVER := "learn_handoff_cover"
const LESSONS := {HANDOFF_SWAP: "drill_with_tinglan", HANDOFF_COVER: "drill_basket_cover"}
const REPORTS := {REPORT_PASS: ESCORT_PASS, REPORT_CLOSE: ESCORT_CLOSE,
	RELAY_REPORT_PASS: RELAY_PASS, RELAY_REPORT_CLOSE: RELAY_CLOSE}


func available_actions(include_forecast: bool = false) -> Array[Dictionary]:
	var actions := super.available_actions(include_forecast)
	for action: Dictionary in actions:
		if action.id == OPEN_HANDOFF:
			actions.erase(action)
			if _can_discover_handoff():
				actions.push_front(action)
			break
	return actions


func _can_discover_handoff() -> bool:
	return not state.flags.companion_handoff_done and not _reported_crossing(state.journal).is_empty() \
		and (state.flags.companion_swap_learned or state.flags.companion_cover_learned)


func _check_action(action_id: String, action: Dictionary, expected_menu: bool, required_phase: String, walk_event_allowed: bool = false) -> Dictionary:
	var allowed := super._check_action(action_id, action, expected_menu, required_phase, walk_event_allowed)
	if allowed.ok and (action_id == OPEN_HANDOFF or action_id in LESSONS) and not _can_discover_handoff():
		return _failure("石桥复命后，练过换位或护篓才可商量换手。", "handoff_not_ready")
	return allowed


func _reported_crossing(journal: Array) -> Dictionary:
	var crossing: Dictionary = {}
	var reported: Dictionary = {}
	for entry: Dictionary in journal:
		if entry.action_id in CROSSINGS:
			crossing = entry
		elif REPORTS.get(entry.action_id) == crossing.get("action_id", ""):
			reported = crossing
	return reported


func _forecasts_choice(event_id: String) -> bool:
	return event_id == HANDOFF or super._forecasts_choice(event_id)


func event_view() -> Dictionary:
	var view := super.event_view()
	if view.get("type") != "choice" or state.flags.companion_handoff_done:
		return view
	if view.event_id not in [HANDOFF, DRILLS]:
		return view
	var crossing := _reported_crossing(state.journal)
	if not crossing.is_empty():
		view.text = pack.companion_handoff.introductions[_reply(crossing)] + "\n" + str(view.text)
	return view


func _reply(crossing: Dictionary) -> String:
	var facts: Dictionary = crossing.get(FACTS, {})
	if crossing.action_id in [ESCORT_CLOSE, RELAY_CLOSE]:
		match facts.get("outcome", ""):
			"abandoned": return "withdrawn"
			"defeat": return "failed"
		return "unrecorded_close"
	if int(facts.get("absorbed", 0)) > 0:
		return "covered"
	if int(facts.get("swaps", 0)) > 0:
		return "swapped"
	return "delivered"


func _handoff_lesson() -> String:
	for lesson: String in LESSONS:
		if int(state.counts.get(lesson, 0)) > 0:
			return lesson
	return ""


func _battle_party_definition(action_id: String) -> Dictionary:
	var definition := super._battle_party_definition(action_id)
	var lesson := _handoff_lesson()
	if lesson.is_empty() or action_id == DUEL_START or (lesson == HANDOFF_COVER and not definition.has("objective")):
		return definition
	var skill: Dictionary = (pack.companion_training if lesson == HANDOFF_SWAP else pack.escort_cover_training).skill.duplicate(true)
	if lesson == HANDOFF_SWAP:
		skill.description = "与相邻同伴交换位置。砚秋本轮每次受击少受三点伤害。"
	skill.description += " 每轮全队只可用一次换位或护篓。"
	var skill_id: String = skill.id
	var skills: Array = definition.skills
	var current := skills.find_custom(func(existing): return existing.id == skill_id)
	if current < 0:
		skills.append(skill)
	else:
		skills[current] = skill
	for member: Dictionary in definition.units:
		if member.id == "jiang":
			member.skills.append(skill_id)
		elif member.id == "tinglan":
			member.skills.erase(skill_id)
	definition.training_requirements[skill_id] = {"actor": "jiang", "label": "剑坪换手"}
	definition["shared_teamwork"] = true
	definition["record_skill_uses"] = true
	return definition


func _battle_receipt_note(result: Dictionary) -> String:
	var note := super._battle_receipt_note(result)
	var lesson := _handoff_lesson()
	if lesson.is_empty():
		return note
	var skill := "swap" if lesson == HANDOFF_SWAP else "cover"
	if int(result.get("skill_uses", {}).get("jiang", {}).get(skill, 0)) > 0:
		note += "砚秋按约领过换位。" if skill == "swap" else "砚秋按约接过了护篓。"
	return note


func _snapshot_error(candidate: Dictionary) -> String:
	var reason := super._snapshot_error(candidate)
	if not reason.is_empty():
		return reason
	var learned := []
	var reported := false
	var settled := 0
	for entry: Dictionary in candidate.journal:
		var action: String = entry.action_id
		if action in REPORTS:
			reported = true
		if action in LESSONS.values():
			learned.append(action)
		if action in LESSONS:
			if not reported or LESSONS[action] not in learned:
				return "换手合练需要此前的石桥复命与同门功课。"
			settled += 1
	if settled > 1 or candidate.flags.companion_handoff_done != (settled == 1):
		return "剑坪换手进度与行旅记录不一致。"
	return ""
