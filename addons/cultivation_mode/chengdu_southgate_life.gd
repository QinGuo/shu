extends "res://addons/cultivation_mode/dock_corner_life.gd"
## Reuse the tested observer; only this painting's habitat and route data change.
const SOUTHGATE_CONFIG = "res://assets/data/chengdu-southgate-life.json"

func _init() -> void:
	config = JSON.parse_string(FileAccess.get_file_as_string(SOUTHGATE_CONFIG))
	reset()
