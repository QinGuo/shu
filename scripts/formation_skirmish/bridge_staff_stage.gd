extends "res://scripts/formation_skirmish/bridge_guard_footwork_stage.gd"


func _build_other_fighter(figure: Node3D, index: int, side: Color) -> void:
	super._build_other_fighter(figure, index, side)
	if index == BridgeRules.RAIDER and _bandits.has(index):
		_bandits[index].planted_staff = true


func _pose_bandit_attack(bandit: BridgeBandit, event: Dictionary, load: float, impact: float, follow: float) -> void:
	super._pose_bandit_attack(bandit, event, load, impact, follow)
	if event.index == BridgeRules.RAIDER and event.target == BridgeRules.BASKET and impact > 0.48:
		bandit.aim_staff(_staff_contact_target(event), smoothstep(0.48, 1.0, impact))


func _staff_contact_target(event: Dictionary) -> Vector3:
	var target := _world_position(event.to)
	var sense := (target - _world_position(event.from)).normalized()
	return _world.to_global(target + Vector3.UP * 0.49 - sense * 0.22)
