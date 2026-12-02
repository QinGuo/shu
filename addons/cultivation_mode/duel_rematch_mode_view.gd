extends "res://addons/cultivation_mode/noon_journal_mode_view.gd"

const DuelRematchSession := preload("res://addons/cultivation_mode/duel_rematch_session.gd")


func _create_session(pack: Dictionary) -> RefCounted:
	if pack.get("id") != CHAPTER_PACK:
		return super._create_session(pack)
	var session := DuelRematchSession.new()
	session.swordbook_training = _swordbook
	return session


func _build_choice_prompt(parent: VBoxContainer, view: Dictionary) -> void:
	super._build_choice_prompt(parent, view)
	if view.get("event_id") == MorningLessonSession.EVENT:
		var scope := parent.get_node_or_null("MorningLessonScope") as Label
		if scope != null:
			scope.text = "只选一门，后山试剑、破阵与切磋都可用。"


func _action_forecast_text(action: Dictionary, current_day: int) -> String:
	var text := super._action_forecast_text(action, current_day)
	if action.id == SparringSession.DUEL_START and _session is DuelRematchSession and _snapshot().flags.mountain_duel_won:
		text += "\n听岚在剑坪上侧"
	return text
