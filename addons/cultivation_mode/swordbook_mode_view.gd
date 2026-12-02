extends "res://addons/cultivation_mode/delivery_followup_mode_view.gd"

const SWORDBOOK_PATH := "res://games/shu_delivery_followup/swordbook_training.json"

var _swordbook: Dictionary = {}


func _ready() -> void:
	var loaded: Variant = JSON.parse_string(FileAccess.get_file_as_string(SWORDBOOK_PATH))
	if loaded is Dictionary:
		_swordbook = loaded
	super._ready()


func _create_session(pack: Dictionary) -> RefCounted:
	var session := super._create_session(pack)
	if session is SparringSession:
		session.swordbook_training = _swordbook
	return session


func _action_forecast_text(action: Dictionary, current_day: int) -> String:
	var preview := super._action_forecast_text(action, current_day)
	var technique: Dictionary = _swordbook.get("techniques", {}).get(action.id, {})
	if technique.has("practice_hint"):
		return preview + "\n" + str(technique.practice_hint)
	return preview
