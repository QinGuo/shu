extends "res://addons/cultivation_mode/bridge_escort_mode_view.gd"

const TacticalBoard = preload("res://addons/cultivation_mode/tactical_board.gd")


func _create_board() -> SparringBoard:
	return TacticalBoard.new()
