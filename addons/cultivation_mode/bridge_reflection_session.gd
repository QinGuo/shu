extends "res://addons/cultivation_mode/escort_cover_session.gd"

const CROSSINGS := [ESCORT_PASS, ESCORT_CLOSE, RELAY_PASS, RELAY_CLOSE]
const REFLECTION_EVENTS := ["journey_home_bridge", "journey_home_relay", "journey_home_road"]
const FACTS := "bridge_teamwork"


func bridge_rehearsal_encounter() -> String:
	if state.get("scene") != "tingyu_corridor" or state.get("phase") not in [PHASE_READY, PHASE_RESULT]:
		return ""
	if state.flags.get("escort_relay_reported", false):
		return RELAY_START
	return ESCORT_START if state.flags.get("escort_reported", false) else ""


func bridge_rehearsal_options() -> Array[String]:
	var recorded := bridge_rehearsal_encounter()
	if recorded.is_empty():
		return []
	if recorded == ESCORT_START and relay_status(int(state.day)) in ["wait_day", "ready"]:
		return [ESCORT_START, RELAY_START]
	return [recorded]


func make_bridge_rehearsal(requested: String = "") -> Rules:
	var encounter := bridge_rehearsal_encounter() if requested.is_empty() else requested
	if not requested.is_empty() and requested not in bridge_rehearsal_options():
		return null
	if encounter.is_empty():
		return null
	var definition := _battle_party_definition(encounter)
	definition.erase("record_teamwork")
	definition.survive_rounds = 1
	var presentation: Dictionary = definition.presentation
	presentation.merge({
		"title": "桥口演练 · %s" % ("补运" if encounter == RELAY_START else "首趟"),
		"goal": "免费演练，守一回合",
		"open_log": "可试一手卡位或护篓，再复位比对。",
		"hold_log": "这一轮已结算。",
		"win_log": "来势已散，这一轮结束。",
		"win": "演练完成",
		"loss": "演练完成",
		"exit": "回听雨廊",
		"return": "回听雨廊",
	}, true)
	var rehearsal := Rules.new()
	return rehearsal if rehearsal.configure(definition).ok else null


func _battle_definition(profile: Dictionary) -> Dictionary:
	var definition := super._battle_definition(profile)
	if profile.pass_action not in [ESCORT_PASS, RELAY_PASS]:
		return definition
	definition = definition.duplicate()
	definition["record_teamwork"] = true
	return definition


func _battle_receipt_details(receipt: Dictionary, result: Dictionary) -> Dictionary:
	var details := super._battle_receipt_details(receipt, result)
	if not result.has("teamwork"):
		return details
	var facts: Dictionary = result.teamwork.duplicate()
	facts["basket_hp"] = result.objective.hp
	facts["basket_max_hp"] = result.objective.max_hp
	facts["outcome"] = result.outcome
	facts["cover_known"] = state.flags.companion_cover_learned
	details[FACTS] = facts
	return details


func event_view() -> Dictionary:
	var view := super.event_view()
	if view.get("type") == "choice" and view.get("event_id") in REFLECTION_EVENTS:
		view["crossings"] = _journey_crossings()
	return view


func journey_record() -> Dictionary:
	var record := super.journey_record()
	if not record.is_empty():
		record["crossings"] = _journey_crossings()
	return record


func _journey_crossings() -> Array[Dictionary]:
	var crossings: Array[Dictionary] = []
	for entry: Dictionary in state.journal:
		var action: String = entry.action_id
		if action == INSCRIBE:
			break
		if action in CROSSINGS:
			crossings.append({"action": action, "facts": entry.get(FACTS, {}).duplicate()})
	return crossings


func _validate_result(value: Dictionary, operation_id: String, kind: String, action_id: String, wrapper: Dictionary) -> bool:
	if not value.has(FACTS):
		return super._validate_result(value, operation_id, kind, action_id, wrapper)
	if kind != "action" or action_id not in CROSSINGS or not value[FACTS] is Dictionary:
		return false
	var facts: Dictionary = value[FACTS]
	if not _valid_crossing_facts(facts, action_id):
		return false
	var original := value.duplicate()
	original.erase(FACTS)
	return super._validate_result(original, operation_id, kind, action_id, wrapper)


func _valid_crossing_facts(facts: Dictionary, action: String) -> bool:
	var counters := ["cover_uses", "absorbed", "swaps", "basket_hp", "basket_max_hp"]
	if not _has_only_keys(facts, counters + ["outcome", "cover_known"]) or not facts.cover_known is bool:
		return false
	for key: String in counters:
		if not _is_integer(facts[key]) or facts[key] < 0:
			return false
	var first := action in [ESCORT_PASS, ESCORT_CLOSE]
	var definition: Dictionary = _encounters[ESCORT_START if first else RELAY_START].definition
	var victory := action in [ESCORT_PASS, RELAY_PASS]
	if facts.outcome not in (["victory"] if victory else ["abandoned", "defeat"]):
		return false
	return (facts.basket_max_hp == definition.objective.max_hp and facts.basket_hp <= facts.basket_max_hp
		and (not victory or facts.basket_hp > 0)
		and facts.cover_uses + facts.swaps <= definition.survive_rounds
		and facts.absorbed <= facts.cover_uses * pack.escort_cover_training.skill.reduction
		and (facts.cover_known or facts.cover_uses == 0))


func _snapshot_error(candidate: Dictionary) -> String:
	var reason := super._snapshot_error(candidate)
	if not reason.is_empty():
		return reason
	var cover_learned := false
	var swap_learned := false
	for entry: Dictionary in candidate.journal:
		if entry.action_id == pack.escort_cover_training.action:
			cover_learned = true
		if entry.action_id == pack.companion_training.action:
			swap_learned = true
		if entry.has(FACTS):
			var facts: Dictionary = entry[FACTS]
			if facts.cover_known != cover_learned or (facts.swaps > 0 and not swap_learned):
				return "石桥回执中的同门配合与修习顺序不一致。"
	return ""
