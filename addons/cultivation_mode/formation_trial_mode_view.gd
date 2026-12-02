extends "res://addons/cultivation_mode/touch_combat_mode_view.gd"


func _action_preview_text(action: Dictionary) -> String:
	if action.id == SparringSession.FORMATION_START and not _snapshot().flags.mountain_duel_won:
		return "剑坪切磋取胜后开放"
	return super._action_preview_text(action)


func _action_forecast_text(action: Dictionary, current_day: int) -> String:
	var preview := super._action_forecast_text(action, current_day)
	if action.id == SparringSession.FORMATION_START:
		var reward: Dictionary = _current_pack().actions[SparringSession.FORMATION_PASS].gains
		return preview + "\n初胜 · " + _stat_changes_text(reward, true)
	return preview
