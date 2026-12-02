extends "res://addons/cultivation_mode/read_intent_session.gd"

const FAMILIAR_PRACTICES := 3
const FORM_COUNT := 5


func learned_form_count() -> int:
	var learned := 0
	for practice: String in sword_techniques():
		if int(state.counts.get(practice, 0)) > 0:
			learned += 1
	return learned


func _battle_party_definition(action_id: String) -> Dictionary:
	var definition := super._battle_party_definition(action_id)
	var techniques := sword_techniques()
	var varied := learned_form_count() == FORM_COUNT
	for member: Dictionary in definition.units:
		if member.id != "jiang":
			continue
		var familiar_forms: Array[String] = []
		var varied_forms: Array[String] = []
		for practice: String in techniques:
			var skill: String = techniques[practice].id
			if skill not in member.skills:
				continue
			if int(state.counts.get(practice, 0)) >= FAMILIAR_PRACTICES:
				familiar_forms.append(skill)
			if varied:
				varied_forms.append(skill)
		if not familiar_forms.is_empty():
			member["familiar_forms"] = familiar_forms
		if not varied_forms.is_empty():
			member["varied_forms"] = varied_forms
		break
	return definition


func _battle_receipt_note(result: Dictionary) -> String:
	var note := super._battle_receipt_note(result)
	for member: Dictionary in result.units:
		if member.id != "jiang":
			continue
		if member.get("familiar_used", false):
			note += "砚秋曾以熟招收剑，再移一步。"
		if member.get("varied_used", false):
			note += "砚秋曾以贯通换式，随剑入守势。"
		break
	return note
