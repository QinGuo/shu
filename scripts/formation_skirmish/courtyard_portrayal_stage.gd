extends "res://scripts/formation_skirmish/courtyard_charge_stage.gd"

const ClayRoof := preload("res://scripts/formation_skirmish/clay_roof.gd")
const STONE_INK := Color("#543326")
const OPEN_HEX := Color("#a7ddc1d4")
const SELECTED_HEX := Color("#e3ffecef")


func _tile_roof(parent: Node3D, ridge: Vector3, width: float, span: float, drop: float,
		tile := Color("#3e6159")) -> void:
	ClayRoof.build(parent, ridge, width, span, drop, tile)


func _aim_camera() -> void:
	_camera.position = Vector3(4.60, 10.60, 12.40)
	_camera.look_at(Vector3(-0.14, 0.0, -0.96))


func _wide_camera_size() -> float:
	var aspect := size.x / maxf(size.y, 1.0)
	return maxf(super._wide_camera_size(), maxf(7.70, 13.60 / maxf(aspect, 0.1)))


func _fit_camera() -> void:
	super._fit_camera()
	if _arrival_active:
		# Reserve the top of the frame for the eaves and the bottom for the portrait.
		_camera.size *= 1.12
		_camera.position += _camera.basis.y * 0.34


func _rebuild_grid() -> void:
	super._rebuild_grid()
	_grid.visible = not _arrival_active and not _live_battle


func set_live_battle(active: bool, deployment_pose: Dictionary = {}) -> void:
	super.set_live_battle(active, deployment_pose)
	_grid.visible = not _arrival_active and not active


func _grid_readable_edge(mesh: ImmediateMesh, center: Vector3, a: Vector3, b: Vector3,
		home: bool, current: bool) -> void:
	var edge := 0.026
	var ink := Color(STONE_INK, 0.46 if _deploying else 0.22)
	if current:
		ink = SELECTED_HEX
		edge = 0.057
	elif home:
		ink = OPEN_HEX
		edge = 0.040
	var inner_a := a.lerp(center, edge)
	var inner_b := b.lerp(center, edge)
	_grid_strip(mesh, a, b, inner_a, inner_b, ink)
	if home:
		mesh.surface_set_color(Color("#438f72", 0.30 if current else 0.13))
		for point: Vector3 in [center, inner_a, inner_b]:
			mesh.surface_add_vertex(point)
