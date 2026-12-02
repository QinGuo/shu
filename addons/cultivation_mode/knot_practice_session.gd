extends "res://addons/cultivation_mode/bridge_reflection_session.gd"

const KNOT_SKILL := {
	"id": "tighten", "label": "紧结", "effect": "repair",
	"description": "贴邻药篓修复最多四点耐久，每场一次，占一次出招。",
	"range": 1, "damage": 0, "recovery": 4,
}


func knows_knot() -> bool:
	return int(state.get("counts", {}).get(STUDY_KNOT, 0)) > 0


func _battle_party_definition(action_id: String) -> Dictionary:
	var definition := super._battle_party_definition(action_id)
	if action_id != START or not knows_knot():
		return definition
	definition.skills.append(KNOT_SKILL.duplicate())
	definition.training_requirements[KNOT_SKILL.id] = {"actor": "jiang", "label": "留下学扣绳"}
	for member: Dictionary in definition.units:
		if member.id == "jiang":
			member.skills.append(KNOT_SKILL.id)
			break
	return definition
