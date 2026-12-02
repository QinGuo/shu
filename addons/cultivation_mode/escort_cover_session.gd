extends "res://addons/cultivation_mode/bridge_rounds_session.gd"

const DRILLS := "companion_drills"


func _forecasts_choice(event_id: String) -> bool:
	return event_id == DRILLS or super._forecasts_choice(event_id)


func _allows_action_receipt(action_id: String) -> bool:
	# The previous editions recorded the swap lesson as a direct action.
	return action_id == pack.companion_training.action or super._allows_action_receipt(action_id)
