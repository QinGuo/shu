extends "res://addons/cultivation_mode/illustrated_bridge_mode_view.gd"

const EscortCoverSession := preload("res://addons/cultivation_mode/escort_cover_session.gd")


func _create_session(pack: Dictionary) -> RefCounted:
	if not pack.has("escort_cover_training"):
		return super._create_session(pack)
	var session := EscortCoverSession.new()
	session.swordbook_training = _swordbook
	return session


func _show_choice_cancel(event_view: Dictionary) -> bool:
	return event_view.get("event_id") != EscortCoverSession.DRILLS and super._show_choice_cancel(event_view)


func _build_choice_prompt(parent: VBoxContainer, event_view: Dictionary) -> void:
	super._build_choice_prompt(parent, event_view)
	if event_view.get("event_id") == EscortCoverSession.DRILLS:
		_build_training_arrival_warning(parent, event_view, "合练后下山", "CompanionTravelForecast")
