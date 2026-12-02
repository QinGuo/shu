extends "res://scripts/formation_skirmish/duel_formation_stage.gd"

const COURT_LEFT := -6.55
const COURT_RIGHT := 6.43
const COURT_BACK := -3.17
const COURT_FRONT := 3.56
const STAIR_X := 1.30
const EAVES := Color("#3d625a")
const COLUMNS := Color("#49382d")
const PLASTER := Color("#b0a189")
const FLAGSTONES := ["#978876", "#a49782", "#8f9283", "#9b8d77"]
const PATH_STONES := ["#88816e", "#938a73", "#818372", "#9a8c73"]
const SOUTH_PATH_Z := COURT_FRONT + 1.34
const WEST_APRON := Rect2(-10.25, COURT_BACK, 3.70, COURT_FRONT - COURT_BACK)


func _configure_lighting(sun: DirectionalLight3D, ambient: Environment) -> void:
	super._configure_lighting(sun, ambient)
	sun.rotation_degrees = Vector3(-43, 154, 0)
	sun.light_color = Color("#ffe7c4")
	sun.light_energy = 0.84
	ambient.ambient_light_energy = 0.51


func _wide_camera_size() -> float:
	return super._wide_camera_size() * 1.15


func _build_mountain_court() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 15591
	var masonry := _terrain_material(Color("#79776a"), 0.58)
	var coping := _terrain_material(Color("#a19a87"), 0.49)
	_build_sword_terrace(masonry, coping)
	_pave_sword_terrace(rng)
	_build_north_gallery(masonry, coping)
	_build_side_garden(masonry, coping, rng)
	if court_surroundings:
		_build_court_walkways(masonry, coping)
	var boulder := SphereMesh.new()
	boulder.radius = 0.48
	boulder.height = 0.84
	boulder.radial_segments = 6
	boulder.rings = 3
	_build_mountain_obstacles(boulder, _terrain_material(Color("#686f68"), 0.40))
	_pine(Vector3(-7.06, 0.05, -4.08), 1.16, 0.46, rng)
	_pine(Vector3(-3.72, 0.37, -6.34), 0.97, -0.26, rng)
	_pine(Vector3(6.92, 0.06, -4.02), 1.37, -0.60, rng)


func _build_sword_terrace(masonry: Material, coping: Material) -> void:
	var terrace := Node3D.new()
	terrace.name = "SwordTerrace"
	_world.add_child(terrace)
	var earth := _terrain_material(Color("#62634b"), 0.79)
	_box(terrace, Vector3(31.5, 0.32, 15.10), Vector3(0, -0.58, 1.60), STONE).material_override = earth
	_box(terrace, Vector3(14.2, 0.66, 2.85), Vector3(-0.48, -0.081, -6.35), STONE).material_override = earth
	var width := COURT_RIGHT - COURT_LEFT
	var depth := COURT_FRONT - COURT_BACK
	var base := _box(terrace, Vector3(width, 0.40, depth),
		Vector3((COURT_LEFT + COURT_RIGHT) * 0.5, -0.274, (COURT_FRONT + COURT_BACK) * 0.5), STONE)
	base.material_override = masonry
	for span: Vector2 in [Vector2(COURT_LEFT, STAIR_X - 1.11), Vector2(STAIR_X + 1.11, COURT_RIGHT)]:
		var count := ceili((span.y - span.x) / 0.92)
		var pitch := (span.y - span.x) / count
		for index in count:
			var at := Vector3(span.x + (index + 0.5) * pitch, -0.115, COURT_FRONT - 0.07)
			_box(terrace, Vector3(pitch - 0.015, 0.23, 0.23), at, STONE).material_override = coping
	var steps := Node3D.new()
	steps.name = "SouthStoneSteps"
	steps.position = Vector3(STAIR_X, -0.42, COURT_FRONT + 0.16)
	terrace.add_child(steps)
	_build_steps(steps, 2.18, 4, 0.102, 0.34, coping)
	for side: float in [-1.0, 1.0]:
		var cap := _box(steps, Vector3(0.27, 0.21, 0.43), Vector3(side * 1.22, 0.28, 0.06), STONE)
		cap.material_override = masonry
	if not court_surroundings:
		for row in range(2):
			for side: float in [-1.0, 1.0]:
				var at := Vector3(STAIR_X + side * 0.41, -0.396, COURT_FRONT + 1.41 + row * 0.43)
				_box(terrace, Vector3(0.78, 0.05, 0.41), at, STONE).material_override = coping


func _pave_sword_terrace(rng: RandomNumberGenerator) -> void:
	var palettes: Array[Array] = [[], [], [], []]
	_lay_flagstones(palettes, Rect2(COURT_LEFT, COURT_BACK, COURT_RIGHT - COURT_LEFT, COURT_FRONT - COURT_BACK), 0.0, 12, rng)
	_place_paving(palettes, FLAGSTONES, 0.45)


func _lay_flagstones(palettes: Array[Array], area: Rect2, surface: float, rows: int, rng: RandomNumberGenerator) -> void:
	const slab_width := 0.81
	var row_depth := area.size.y / rows
	var columns := ceili(area.size.x / slab_width)
	for row in rows:
		var z := area.position.y + (row + 0.5) * row_depth
		var origin := area.position.x - slab_width * 0.5 * (row % 2)
		for column in range(columns + 1):
			var left := maxf(area.position.x, origin + column * slab_width)
			var right := minf(area.end.x, origin + (column + 1) * slab_width)
			if right - left < 0.07:
				continue
			var position := Vector3((left + right) * 0.5, surface - 0.053, z)
			var dimensions := Vector3(right - left - 0.021, 0.09, row_depth - 0.022)
			var angle := Basis(Vector3.UP, rng.randf_range(-0.011, 0.011))
			palettes[rng.randi_range(0, 3)].append(Transform3D(angle.scaled_local(dimensions), position))


func _build_court_walkways(masonry: Material, coping: Material) -> void:
	var walks := Node3D.new()
	walks.name = "CourtWalkways"
	_world.add_child(walks)
	var rng := RandomNumberGenerator.new()
	rng.seed = 36219
	var paths: Array[Array] = [[], [], [], []]
	var south := Rect2(-10.25, SOUTH_PATH_Z, 18.60, 3.60)
	var stair_landing := Vector2(STAIR_X - 1.18, STAIR_X + 1.18)
	# The paver tops must sit above the grade at -0.42.
	var lane_surface := -0.405
	var gate_path := Rect2(-5.88, -10.47, 2.47, 3.50)
	_lay_flagstones(paths, WEST_APRON, 0.0, 12, rng)
	_lay_flagstones(paths, south, lane_surface, 7, rng)
	_lay_flagstones(paths, gate_path, 0.34, 6, rng)
	for span: Vector2 in [Vector2(south.position.x, stair_landing.x), Vector2(stair_landing.y, south.end.x)]:
		var apron := Rect2(span.x, COURT_FRONT, span.y - span.x, SOUTH_PATH_Z - COURT_FRONT)
		_lay_flagstones(paths, apron, lane_surface, 3, rng)
		_box(walks, Vector3(apron.size.x, 0.19, 0.22),
			Vector3(apron.get_center().x, -0.307, COURT_FRONT + 0.07), STONE).material_override = masonry
		_box(walks, Vector3(apron.size.x + 0.06, 0.078, 0.31),
			Vector3(apron.get_center().x, -0.182, COURT_FRONT + 0.07), STONE).material_override = coping
	_place_paving(paths, PATH_STONES, 0.57)
	_box(walks, Vector3(WEST_APRON.size.x, 0.40, WEST_APRON.size.y),
		Vector3(WEST_APRON.get_center().x, -0.274, WEST_APRON.get_center().y), STONE).material_override = masonry
	_box(walks, Vector3(south.size.x, 0.13, south.size.y),
		Vector3(south.get_center().x, -0.55, south.get_center().y), STONE).material_override = masonry
	_box(walks, Vector3(gate_path.size.x, 0.72, gate_path.size.y),
		Vector3(gate_path.get_center().x, -0.10, gate_path.get_center().y), STONE).material_override = masonry
	for x: float in [-9.94, -7.76]:
		_box(walks, Vector3(1.88, 0.43, 0.37), Vector3(x, 0.176, COURT_BACK - 0.09), PLASTER).material_override = masonry
		_box(walks, Vector3(1.99, 0.093, 0.49), Vector3(x, 0.425, COURT_BACK - 0.09), PLASTER).material_override = coping


func _build_north_gallery(masonry: Material, coping: Material) -> void:
	var gallery := Node3D.new()
	gallery.name = "SwordCourtGallery"
	gallery.position = Vector3(0.06, 0, -4.54)
	_world.add_child(gallery)
	_box(gallery, Vector3(12.65, 0.68, 2.24), Vector3(0, -0.10, -0.25), STONE).material_override = masonry
	_box(gallery, Vector3(12.70, 0.10, 2.26), Vector3(0, 0.284, -0.25), STONE).material_override = coping
	for course in 2:
		for block in range(16):
			var x := -6.13 + (block + 0.42 * course) * 0.79
			if x > 5.94 or absf(x + 4.70) < 1.25:
				continue
			var at := Vector3(x, 0.043 + course * 0.132, 0.884)
			_box(gallery, Vector3(0.77, 0.118, 0.083), at, STONE).material_override = masonry
	var wall := _terrain_material(PLASTER, 0.19)
	_box(gallery, Vector3(7.94, 1.83, 0.25), Vector3(0.92, 1.23, -0.99), PLASTER).material_override = wall
	for x: float in [-2.89, -0.98, 0.94, 2.86, 4.76]:
		_add_gallery_post(gallery, Vector3(x, 0.334, 0.53), masonry)
	_box(gallery, Vector3(8.07, 0.17, 0.18), Vector3(0.94, 2.12, 0.53), COLUMNS)
	for x: float in [-1.94, 1.88]:
		_box(gallery, Vector3(1.14, 1.21, 0.16), Vector3(x, 1.01, -0.80), COLUMNS.lightened(0.10))
		for slat in range(-2, 3):
			_box(gallery, Vector3(0.047, 0.51, 0.05), Vector3(x + slat * 0.17, 1.26, -0.704), COLUMNS.lightened(0.30))
	var paper := CylinderMesh.new()
	paper.top_radius = 0.105
	paper.bottom_radius = 0.083
	paper.height = 0.23
	paper.radial_segments = 9
	for x: float in [-2.00, 0.02, 3.82]:
		_box(gallery, Vector3(0.025, 0.21, 0.026), Vector3(x, 1.99, 0.96), COLUMNS)
		_part(gallery, paper, Vector3(x, 1.78, 0.96), Color("#b55b3f"))
	_tile_roof(gallery, Vector3(0.94, 2.73, -0.19), 8.53, 1.21, 0.62, EAVES)
	_build_mountain_gate(gallery, masonry, coping)


func _add_gallery_post(parent: Node3D, at: Vector3, masonry: Material) -> void:
	_box(parent, Vector3(0.37, 0.16, 0.38), at + Vector3.UP * 0.08, STONE).material_override = masonry
	_box(parent, Vector3(0.19, 1.65, 0.20), at + Vector3.UP * 0.99, COLUMNS)
	_box(parent, Vector3(0.32, 0.12, 0.31), at + Vector3.UP * 1.71, COLUMNS.lightened(0.18))


func _build_mountain_gate(gallery: Node3D, masonry: Material, coping: Material) -> void:
	var gate := Node3D.new()
	gate.name = "MountainGateApproach"
	gate.position = Vector3(-4.70, 0, 0)
	gallery.add_child(gate)
	for x: float in [-1.02, 1.02]:
		_add_gallery_post(gate, Vector3(x, 0.334, 0.31), masonry)
	_box(gate, Vector3(2.42, 0.17, 0.20), Vector3(0, 2.17, 0.31), COLUMNS)
	_tile_roof(gate, Vector3(0, 2.53, 0.41), 2.66, 0.77, 0.36, EAVES.lightened(0.06))
	var step := Node3D.new()
	step.position = Vector3(0, -0.02, 0.85)
	gate.add_child(step)
	_build_steps(step, 2.12, 3, 0.116, 0.28, coping)
	for row in range(4):
		for side: float in [-1.0, 1.0]:
			var at := Vector3(side * 0.35, 0.292, -0.99 - row * 0.48)
			_box(gate, Vector3(0.67, 0.08, 0.46), at, STONE).material_override = coping


func _build_steps(parent: Node3D, width: float, count: int, rise: float, tread: float, stone: Material) -> void:
	for index in count:
		var height := (count - index) * rise
		var position := Vector3(0, height * 0.5, index * tread)
		var step_width := width + 0.046 * index
		_box(parent, Vector3(step_width, height, tread + 0.028), position, STONE).material_override = stone
		_box(parent, Vector3(step_width + 0.024, 0.036, 0.072),
			Vector3(0, height - 0.018, position.z + tread * 0.46), STONE).material_override = stone


func _build_side_garden(masonry: Material, coping: Material, rng: RandomNumberGenerator) -> void:
	var garden := Node3D.new()
	garden.name = "EastPineBed"
	garden.position = Vector3(5.75, 0, -0.68)
	_world.add_child(garden)
	_box(garden, Vector3(0.96, 0.31, 3.68), Vector3(0, 0.12, 0), STONE).material_override = masonry
	_box(garden, Vector3(0.75, 0.05, 3.50), Vector3(0, 0.295, 0), Color("#5b5940"))
	for x: float in [-0.40, 0.40]:
		_box(garden, Vector3(0.17, 0.098, 3.72), Vector3(x, 0.26, 0), STONE).material_override = coping
	var shrubs := SphereMesh.new()
	shrubs.radial_segments = 7
	shrubs.rings = 4
	for index in 9:
		var x := rng.randf_range(-0.18, 0.18)
		var shrub := _part(garden, shrubs, Vector3(x, 0.38, (index - 4) * 0.36),
			Color("#556748").lightened(rng.randf_range(-0.03, 0.13)))
		shrub.scale = Vector3(0.54, rng.randf_range(0.24, 0.52), 0.54)
