extends "res://addons/cultivation_mode/bookstall_mode_view.gd"

const AnimatedBoard = preload("res://addons/cultivation_mode/animated_tactical_board.gd")


func _create_board() -> SparringBoard:
	return AnimatedBoard.new()
