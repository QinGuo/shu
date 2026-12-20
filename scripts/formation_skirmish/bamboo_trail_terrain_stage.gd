extends "res://scripts/formation_skirmish/bamboo_trial_knot_stage.gd"

const STAIR_CENTER := -5.53
const STAIR_BEGIN := -0.63
const STAIR_TREAD := 0.61
const ROCK_RIM := [
	Vector2(-0.45, -0.23), Vector2(-0.18, -0.47), Vector2(0.25, -0.43),
	Vector2(0.54, -0.18), Vector2(0.36, 0.34), Vector2(-0.17, 0.44), Vector2(-0.49, 0.16),
]
const OBSTACLE_INK := Color("#e3b486")

var _inspected_rock := NO_CELL
var _blocking_rocks: Dictionary[Vector2i, MeshInstance3D] = {}
var _rock_faces: PackedVector3Array


func _ready() -> void:
	super._ready()
	tile_pressed.connect(_inspect_rock)


func _build_trail() -> void:
	super._build_trail()
	var ground := _world.get_node("BambooTrailGround") as MeshInstance3D
	(ground.material_override as ShaderMaterial).set_shader_parameter("joined_paths", true)


func _build_trail_steps(_rock_mesh: Mesh, _bank_stone: Material, rng: RandomNumberGenerator) -> void:
	var stair := Node3D.new()
	stair.name = "BambooTrailStairs"
	_world.add_child(stair)
	var slabs: Array[ShaderMaterial] = [
		_terrain_material(Color("#9a8a6d"), 0.40),
		_terrain_material(Color("#8b8068"), 0.47),
		_terrain_material(Color("#948670"), 0.53),
	]
	for step in 8:
		var z := STAIR_BEGIN - step * STAIR_TREAD
		var x := STAIR_CENTER + 0.10 * sin(step * 0.62)
		var w := rng.randf_range(1.38, 1.61)
		var top := 0.09 + step * 0.105
		var bottom := _trail_height(x, z) - 0.12
		var at := Vector3(x, (bottom + top) * 0.5, z)
		var slab := _box(stair, Vector3(w, top - bottom, STAIR_TREAD + 0.027), at, STONE)
		slab.name = "Tread_%d" % step
		slab.material_override = slabs[step % slabs.size()]
		slab.rotation.y = (rng.randf() - 0.5) * 0.095


func _build_mountain_obstacles(_rock_mesh: Mesh, _granite: Material) -> void:
	var rock := _split_boulder_mesh()
	_rock_faces = rock.get_faces()
	var granite := _terrain_material(Color("#777d6e"), 0.48)
	for cell: Vector2i in _battle.obstacles:
		var boulder := _part(_world, rock, _world_position(cell), STONE)
		boulder.name = "BlockedRock_%d_%d" % [cell.x, cell.y]
		boulder.material_override = granite
		boulder.rotation.y = float(cell.x + 2 * cell.y) * 0.59
		boulder.scale.y = 0.88 + 0.07 * (cell.y % 3)
		_blocking_rocks[cell] = boulder


func _split_boulder_mesh() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bands: Array[PackedVector3Array] = []
	for layer: Vector3 in [Vector3(0.79, -0.06, 0.0), Vector3(1.0, 0.16, 0.0),
			Vector3(0.80, 0.53, -0.045), Vector3(0.39, 0.73, 0.07)]:
		var band := PackedVector3Array()
		for i in ROCK_RIM.size():
			var rim: Vector2 = ROCK_RIM[i] * layer.x
			var height := layer.y + rim.x * 0.15 + sin(float(i) * 1.31) * 0.034
			band.append(Vector3(rim.x + layer.z, height, rim.y - layer.z * 0.42))
		bands.append(band)
	for row in bands.size() - 1:
		for i in ROCK_RIM.size():
			var next := (i + 1) % ROCK_RIM.size()
			_rock_facet(surface, bands[row][i], bands[row][next], bands[row + 1][i])
			_rock_facet(surface, bands[row][next], bands[row + 1][next], bands[row + 1][i])
	for i in ROCK_RIM.size():
		_rock_facet(surface, Vector3(0.06, 0.81, -0.06), bands[-1][i], bands[-1][(i + 1) % ROCK_RIM.size()])
	return surface.commit()


func _rock_facet(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	var normal := (c - a).cross(b - a).normalized()
	var inward := normal.dot((a + b + c) / 3.0 - Vector3.UP * 0.32) < 0
	surface.set_normal(-normal if inward else normal)
	surface.add_vertex(a)
	surface.add_vertex(c if inward else b)
	surface.add_vertex(b if inward else c)


func _inspect_rock(cell: Vector2i) -> void:
	_inspected_rock = cell if cell in _battle.obstacles else NO_CELL
	_strike_layer.queue_redraw()


func _cell_at(point: Vector2) -> Vector2i:
	var cell := super._cell_at(point)
	if not _deploying:
		return cell
	var vp_pt := _stage_to_viewport_point(point)
	var origin := _camera.project_ray_origin(vp_pt)
	var end := origin + _camera.project_ray_normal(vp_pt) * _camera.far
	var nearest := INF
	for blocked: Vector2i in _blocking_rocks:
		var depth := _ray_mesh_distance_squared(origin, end, _blocking_rocks[blocked], _rock_faces)
		if depth < nearest:
			nearest = depth
			cell = blocked
	return cell


func present(battle: Rules, deploying: bool, selected: int, events: Array[Dictionary] = []) -> void:
	_inspected_rock = NO_CELL
	super.present(battle, deploying, selected, events)


func _draw_strikes(canvas: Control) -> void:
	super._draw_strikes(canvas)
	if _deploying and _inspected_rock != NO_CELL:
		var outline := cell_polygon(_inspected_rock)
		outline.append(outline[0])
		canvas.draw_polyline(outline, OBSTACLE_INK, 2.5, true)
		_draw_field_caption(canvas, Vector2(26, 68), "山石 · 不可落位", OBSTACLE_INK)
