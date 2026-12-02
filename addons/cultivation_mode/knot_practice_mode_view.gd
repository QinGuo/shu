extends "res://addons/cultivation_mode/day_route_mode_view.gd"

const KnotSession := preload("res://addons/cultivation_mode/knot_practice_session.gd")


func _create_session(pack: Dictionary) -> RefCounted:
	if not pack.has("bridge_reflection"):
		return super._create_session(pack)
	var session := KnotSession.new()
	session.swordbook_training = _swordbook
	return session


func _build_choice_prompt(parent: VBoxContainer, event_view: Dictionary) -> void:
	super._build_choice_prompt(parent, event_view)
	if event_view.get("event_id") == TraySession.HANDOFF_EVENT:
		parent.add_child(_make_label(_knot_training_hint(), 14, TEAL, true, "KnotSkillPreview"))


func _build_result_content(parent: VBoxContainer, state: Dictionary) -> void:
	super._build_result_content(parent, state)
	if state.last_result.get("action_id") == TraySession.STUDY_KNOT:
		var hint := _make_label(_knot_training_hint(), 14, TEAL, true, "KnotSkillLearned")
		parent.add_child(hint)
		parent.move_child(hint, parent.get_child_count() - 2)


func _action_forecast_text(action: Dictionary, current_day: int) -> String:
	var text := super._action_forecast_text(action, current_day)
	var session := _session as KnotSession
	if action.id == SparringSession.START and session != null and session.knows_knot():
		text += "\n砚秋可用紧结"
	return text


func _knot_training_hint() -> String:
	return "学会后可在后山试剑中用「紧结」。" + str(KnotSession.KNOT_SKILL.description)
