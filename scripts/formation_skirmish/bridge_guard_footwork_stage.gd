extends "res://scripts/formation_skirmish/bridge_arrival_stage.gd"


func _init() -> void:
	super._init()
	planted_companion_steps = true


func _build_other_fighter(figure: Node3D, index: int, side: Color) -> void:
	super._build_other_fighter(figure, index, side)
	if index == BridgeRules.TINGLAN and _tinglan != null:
		_tinglan.planted_guard = true
