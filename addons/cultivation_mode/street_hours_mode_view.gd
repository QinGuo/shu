extends "res://addons/cultivation_mode/sword_trial_mode_view.gd"

const StreetHoursWalker := preload("res://addons/cultivation_mode/street_hours_walker.gd")


func _create_town_walker() -> Control:
	if _current_pack().has("journey_home"):
		return StreetHoursWalker.new()
	return super._create_town_walker()
