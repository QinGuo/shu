extends "res://addons/cultivation_mode/journey_home_session.gd"


func _battle_receipt_note(result: Dictionary) -> String:
	if not is_escort_battle():
		return ""
	var basket: Dictionary = result.objective
	var condition := "%s耐久 %d/%d。" % [basket.name, int(basket.hp), int(basket.max_hp)]
	if result.outcome == "abandoned":
		return "主动撤回。" + condition
	if result.outcome == "victory":
		return "交割时，" + condition
	if int(basket.hp) == 0:
		return "药篓损尽，交割中止。" + condition
	return "两人力竭，交割中止。" + condition
