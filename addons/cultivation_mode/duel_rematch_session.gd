extends "res://addons/cultivation_mode/bridge_breathing_session.gd"

const REMATCH_LAYOUT := "res://games/shu_partner_opening/duel_rematch.json"

var _rematch_layout: Dictionary = {}


func configure(data: Dictionary) -> Dictionary:
	var setup := super.configure(data)
	if not setup.ok or not _encounters.has(DUEL_START):
		return setup
	var layout: Variant = JSON.parse_string(FileAccess.get_file_as_string(REMATCH_LAYOUT))
	if not layout is Dictionary or not layout.get("tinglan_position") is Array or not layout.get("presentation") is Dictionary:
		return _failure("剑坪复试的布阵资料无效。", "invalid_duel_rematch")
	var preview: Dictionary = _encounters[DUEL_START].definition.duplicate(true)
	_apply_rematch_layout(preview, layout)
	var checked := Rules.new().configure(preview)
	if not checked.ok:
		return checked
	_rematch_layout = layout
	return setup


func _rematch(action_id: String) -> bool:
	return action_id == DUEL_START and state.flags.get("mountain_duel_won", false)


func available_actions(include_forecast: bool = false) -> Array[Dictionary]:
	var actions := super.available_actions(include_forecast)
	for action: Dictionary in actions:
		if _rematch(action.id):
			action.label = "与听岚再切磋"
			action.description = "听岚换到剑坪上侧。复试收场花一时辰。"
			break
	return actions


func _check_action(action_id: String, action: Dictionary, expected_menu: bool, required_phase: String, walk_event_allowed: bool = false) -> Dictionary:
	if _rematch(action_id):
		action = action.duplicate()
		action["once_key"] = ""
	return super._check_action(action_id, action, expected_menu, required_phase, walk_event_allowed)


func _morning_lesson_applies(action_id: String) -> bool:
	return action_id == DUEL_START or super._morning_lesson_applies(action_id)


func _battle_party_definition(action_id: String) -> Dictionary:
	var definition := super._battle_party_definition(action_id)
	if _rematch(action_id):
		_apply_rematch_layout(definition, _rematch_layout)
	return definition


func _apply_rematch_layout(definition: Dictionary, layout: Dictionary) -> void:
	for member: Dictionary in definition.units:
		if member.id == "tinglan" and member.team == "enemy":
			member.pos = layout.tinglan_position.duplicate()
			break
	definition.presentation.merge(layout.presentation, true)


func _battle_completion_action(profile: Dictionary, result: Dictionary) -> String:
	if _rematch(_active_encounter):
		return profile.close_action
	return super._battle_completion_action(profile, result)


func _battle_receipt_note(result: Dictionary) -> String:
	var note := super._battle_receipt_note(result)
	if _rematch(_active_encounter) and result.phase == "won":
		return "这回复试得胜。首胜所得已记在前。" + note
	return note
