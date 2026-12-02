extends "res://scripts/formation_skirmish/bridge_river_stage.gd"

const BridgeSound := preload("res://scripts/formation_skirmish/bridge_sound.gd")


func _make_battle_audio() -> FormationAudio:
	return BridgeSound.new()


func show_review(frame: Dictionary) -> void:
	if _battle_audio != null:
		(_battle_audio as BridgeSound).set_reviewing(not frame.is_empty())
	super.show_review(frame)
