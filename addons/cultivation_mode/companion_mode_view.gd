extends "res://addons/cultivation_mode/bridge_relay_mode_view.gd"


func _action_forecast_text(action: Dictionary, current_day: int) -> String:
	var preview := super._action_forecast_text(action, current_day)
	if action.id == "drill_with_tinglan":
		return preview + "\n听岚习得换位"
	return preview


func _bridge_status(flags: Dictionary) -> String:
	var status := super._bridge_status(flags)
	if flags.get("companion_swap_learned", false):
		var skill := "同门合练 · 听岚习得换位"
		return skill if status.is_empty() else skill + "\n" + status
	return status
