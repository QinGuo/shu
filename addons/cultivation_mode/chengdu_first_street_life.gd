extends "res://addons/cultivation_mode/chengdu_southgate_life.gd"
## Presentation only: original south-image coordinates, including north y < 0.
const CitizenLife = preload("res://addons/cultivation_mode/chengdu_first_street_citizen_life.gd")
var citizens := CitizenLife.new()
const STREET_CONFIG = "res://assets/data/chengdu-first-street-life.json"

func _init() -> void:
	config = JSON.parse_string(FileAccess.get_file_as_string(STREET_CONFIG))
	reset()

func reset() -> void:
	super.reset()
	if citizens != null: citizens.reset()

func advance(delta: float, dynamic: bool, foreground_busy: bool, player: Vector2, profile: String) -> void:
	cat_reserved = citizens.luo.owns_cat()
	super.advance(delta,dynamic,foreground_busy,player,profile)
	citizens.advance(delta,dynamic,foreground_busy,player+Vector2(0,800),cat)
