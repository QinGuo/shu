extends "res://scripts/formation_skirmish/courtyard_contact_readout_stage.gd"

const STONE_SEAM := Color("#493a301e")
const WOODEN_STEP := Color("#dcc9ac")


func _init() -> void:
	show_live_south_arrow = false


func _grid_readable_edge(mesh: ImmediateMesh, center: Vector3, a: Vector3, b: Vector3, home: bool, current: bool) -> void:
	if _deploying:
		super._grid_readable_edge(mesh, center, a, b, home, current)
		return
	_grid_strip(mesh, a, b, a.lerp(center, 0.022), b.lerp(center, 0.022), STONE_SEAM)


func _show_step_ground(index: int, cell: Vector2i) -> void:
	var ink := FORM_LIGHT if _battle.units[index].team == 0 else WOODEN_STEP
	_show_step_arrow(index, cell, ink)
