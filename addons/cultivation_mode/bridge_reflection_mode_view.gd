extends "res://addons/cultivation_mode/escort_cover_mode_view.gd"

const ReflectionSession := preload("res://addons/cultivation_mode/bridge_reflection_session.gd")


func _create_session(pack: Dictionary) -> RefCounted:
	if not pack.has("bridge_reflection"):
		return super._create_session(pack)
	var session := ReflectionSession.new()
	session.swordbook_training = _swordbook
	return session


func _build_choice_prompt(parent: VBoxContainer, event_view: Dictionary) -> void:
	super._build_choice_prompt(parent, event_view)
	var crossings: Array = event_view.get("crossings", [])
	if crossings.is_empty():
		return
	parent.add_child(_make_label(_crossing_lines(crossings), 15, TEAL, true, "BridgeReflectionFacts"))
	var facts: Dictionary = crossings.back().facts
	if facts.is_empty():
		return
	var note_key := "observe"
	if int(facts.absorbed) > 0:
		note_key = "shield"
	elif int(facts.cover_uses) > 0:
		note_key = "unspent"
	elif int(facts.swaps) > 0:
		note_key = "switch"
	elif facts.cover_known:
		note_key = "unplayed"
	var note := str(_current_pack().bridge_reflection.get(note_key, ""))
	if not note.is_empty():
		parent.add_child(_make_label(note, 14, INK, true, "BridgeReflectionNote"))


func _journey_detail(record: Dictionary) -> String:
	var detail := super._journey_detail(record)
	var crossings: Array = record.get("crossings", [])
	if crossings.is_empty():
		return detail
	return _crossing_lines(crossings) if detail.is_empty() else detail + "\n" + _crossing_lines(crossings)


func _crossing_lines(crossings: Array) -> String:
	var lines := PackedStringArray()
	for crossing: Dictionary in crossings:
		var lead := "首趟" if crossing.action in [SparringSession.ESCORT_PASS, SparringSession.ESCORT_CLOSE] else "补运"
		var facts: Dictionary = crossing.facts
		if facts.is_empty():
			var completed: bool = crossing.action in [SparringSession.ESCORT_PASS, SparringSession.RELAY_PASS]
			lines.append("%s · %s · 旧回执未录招式" % [lead, "交割" if completed else "未交割"])
			continue
		var outcome := "交割"
		if facts.outcome == "abandoned":
			outcome = "撤回"
		elif facts.outcome == "defeat":
			outcome = "药篓失守" if int(facts.basket_hp) == 0 else "交割中止"
		var summary := PackedStringArray([lead, outcome, "药篓 %d/%d" % [facts.basket_hp, facts.basket_max_hp]])
		if int(facts.swaps) > 0:
			summary.append("换位 %d 次" % facts.swaps)
		if int(facts.absorbed) > 0:
			summary.append("护篓挡下 %d 点" % facts.absorbed)
		elif int(facts.cover_uses) > 0:
			summary.append("摆过护势，未挡伤害")
		elif facts.cover_known:
			summary.append("已练护篓，未出招")
		lines.append(" · ".join(summary))
	return "\n".join(lines)
