extends "res://addons/cultivation_mode/tray_mark_mode_view.gd"

const MountainBoard := preload("res://addons/cultivation_mode/mountain_battle_board.gd")


func _create_board() -> SparringBoard:
	if _session is MarkSession and _snapshot().scene == "back_mountain":
		return MountainBoard.new()
	return super._create_board()
