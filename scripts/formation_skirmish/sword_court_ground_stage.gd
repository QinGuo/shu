extends "res://scripts/formation_skirmish/sword_court_terrain_stage.gd"

const STONE_SEAM := Color("#493a301e")
const OPPONENT_STEP := Color("#dcc9ac")


func _init() -> void:
	show_ground_actions = true
	grounded_steps = true


func _grid_readable_edge(mesh: ImmediateMesh, center: Vector3, a: Vector3, b: Vector3, home: bool, current: bool) -> void:
	if _deploying:
		super._grid_readable_edge(mesh, center, a, b, home, current)
		return
	_grid_strip(mesh, a, b, a.lerp(center, 0.022), b.lerp(center, 0.022), STONE_SEAM)


func _show_step_ground(index: int, cell: Vector2i) -> void:
	var ink := FORM_LIGHT if _battle.units[index].team == 0 else OPPONENT_STEP
	_show_step_arrow(index, cell, ink)


func _begin_staged_attack(attack: Array[Dictionary], windup: bool) -> void:
	super._begin_staged_attack(attack, windup)
	var hit := attack[0]
	if windup and (hit.get("effect") == "pierce" or hit.get("basic_attack", {}).get("effect") == "line"):
		_set_ground_action({hit.to: STEP_INK}, attack)


func _settle_staged_push(shove: Dictionary) -> void:
	super._settle_staged_push(shove)
	var block: Vector2i = shove.get("blocked_cell", NO_CELL)
	if not block in _battle.obstacles:
		return
	var hit := _strike_marks[0]
	var marks := {hit.to: HIT_INK, block: OBSTACLE_INK}
	if shove.landing != hit.to:
		marks[shove.landing] = PUSH_LANDING_INK
	_set_ground_action(marks)
