extends "res://addons/cultivation_mode/bridge_rounds_mode_view.gd"

const IllustratedBridge := preload("res://addons/cultivation_mode/illustrated_bridge_board.gd")


func _create_board() -> SparringBoard:
	if _current_pack().has("journey_home") and (_session as SparringSession).is_escort_battle():
		return IllustratedBridge.new()
	return super._create_board()
