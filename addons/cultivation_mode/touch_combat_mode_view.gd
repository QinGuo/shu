extends "res://addons/cultivation_mode/swordbook_mode_view.gd"

const TouchBoard := preload("res://addons/cultivation_mode/touch_tactical_board.gd")


func _create_board() -> SparringBoard:
	return TouchBoard.new()
