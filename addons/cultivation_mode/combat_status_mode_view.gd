extends "res://addons/cultivation_mode/partner_opening_mode_view.gd"


func _create_board() -> SparringBoard:
	var board := super._create_board()
	board.detailed_status = board is IllustratedBridge
	return board
