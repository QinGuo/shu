extends "res://addons/cultivation_mode/river_tag_session.gd"

const REQUIRED_UNDERSTANDING := 3
const INSIGHT := {
	"id": "read_intent", "label": "识势", "effect": "check_step",
	"description": "选三格内将要移步的对手。对方留在原地出招。占一次出招，每场一次。",
	"range": 3, "damage": 0,
}
const DEFENSES := [START, ESCORT_START, RELAY_START]


func can_read_intent() -> bool:
	return int(state.stats.get("understanding", 0)) >= REQUIRED_UNDERSTANDING


func _battle_party_definition(action_id: String) -> Dictionary:
	var definition := super._battle_party_definition(action_id)
	if action_id not in DEFENSES or not can_read_intent():
		return definition
	definition.skills.append(INSIGHT.duplicate())
	definition.training_requirements[INSIGHT.id] = {"actor": "jiang", "label": "理解达到 %d" % REQUIRED_UNDERSTANDING}
	for member: Dictionary in definition.units:
		if member.id == "jiang":
			member.skills.append(INSIGHT.id)
			break
	return definition


func _battle_receipt_note(result: Dictionary) -> String:
	var note := super._battle_receipt_note(result)
	for member: Dictionary in result.units:
		if member.id == "jiang" and INSIGHT.id in member.get("spent_skills", []):
			return note + "砚秋用过识势，让一路来势停在原地。"
	return note
