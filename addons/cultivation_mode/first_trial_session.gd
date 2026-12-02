extends "res://addons/cultivation_mode/skill_roster_session.gd"


func first_practice() -> Dictionary:
	if state.phase != PHASE_RESULT or state.scene != "back_mountain":
		return {}
	var practice: String = state.last_result.get("action_id", "")
	var moves := sword_techniques()
	if not moves.has(practice):
		return {}
	var times := 0
	for id: String in moves:
		times += int(state.counts.get(id, 0))
	return moves[practice] if times == 1 else {}


func trial_from_practice(run_id: String, revision: int, operation := "") -> Dictionary:
	if state.run_id != run_id or int(state.revision) != revision or first_practice().is_empty():
		return _failure("先收下当前这次练剑的回报。", "stale_operation")
	var report := state
	var closed := acknowledge_result()
	if not closed.ok:
		return closed
	var opened := select_action(START, operation)
	if not opened.ok:
		state = report
	return opened


func _battle_party_definition(action_id: String) -> Dictionary:
	var definition := super._battle_party_definition(action_id)
	if action_id == START:
		definition["record_skill_uses"] = true
	return definition


func _battle_receipt_note(result: Dictionary) -> String:
	if _active_encounter != START:
		return super._battle_receipt_note(result)
	var basket: Dictionary = result.objective
	var damage := "%s耐久 %d/%d。" % [basket.name, int(basket.hp), int(basket.max_hp)]
	var casts: Dictionary = result.get("skill_uses", {}).get("jiang", {})
	var used := PackedStringArray()
	for skill: Dictionary in sword_techniques().values():
		if casts.has(skill.id):
			used.append("%s %d 次" % [skill.label, int(casts[skill.id])])
	if used.is_empty():
		return damage
	return damage + "砚秋使出" + "、".join(used) + "。"
