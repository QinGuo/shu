extends "res://scripts/formation_skirmish/sword_court_ground_stage.gd"

const ClayRoof := preload("res://scripts/formation_skirmish/clay_roof.gd")


func _tile_roof(parent: Node3D, ridge: Vector3, width: float, span: float, drop: float,
		tile := Color("#3e6159")) -> void:
	ClayRoof.build(parent, ridge, width, span, drop, tile)
