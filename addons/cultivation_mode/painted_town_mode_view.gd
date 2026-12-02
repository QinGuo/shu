extends "res://addons/cultivation_mode/journey_home_mode_view.gd"

const PaintedWalker := preload("res://addons/cultivation_mode/painted_town_walker.gd")


func _create_town_walker() -> Control:
	if _current_pack().has("journey_home"):
		return PaintedWalker.new()
	return super._create_town_walker()
