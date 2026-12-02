extends "res://scripts/formation_skirmish/courtyard_eaves_stage.gd"


func _init() -> void:
	planted_companion_steps = true


func _play_hit_reaction(hit: Dictionary, remaining: int) -> void:
	if _tinglan == null or hit.target != 1 or hit.get("charge") != "release" or hit.damage <= 0 or remaining <= 0 \
			or int(hit.get("push", {}).get("steps", 0)) > 0:
		super._play_hit_reaction(hit, remaining)
		return
	var direction := _world_position(hit.to) - _world_position(hit.from)
	var away := (_tinglan.global_basis.inverse() * direction).normalized()
	_tinglan.receive_charge(away, _presentation_tween())
