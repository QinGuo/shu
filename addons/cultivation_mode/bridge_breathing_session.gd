extends "res://addons/cultivation_mode/partner_opening_session.gd"

const LESSON := "claim_mentor_lesson"
const EFFECT := "石桥首轮，砚秋带守势入场。"


func bridge_breathing_applies(action_id: String) -> bool:
	return action_id in [ESCORT_START, RELAY_START] and state.flags.mentor_lesson_accepted


func _battle_party_definition(action_id: String) -> Dictionary:
	var definition := super._battle_party_definition(action_id)
	if not bridge_breathing_applies(action_id):
		return definition
	for member: Dictionary in definition.units:
		if member.id == "jiang" and member.team == "player":
			member["opening_guard"] = true
			member["opening_guard_label"] = "调息"
			definition["opening_log"] = "砚秋 · 调息，首轮每次受击少受三点。"
			break
	return definition
