extends "res://scripts/formation_skirmish/veranda_courtyard_stage.gd"

const TERRACE_LEFT := -6.35
const TERRACE_RIGHT := 6.05
const TERRACE_NORTH := -3.88
const TERRACE_SOUTH := 3.78
const STAIR_OPENING := Vector2(-1.31, 0.83)
const FLAGSTONE_WIDTH := 0.78


func _build_courtyard() -> void:
	super._build_courtyard()
	_build_west_gallery()
	_build_garden_rail()
	_build_gate_walk()


func _build_courtyard_ground(earth: Material) -> void:
	super._build_courtyard_ground(earth)
	var terrace := Node3D.new()
	terrace.name = "TrainingTerrace"
	_world.add_child(terrace)
	var masonry := _terrain_material(Color("#786f5e"), 0.62)
	var coping := _terrain_material(Color("#8d8372"), 0.55)
	var width := TERRACE_RIGHT - TERRACE_LEFT
	var depth := TERRACE_SOUTH - TERRACE_NORTH
	var center_x := (TERRACE_RIGHT + TERRACE_LEFT) * 0.5
	var center_z := (TERRACE_SOUTH + TERRACE_NORTH) * 0.5
	_box(terrace, Vector3(width, 0.38, depth),
		Vector3(center_x, -0.255, center_z), STONE).material_override = masonry
	for x: float in [TERRACE_LEFT, TERRACE_RIGHT]:
		_box(terrace, Vector3(0.17, 0.16, depth),
			Vector3(x, -0.079, center_z), STONE).material_override = coping
	for span: Vector2 in [Vector2(TERRACE_LEFT, STAIR_OPENING.x), Vector2(STAIR_OPENING.y, TERRACE_RIGHT)]:
		var length := span.y - span.x
		var count := ceili(length / 0.96)
		var pitch := length / count
		for index in count:
			var x := span.x + (index + 0.5) * pitch
			_box(terrace, Vector3(pitch - 0.016, 0.18, 0.23),
				Vector3(x, -0.083, TERRACE_SOUTH), STONE).material_override = coping


func _pave_court(rng: RandomNumberGenerator, colors: Array = PAVING) -> void:
	var palettes: Array[Array] = [[], [], [], []]
	var course_depth := (TERRACE_SOUTH - TERRACE_NORTH) / 13.0
	var columns := ceili((TERRACE_RIGHT - TERRACE_LEFT) / FLAGSTONE_WIDTH)
	for row in 13:
		var offset := -FLAGSTONE_WIDTH * 0.5 * (row % 2)
		var z := TERRACE_NORTH + (row + 0.5) * course_depth
		for column in range(columns + 1):
			var left := maxf(TERRACE_LEFT, TERRACE_LEFT + offset + column * FLAGSTONE_WIDTH)
			var right := minf(TERRACE_RIGHT, TERRACE_LEFT + offset + (column + 1) * FLAGSTONE_WIDTH)
			if right - left < 0.08:
				continue
			var position := Vector3((left + right) * 0.5, -0.052, z)
			var dimensions := Vector3(right - left - 0.025, 0.087, course_depth - 0.025)
			var rotation := Basis(Vector3.UP, rng.randf_range(-0.012, 0.012))
			palettes[_paving_tone(position, rng.randi_range(0, 3))].append(
				Transform3D(rotation.scaled_local(dimensions), position))
	_place_paving(palettes, colors)


func _build_west_gallery() -> void:
	var gallery := Node3D.new()
	gallery.name = "WestGallery"
	gallery.position = Vector3(-5.57, 0, -2.03)
	gallery.rotation.y = PI * 0.5
	_world.add_child(gallery)
	var stone := _terrain_material(Color("#817866"), 0.46)
	_box(gallery, Vector3(3.62, 0.18, 1.13), Vector3(0, 0.03, 0), STONE).material_override = stone
	_box(gallery, Vector3(3.70, 0.09, 1.19), Vector3(0, 0.135, 0), STONE).material_override = stone
	_small_stair(gallery, Vector3(-0.66, 0, 0.69), 1.28, 2, stone)
	for x: float in [-1.58, 0.10, 1.58]:
		for z: float in [-0.47, 0.47]:
			_box(gallery, Vector3(0.28, 0.14, 0.28), Vector3(x, 0.22, z), STONE).material_override = stone
			_box(gallery, Vector3(0.16, 1.45, 0.16), Vector3(x, 0.98, z), WOOD)
			_box(gallery, Vector3(0.26, 0.12, 0.25), Vector3(x, 1.69, z), WOOD.lightened(0.15))
	for z: float in [-0.47, 0.47]:
		_box(gallery, Vector3(3.79, 0.15, 0.15), Vector3(0, 1.72, z), WOOD)
	_box(gallery, Vector3(3.26, 0.10, 0.13), Vector3(0, 0.65, -0.48), WOOD.lightened(0.08))
	_box(gallery, Vector3(3.26, 0.09, 0.11), Vector3(0, 0.29, -0.48), WOOD)
	for index in range(-4, 5):
		_box(gallery, Vector3(0.055, 0.31, 0.071), Vector3(index * 0.34, 0.47, -0.48), WOOD.lightened(0.12))
	_tile_roof(gallery, Vector3(0, 2.27, 0), 3.91, 0.85, 0.46)
	var jar := CylinderMesh.new()
	jar.top_radius = 0.13
	jar.bottom_radius = 0.19
	jar.height = 0.35
	jar.radial_segments = 9
	_part(gallery, jar, Vector3(0.97, 0.36, -0.16), Color("#795442"))


func _build_garden_rail() -> void:
	var rail := Node3D.new()
	rail.name = "EastGardenRail"
	rail.position = Vector3(5.82, 0, -1.74)
	_world.add_child(rail)
	var stone := _terrain_material(Color("#777c69"), 0.58)
	var cap := _terrain_material(Color("#8f8d76"), 0.52)
	for z: float in [-1.78, 0.0, 1.78]:
		_box(rail, Vector3(0.40, 0.55, 0.35), Vector3(0, 0.275, z), STONE).material_override = stone
		_box(rail, Vector3(0.46, 0.11, 0.41), Vector3(0, 0.60, z), STONE).material_override = cap
	for z: float in [-0.89, 0.89]:
		_box(rail, Vector3(0.24, 0.30, 1.47), Vector3(0, 0.15, z), STONE).material_override = stone
		_box(rail, Vector3(0.35, 0.11, 1.55), Vector3(0, 0.34, z), STONE).material_override = cap


func _build_gate_walk() -> void:
	var walk := Node3D.new()
	walk.name = "GardenGateWalk"
	walk.position = Vector3(4.29, 0.28, -5.42)
	_world.add_child(walk)
	var stone := _terrain_material(Color("#8c8773"), 0.37)
	for row in range(4):
		for side: float in [-1.0, 1.0]:
			_box(walk, Vector3(0.68, 0.12, 0.49),
				Vector3(side * 0.355, -0.045, -row * 0.52), STONE).material_override = stone
